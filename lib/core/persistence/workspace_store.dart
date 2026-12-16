import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

class WorkspaceStore {
  static const String azieFormat = 'azie.avc.backup';
  static const int azieFormatVersion = 1;
  static const String _defaultDeviceFallbackKey =
      'azie-avc-local-device-key-v1';

  final String filePath;
  final String? passphrase;
  final Random _random;

  WorkspaceStore({
    String? customPath,
    this.passphrase,
    Random? random,
  })  : filePath = customPath ?? _defaultWorkspaceFilePath(),
        _random = random ?? Random.secure();

  static String _defaultWorkspaceFilePath() {
    final home = Platform.environment['HOME'] ??
        Platform.environment['USERPROFILE'] ??
        Directory.current.path;
    return '$home${Platform.pathSeparator}azie_avc_workspace${Platform.pathSeparator}workspace.json';
  }

  File get file => File(filePath);

  String get _effectivePassphrase {
    final p = passphrase?.trim();
    if (p != null && p.isNotEmpty) {
      return p;
    }
    final user = Platform.environment['USER'] ??
        Platform.environment['USERNAME'] ??
        'local';
    return '$_defaultDeviceFallbackKey:$user';
  }

  Future<Map<String, dynamic>> loadWorkspace() async {
    try {
      final target = file;
      if (!await target.exists()) {
        final initial = defaultWorkspace();
        await saveWorkspace(initial);
        return initial;
      }

      final raw = await target.readAsString();
      if (raw.trim().isEmpty) {
        return defaultWorkspace();
      }

      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return defaultWorkspace();
      }

      if (decoded['format'] == azieFormat && decoded['ciphertext'] is String) {
        return await restoreFromAzieBackup(raw, passphrase: _effectivePassphrase);
      }

      return _mergeWithDefaults(decoded);
    } catch (_) {
      return defaultWorkspace();
    }
  }

  Future<void> saveWorkspace(Map<String, dynamic> data) async {
    final target = file;
    await target.parent.create(recursive: true);

    final payload = <String, dynamic>{
      ...data,
      'updatedAt': DateTime.now().toUtc().toIso8601String(),
    };

    final serialized = passphrase != null && passphrase!.trim().isNotEmpty
        ? encryptToAzieEnvelope(payload, passphrase: _effectivePassphrase)
        : const JsonEncoder.withIndent('  ').convert(payload);

    final tempFile = File('${target.path}.tmp');
    await tempFile.writeAsString(serialized, flush: true);
    if (await target.exists()) {
      await target.delete();
    }
    await tempFile.rename(target.path);
  }

  Future<Map<String, dynamic>> saveModuleState(
    String moduleKey,
    Map<String, dynamic> moduleState,
  ) => updateModuleState(moduleKey, moduleState);

  Future<Map<String, dynamic>> updateModuleState(
    String moduleKey,
    Map<String, dynamic> moduleState,
  ) async {
    final current = await loadWorkspace();
    final modules = Map<String, dynamic>.from(
      (current['modules'] as Map?)?.cast<String, dynamic>() ?? <String, dynamic>{},
    );
    modules[moduleKey] = {
      ...(modules[moduleKey] is Map
          ? Map<String, dynamic>.from(modules[moduleKey] as Map)
          : <String, dynamic>{}),
      ...moduleState,
      'savedAt': DateTime.now().toUtc().toIso8601String(),
    };
    current['modules'] = modules;
    await saveWorkspace(current);
    return current;
  }

  String encryptToAzieEnvelope(
    Map<String, dynamic> workspaceData, {
    String? passphrase,
  }) {
    final secret = (passphrase != null && passphrase.trim().isNotEmpty)
        ? passphrase.trim()
        : _effectivePassphrase;
    final salt = _randomBytes(16);
    final encKey = _AzieCrypto.deriveSubkey(secret, salt, purpose: 'enc');
    final macKey = _AzieCrypto.deriveSubkey(secret, salt, purpose: 'mac');

    final plainBytes = Uint8List.fromList(utf8.encode(jsonEncode(workspaceData)));
    final cipherBytes = _AzieCrypto.xorWithKeystream(plainBytes, encKey, salt);

    final saltB64 = base64Encode(salt);
    final cipherB64 = base64Encode(cipherBytes);
    final createdAt = DateTime.now().toUtc().toIso8601String();

    final macInput = utf8.encode(
      '$azieFormat|$azieFormatVersion|$createdAt|$saltB64|$cipherB64',
    );
    final tagHex = _AzieCrypto.hmacSha256Hex(macKey, macInput);

    final envelope = <String, dynamic>{
      'format': azieFormat,
      'version': azieFormatVersion,
      'kdf': 'sha256-iter-1000',
      'cipher': 'sha256-ctr-xor',
      'mac': 'hmac-sha256',
      'createdAt': createdAt,
      'salt': saltB64,
      'ciphertext': cipherB64,
      'hmac': tagHex,
    };

    return const JsonEncoder.withIndent('  ').convert(envelope);
  }

  Map<String, dynamic> decryptFromAzieEnvelope(
    String rawEnvelope, {
    String? passphrase,
  }) {
    final trimmed = rawEnvelope.trim();
    if (trimmed.isEmpty) {
      throw const FormatException('.azie backup payload is empty.');
    }
    final decoded = jsonDecode(trimmed);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('.azie backup must be a JSON object.');
    }
    if (decoded['format'] != azieFormat) {
      throw const FormatException('Unsupported .azie backup format.');
    }

    final saltB64 = decoded['salt'];
    final cipherB64 = decoded['ciphertext'];
    final macHex = decoded['hmac'];
    final createdAt = decoded['createdAt'];

    if (saltB64 is! String ||
        cipherB64 is! String ||
        macHex is! String ||
        createdAt is! String) {
      throw const FormatException('.azie backup is missing required header fields.');
    }

    final secret = (passphrase != null && passphrase.trim().isNotEmpty)
        ? passphrase.trim()
        : _effectivePassphrase;
    final salt = base64Decode(saltB64);
    final cipherBytes = base64Decode(cipherB64);
    final macKey = _AzieCrypto.deriveSubkey(secret, salt, purpose: 'mac');

    final version = decoded['version'] ?? azieFormatVersion;
    final macInput = utf8.encode(
      '$azieFormat|$version|$createdAt|$saltB64|$cipherB64',
    );
    final expectedMac = _AzieCrypto.hmacSha256Hex(macKey, macInput);
    if (!_AzieCrypto.constantTimeEquals(expectedMac.toLowerCase(), macHex.toLowerCase())) {
      throw const FormatException(
        '.azie integrity check failed (invalid passphrase or corrupted backup).',
      );
    }

    final encKey = _AzieCrypto.deriveSubkey(secret, salt, purpose: 'enc');
    final plainBytes = _AzieCrypto.xorWithKeystream(cipherBytes, encKey, salt);
    final plainJson = utf8.decode(plainBytes);
    final payload = jsonDecode(plainJson);
    if (payload is! Map<String, dynamic>) {
      throw const FormatException('Decrypted .azie payload is not a JSON object.');
    }
    return _mergeWithDefaults(payload);
  }

  Future<String> exportAzieBackup({String? passphrase}) async {
    final data = await loadWorkspace();
    return encryptToAzieEnvelope(data, passphrase: passphrase);
  }

  Future<File> writeAzieBackupFile(
    File targetFile, {
    String? passphrase,
  }) async {
    final envelope = await exportAzieBackup(passphrase: passphrase);
    await targetFile.parent.create(recursive: true);
    await targetFile.writeAsString(envelope, flush: true);
    return targetFile;
  }

  Future<Map<String, dynamic>> restoreFromAzieBackup(
    String rawEnvelope, {
    String? passphrase,
  }) async {
    final restored = decryptFromAzieEnvelope(rawEnvelope, passphrase: passphrase);
    await saveWorkspace(restored);
    return restored;
  }

  Future<Map<String, dynamic>> restoreFromAzieBackupFile(
    File sourceFile, {
    String? passphrase,
  }) async {
    if (!await sourceFile.exists()) {
      throw FileSystemException('.azie backup file not found', sourceFile.path);
    }
    final raw = await sourceFile.readAsString();
    return restoreFromAzieBackup(raw, passphrase: passphrase);
  }

  Uint8List _randomBytes(int length) {
    final out = Uint8List(length);
    for (var i = 0; i < length; i++) {
      out[i] = _random.nextInt(256);
    }
    return out;
  }

  Map<String, dynamic> _mergeWithDefaults(Map<String, dynamic> raw) {
    final defaults = defaultWorkspace();
    final rawModules = raw['modules'] is Map
        ? Map<String, dynamic>.from(raw['modules'] as Map)
        : <String, dynamic>{};
    final defaultModules =
        Map<String, dynamic>.from(defaults['modules'] as Map);

    return {
      ...defaults,
      ...raw,
      'modules': {
        ...defaultModules,
        ...rawModules,
      },
    };
  }

  static Map<String, dynamic> defaultWorkspace() {
    final now = DateTime.now().toUtc().toIso8601String();
    return {
      'schemaVersion': 1,
      'projectName': 'Azie AVC',
      'activeModule': 'simulation_lab',
      'createdAt': now,
      'updatedAt': now,
      'modules': {
        'simulation_lab': {
          'amplitude': 18.0,
          'frequency': 1.4,
          'damping': 0.12,
          'scrubFraction': 1.0,
        },
        'text_to_pages': {
          'sourceText': '',
          'pageSizeChars': 650,
          'currentPage': 0,
        },
        'slide_deck': {
          'currentSlide': 0,
          'slides': [],
        },
        'interactive_canvas': {
          'strokes': [],
        },
      },
    };
  }

  Future<String> exportWorkspaceJson() async {
    final data = await loadWorkspace();
    const encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(data);
  }

  Future<Map<String, dynamic>> importWorkspaceJson(String rawJson) async {
    final trimmed = rawJson.trim();
    if (trimmed.isEmpty) {
      throw const FormatException('Workspace JSON is empty.');
    }
    final decoded = jsonDecode(trimmed);
    if (decoded is! Map) {
      throw const FormatException('Workspace JSON must be a JSON object.');
    }
    final normalized = _mergeWithDefaults(Map<String, dynamic>.from(decoded));
    await saveWorkspace(normalized);
    return normalized;
  }
}

