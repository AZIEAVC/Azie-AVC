import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

class AziArchiveException implements Exception {
  final String message;
  const AziArchiveException(this.message);

  @override
  String toString() => 'AziArchiveException: $message';
}

class AziArchiveCodec {
  static const String _magic = 'AZIEARC1';
  static const int _saltLength = 16;
  static const int _tagLength = 32;

  final Random _random;

  AziArchiveCodec({Random? random}) : _random = random ?? Random.secure();

  Uint8List encodeJson(String jsonPayload, String passphrase) {
    if (passphrase.isEmpty) {
      throw const AziArchiveException('Passphrase must not be empty.');
    }

    final plainBytes = Uint8List.fromList(utf8.encode(jsonPayload));
    final salt = Uint8List(_saltLength);
    for (var i = 0; i < _saltLength; i++) {
      salt[i] = _random.nextInt(256);
    }

    final encKey = _deriveKey(passphrase, salt, domain: 0x01);
    final macKey = _deriveKey(passphrase, salt, domain: 0x02);

    final cipherBytes = _xorWithKeystream(plainBytes, encKey, salt);

    final header = _buildHeader(
      salt: salt,
      payloadLength: cipherBytes.length,
    );

    final macInput = Uint8List(header.length + cipherBytes.length)
      ..setRange(0, header.length, header)
      ..setRange(header.length, header.length + cipherBytes.length, cipherBytes);
    final tag = _computeHmacSha256(macKey, macInput);

    final out = Uint8List(header.length + cipherBytes.length + tag.length);
    var offset = 0;
    out.setRange(offset, offset + header.length, header);
    offset += header.length;
    out.setRange(offset, offset + cipherBytes.length, cipherBytes);
    offset += cipherBytes.length;
    out.setRange(offset, offset + tag.length, tag);
    return out;
  }

  String decodeJson(Uint8List archiveBytes, String passphrase) {
    if (passphrase.isEmpty) {
      throw const AziArchiveException('Passphrase must not be empty.');
    }

    final magicBytes = utf8.encode(_magic);
    final minLength = magicBytes.length + 1 + _saltLength + 4 + _tagLength;
    if (archiveBytes.length < minLength) {
      throw const AziArchiveException('Invalid or truncated .azie archive.');
    }

    for (var i = 0; i < magicBytes.length; i++) {
      if (archiveBytes[i] != magicBytes[i]) {
        throw const AziArchiveException('Invalid .azie archive header.');
      }
    }

    var cursor = magicBytes.length;
    final version = archiveBytes[cursor];
    cursor += 1;
    if (version != 1) {
      throw AziArchiveException('Unsupported .azie archive version: $version');
    }

    final salt = archiveBytes.sublist(cursor, cursor + _saltLength);
    cursor += _saltLength;

    final bd = ByteData.sublistView(archiveBytes, cursor, cursor + 4);
    final payloadLength = bd.getUint32(0, Endian.big);
    cursor += 4;

    final expectedTotal = cursor + payloadLength + _tagLength;
    if (archiveBytes.length != expectedTotal) {
      throw const AziArchiveException('Corrupted or tampered .azie archive length.');
    }

    final cipherBytes = archiveBytes.sublist(cursor, cursor + payloadLength);
    cursor += payloadLength;
    final providedTag = archiveBytes.sublist(cursor, cursor + _tagLength);

    final macKey = _deriveKey(passphrase, salt, domain: 0x02);
    final header = archiveBytes.sublist(0, cursor - payloadLength);
    final macInput = Uint8List(header.length + cipherBytes.length)
      ..setRange(0, header.length, header)
      ..setRange(header.length, header.length + cipherBytes.length, cipherBytes);
    final expectedTag = _computeHmacSha256(macKey, macInput);

    if (!_constantTimeEquals(providedTag, expectedTag)) {
      throw const AziArchiveException(
        'Wrong passphrase or tampered .azie archive detected.',
      );
    }

    final encKey = _deriveKey(passphrase, salt, domain: 0x01);
    final plainBytes = _xorWithKeystream(cipherBytes, encKey, salt);

    try {
      return utf8.decode(plainBytes);
    } on FormatException catch (e) {
      throw AziArchiveException('Invalid UTF-8 payload in .azie archive: ${e.message}');
    }
  }

  static Uint8List _buildHeader({
    required Uint8List salt,
    required int payloadLength,
  }) {
    final magicBytes = utf8.encode(_magic);
    final header = Uint8List(magicBytes.length + 1 + salt.length + 4);
    var offset = 0;
    header.setRange(offset, offset + magicBytes.length, magicBytes);
    offset += magicBytes.length;
    header[offset] = 1;
    offset += 1;
    header.setRange(offset, offset + salt.length, salt);
    offset += salt.length;
    final view = ByteData.sublistView(header, offset, offset + 4);
    view.setUint32(0, payloadLength, Endian.big);
    return header;
  }