class _AzieCrypto {
  static const List<int> _k = <int>[
    0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
    0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
    0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
    0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
    0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
    0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
    0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
    0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
  ];

  static Uint8List sha256(List<int> message) {
    var h0 = 0x6a09e667;
    var h1 = 0xbb67ae85;
    var h2 = 0x3c6ef372;
    var h3 = 0xa54ff53a;
    var h4 = 0x510e527f;
    var h5 = 0x9b05688c;
    var h6 = 0x1f83d9ab;
    var h7 = 0x5be0cd19;

    final bitLen = message.length * 8;
    final padLen = ((56 - ((message.length + 1) % 64)) + 64) % 64;
    final totalLen = message.length + 1 + padLen + 8;
    final padded = Uint8List(totalLen);
    padded.setRange(0, message.length, message);
    padded[message.length] = 0x80;

    final bd = ByteData.view(padded.buffer);
    bd.setUint64(totalLen - 8, bitLen, Endian.big);

    final w = Uint32List(64);
    for (var offset = 0; offset < totalLen; offset += 64) {
      for (var i = 0; i < 16; i++) {
        w[i] = bd.getUint32(offset + i * 4, Endian.big);
      }
      for (var i = 16; i < 64; i++) {
        final s0 = _rotr(w[i - 15], 7) ^ _rotr(w[i - 15], 18) ^ (w[i - 15] >> 3);
        final s1 = _rotr(w[i - 2], 17) ^ _rotr(w[i - 2], 19) ^ (w[i - 2] >> 10);
        w[i] = (w[i - 16] + s0 + w[i - 7] + s1) & 0xffffffff;
      }

      var a = h0;
      var b = h1;
      var c = h2;
      var d = h3;
      var e = h4;
      var f = h5;
      var g = h6;
      var h = h7;

      for (var i = 0; i < 64; i++) {
        final s1 = _rotr(e, 6) ^ _rotr(e, 11) ^ _rotr(e, 25);
        final ch = (e & f) ^ ((~e) & g);
        final temp1 = (h + s1 + ch + _k[i] + w[i]) & 0xffffffff;
        final s0 = _rotr(a, 2) ^ _rotr(a, 13) ^ _rotr(a, 22);
        final maj = (a & b) ^ (a & c) ^ (b & c);
        final temp2 = (s0 + maj) & 0xffffffff;

        h = g;
        g = f;
        f = e;
        e = (d + temp1) & 0xffffffff;
        d = c;
        c = b;
        b = a;
        a = (temp1 + temp2) & 0xffffffff;
      }

      h0 = (h0 + a) & 0xffffffff;
      h1 = (h1 + b) & 0xffffffff;
      h2 = (h2 + c) & 0xffffffff;
      h3 = (h3 + d) & 0xffffffff;
      h4 = (h4 + e) & 0xffffffff;
      h5 = (h5 + f) & 0xffffffff;
      h6 = (h6 + g) & 0xffffffff;
      h7 = (h7 + h) & 0xffffffff;
    }

    final out = Uint8List(32);
    final outBd = ByteData.view(out.buffer);
    outBd.setUint32(0, h0, Endian.big);
    outBd.setUint32(4, h1, Endian.big);
    outBd.setUint32(8, h2, Endian.big);
    outBd.setUint32(12, h3, Endian.big);
    outBd.setUint32(16, h4, Endian.big);
    outBd.setUint32(20, h5, Endian.big);
    outBd.setUint32(24, h6, Endian.big);
    outBd.setUint32(28, h7, Endian.big);
    return out;
  }

  static int _rotr(int x, int n) =>
      ((x & 0xffffffff) >> n) | (((x & 0xffffffff) << (32 - n)) & 0xffffffff);

  static Uint8List hmacSha256(List<int> key, List<int> message) {
    final normalizedKey = key.length > 64 ? sha256(key) : Uint8List.fromList(key);
    final kPad = Uint8List(64)..setRange(0, normalizedKey.length, normalizedKey);
    final oKeyPad = Uint8List(64);
    final iKeyPad = Uint8List(64);
    for (var i = 0; i < 64; i++) {
      oKeyPad[i] = kPad[i] ^ 0x5c;
      iKeyPad[i] = kPad[i] ^ 0x36;
    }
    final innerHash = sha256(<int>[...iKeyPad, ...message]);
    return sha256(<int>[...oKeyPad, ...innerHash]);
  }

  static String hmacSha256Hex(List<int> key, List<int> message) {
    final digest = hmacSha256(key, message);
    final sb = StringBuffer();
    for (final b in digest) {
      sb.write(b.toRadixString(16).padLeft(2, '0'));
    }
    return sb.toString();
  }

  static Uint8List deriveSubkey(
    String passphrase,
    Uint8List salt, {
    required String purpose,
  }) {
    var block = sha256(<int>[
      ...utf8.encode('$purpose:$passphrase'),
      ...salt,
    ]);
    for (var i = 1; i < 1000; i++) {
      block = sha256(<int>[...block, ...salt, i & 0xff]);
    }
    return block;
  }

  static Uint8List xorWithKeystream(
    Uint8List data,
    Uint8List key,
    Uint8List salt,
  ) {
    final out = Uint8List(data.length);
    var counter = 0;
    var pos = 0;
    while (pos < data.length) {
      final counterBytes = Uint8List(4)
        ..[0] = (counter >> 24) & 0xff
        ..[1] = (counter >> 16) & 0xff
        ..[2] = (counter >> 8) & 0xff
        ..[3] = counter & 0xff;
      final block = sha256(<int>[...key, ...salt, ...counterBytes]);
      for (var i = 0; i < block.length && pos < data.length; i++, pos++) {
        out[pos] = data[pos] ^ block[i];
      }
      counter++;
    }
    return out;
  }

  static bool constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }
}