  static Uint8List _deriveKey(String passphrase, Uint8List salt, {required int domain}) {
    final passBytes = utf8.encode(passphrase);
    final block = Uint8List(passBytes.length + salt.length + 1);
    var offset = 0;
    block.setRange(offset, offset + passBytes.length, passBytes);
    offset += passBytes.length;
    block.setRange(offset, offset + salt.length, salt);
    offset += salt.length;
    block[offset] = domain;

    var digest = _sha256(block);
    for (var round = 0; round < 512; round++) {
      final roundBuf = Uint8List(digest.length + passBytes.length + salt.length + 2);
      var idx = 0;
      roundBuf.setRange(idx, idx + digest.length, digest);
      idx += digest.length;
      roundBuf.setRange(idx, idx + passBytes.length, passBytes);
      idx += passBytes.length;
      roundBuf.setRange(idx, idx + salt.length, salt);
      idx += salt.length;
      roundBuf[idx] = (round >> 8) & 0xff;
      roundBuf[idx + 1] = round & 0xff;
      digest = _sha256(roundBuf);
    }
    return digest;
  }

  static Uint8List _xorWithKeystream(Uint8List input, Uint8List key, Uint8List salt) {
    final out = Uint8List(input.length);
    var blockIndex = 0;
    var keyBlock = Uint8List(0);
    var keyOffset = 0;

    for (var i = 0; i < input.length; i++) {
      if (keyOffset >= keyBlock.length) {
        final seed = Uint8List(key.length + salt.length + 4);
        seed.setRange(0, key.length, key);
        seed.setRange(key.length, key.length + salt.length, salt);
        final view = ByteData.sublistView(seed, key.length + salt.length, seed.length);
        view.setUint32(0, blockIndex, Endian.big);
        keyBlock = _sha256(seed);
        keyOffset = 0;
        blockIndex += 1;
      }
      out[i] = input[i] ^ keyBlock[keyOffset];
      keyOffset += 1;
    }
    return out;
  }

  static Uint8List _computeHmacSha256(Uint8List key, Uint8List message) {
    const blockSize = 64;
    var normalizedKey = key;
    if (normalizedKey.length > blockSize) {
      normalizedKey = _sha256(normalizedKey);
    }
    final paddedKey = Uint8List(blockSize);
    paddedKey.setRange(0, normalizedKey.length, normalizedKey);

    final oKeyPad = Uint8List(blockSize);
    final iKeyPad = Uint8List(blockSize);
    for (var i = 0; i < blockSize; i++) {
      oKeyPad[i] = paddedKey[i] ^ 0x5c;
      iKeyPad[i] = paddedKey[i] ^ 0x36;
    }

    final innerInput = Uint8List(blockSize + message.length)
      ..setRange(0, blockSize, iKeyPad)
      ..setRange(blockSize, blockSize + message.length, message);
    final innerHash = _sha256(innerInput);

    final outerInput = Uint8List(blockSize + innerHash.length)
      ..setRange(0, blockSize, oKeyPad)
      ..setRange(blockSize, blockSize + innerHash.length, innerHash);
    return _sha256(outerInput);
  }

  static bool _constantTimeEquals(Uint8List a, Uint8List b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }

  static Uint8List _sha256(Uint8List data) {
    const k = <int>[
      0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
      0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
      0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
      0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
      0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
      0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
      0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
      0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2,
    ];

    var h0 = 0x6a09e667;
    var h1 = 0xbb67ae85;
    var h2 = 0x3c6ef372;
    var h3 = 0xa54ff53a;
    var h4 = 0x510e527f;
    var h5 = 0x9b05688c;
    var h6 = 0x1f83d9ab;
    var h7 = 0x5be0cd19;

    final bitLen = data.length * 8;
    final padLen = ((data.length + 9 + 63) ~/ 64) * 64;
    final padded = Uint8List(padLen)
      ..setRange(0, data.length, data);
    padded[data.length] = 0x80;

    final endView = ByteData.sublistView(padded, padLen - 8, padLen);
    endView.setUint32(0, (bitLen ~/ 0x100000000) & 0xffffffff, Endian.big);
    endView.setUint32(4, bitLen & 0xffffffff, Endian.big);

    final w = List<int>.filled(64, 0);
    for (var chunkStart = 0; chunkStart < padLen; chunkStart += 64) {
      final chunkView = ByteData.sublistView(padded, chunkStart, chunkStart + 64);
      for (var i = 0; i < 16; i++) {
        w[i] = chunkView.getUint32(i * 4, Endian.big);
      }
      for (var i = 16; i < 64; i++) {
        final s0 = _rotr32(w[i - 15], 7) ^ _rotr32(w[i - 15], 18) ^ (w[i - 15] >>> 3);
        final s1 = _rotr32(w[i - 2], 17) ^ _rotr32(w[i - 2], 19) ^ (w[i - 2] >>> 10);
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
        final s1 = _rotr32(e, 6) ^ _rotr32(e, 11) ^ _rotr32(e, 25);
        final ch = (e & f) ^ ((~e) & g);
        final temp1 = (h + s1 + ch + k[i] + w[i]) & 0xffffffff;
        final s0 = _rotr32(a, 2) ^ _rotr32(a, 13) ^ _rotr32(a, 22);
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
    final outView = ByteData.sublistView(out);
    outView.setUint32(0, h0, Endian.big);
    outView.setUint32(4, h1, Endian.big);
    outView.setUint32(8, h2, Endian.big);
    outView.setUint32(12, h3, Endian.big);
    outView.setUint32(16, h4, Endian.big);
    outView.setUint32(20, h5, Endian.big);
    outView.setUint32(24, h6, Endian.big);
    outView.setUint32(28, h7, Endian.big);
    return out;
  }

  static int _rotr32(int value, int bits) {
    final v = value & 0xffffffff;
    return ((v >>> bits) | ((v << (32 - bits)) & 0xffffffff)) & 0xffffffff;
  }
}
