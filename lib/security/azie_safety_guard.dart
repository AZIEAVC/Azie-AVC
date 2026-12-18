import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

enum SafetyVerdict { allow, review, block }

class SafetyReport {
  final SafetyVerdict verdict;
  final List<String> reasons;
  final String? sha256Hex;

  const SafetyReport({
    required this.verdict,
    required this.reasons,
    this.sha256Hex,
  });

  bool get isBlocked => verdict == SafetyVerdict.block;
}

class AzieSafetyGuard {
  const AzieSafetyGuard();
  static const int maxArchiveBytes = 25 * 1024 * 1024; // 25 MB offline guard
  static const Set<String> blockedExecutableExtensions = <String>{
    '.apk', '.aab', '.dex', '.so', '.exe', '.bat', '.cmd', '.ps1',
    '.sh', '.vbs', '.scr', '.jar', '.msi', '.com', '.pif',
  };

  static const Set<String> blockedAdHosts = <String>{
    'doubleclick.net',
    'adservice.google.com',
    'popads.net',
    'propellerads.com',
    'exoclick.com',
    'juicyads.com',
  };

  // High-signal educational barrier patterns (extendable per school policy).
  static final List<RegExp> _harassmentPatterns = <RegExp>[
    RegExp(r'\b(rape|non-?consensual|sexual\s*assault|grope|nudes?)\b', caseSensitive: false),
    RegExp(r'\b(slut|whore|incel|send\s*nudes)\b', caseSensitive: false),
  ];

  static final List<RegExp> _hateRacismPatterns = <RegExp>[
    RegExp(r'\b(ethnic\s*cleansing|subhuman|race\s*war|go\s*back\s*to\s*your\s*country)\b', caseSensitive: false),
    RegExp(r'\b(white\s*supremacy|nazi|kkk)\b', caseSensitive: false),
  ];

  static final List<RegExp> _politicalBarrierPatterns = <RegExp>[
    RegExp(r'\b(vote\s+for|campaign\s+rally|ballot\s+fraud|partisan\s+propaganda)\b', caseSensitive: false),
    RegExp(r'(የምርጫ\s*ቅስቀሳ|የፖለቲካ\s*ዘመቻ)', caseSensitive: false),
  ];

  static final List<RegExp> _scriptInjectionPatterns = <RegExp>[
    RegExp(r'<\s*script\b', caseSensitive: false),
    RegExp(r'javascript\s*:', caseSensitive: false),
    RegExp(r'data\s*:\s*text/html', caseSensitive: false),
  ];

  /// Scans an incoming file for size limits, dangerous extensions,
  /// embedded executable signatures (MZ / ELF / ZIP-APK), and SHA-256 hash.
  Future<SafetyReport> scanFile(File file) async {
    final reasons = <String>[];
    if (!await file.exists()) {
      return const SafetyReport(
        verdict: SafetyVerdict.block,
        reasons: <String>['Target file does not exist.'],
      );
    }

    final lowerPath = file.path.toLowerCase();
    for (final ext in blockedExecutableExtensions) {
      if (lowerPath.endsWith(ext)) {
        reasons.add('Blocked executable/package extension: $ext');
      }
    }

    final stat = await file.stat();
    if (stat.size > maxArchiveBytes) {
      reasons.add('File exceeds 25 MB offline safety cap (${stat.size} bytes).');
    }

    final bytes = await file.readAsBytes();
    final digest = sha256.convert(bytes).toString();

    if (_hasMalwareMagicHeader(bytes, allowArchive: lowerPath.endsWith('.azie'))) {
      reasons.add('Suspicious binary/executable header detected in file.');
    }

    if (reasons.isNotEmpty) {
      return SafetyReport(
        verdict: SafetyVerdict.block,
        reasons: reasons,
        sha256Hex: digest,
      );
    }

    return SafetyReport(
      verdict: SafetyVerdict.allow,
      reasons: const <String>[],
      sha256Hex: digest,
    );
  }

  bool _hasMalwareMagicHeader(List<int> bytes, {required bool allowArchive}) {
    if (bytes.length < 4) return false;
    final isMz = bytes[0] == 0x4D && bytes[1] == 0x5A; // PE/EXE
    final isElf = bytes[0] == 0x7F &&
        bytes[1] == 0x45 &&
        bytes[2] == 0x4C &&
        bytes[3] == 0x46; // ELF/SO
    final isZip = bytes[0] == 0x50 &&
        bytes[1] == 0x4B &&
        bytes[2] == 0x03 &&
        bytes[3] == 0x04; // ZIP/APK/JAR
    if (isMz || isElf) return true;
    if (isZip && !allowArchive) return true;
    return false;
  }

  /// Guards user notes, slides, scripts, and imported JSON against harassment,
  /// hate/racism, partisan political agitation, and script injection.
  SafetyReport scanEducationalText(String text) {
    final reasons = <String>[];
    if (_matchesAny(text, _scriptInjectionPatterns)) {
      reasons.add('Active script/HTML injection pattern detected.');
    }
    if (_matchesAny(text, _harassmentPatterns)) {
      reasons.add('Blocked sexual harassment or explicit content.');
    }
    if (_matchesAny(text, _hateRacismPatterns)) {
      reasons.add('Blocked hate speech or racism indicator.');
    }
    if (_matchesAny(text, _politicalBarrierPatterns)) {
      reasons.add('Blocked partisan or political campaign content.');
    }

    if (reasons.isNotEmpty) {
      return SafetyReport(verdict: SafetyVerdict.block, reasons: reasons);
    }
    return const SafetyReport(verdict: SafetyVerdict.allow, reasons: <String>[]);
  }

  /// Enforces HTTPS-only, non-IP, allowlisted educational links and ad-free
  /// / Families-safe ad metadata before opening or rendering.
  SafetyReport validateOutboundUrl(
    String rawUrl, {
    Set<String> allowedHosts = const <String>{},
  }) {
    final uri = Uri.tryParse(rawUrl.trim());
    if (uri == null || uri.scheme.toLowerCase() != 'https') {
      return const SafetyReport(
        verdict: SafetyVerdict.block,
        reasons: <String>['Only HTTPS links are permitted in educational mode.'],
      );
    }
    final host = uri.host.toLowerCase();
    if (host.isEmpty || RegExp(r'^\d{1,3}(\.\d{1,3}){3}$').hasMatch(host)) {
      return const SafetyReport(
        verdict: SafetyVerdict.block,
        reasons: <String>['Raw IP destinations are blocked.'],
      );
    }
    if (blockedAdHosts.any((h) => host == h || host.endsWith('.$h'))) {
      return SafetyReport(
        verdict: SafetyVerdict.block,
        reasons: <String>['Blocked known ad/tracking domain: $host'],
      );
    }
    if (allowedHosts.isNotEmpty &&
        !allowedHosts.any((h) => host == h || host.endsWith('.$h'))) {
      return SafetyReport(
        verdict: SafetyVerdict.review,
        reasons: <String>['Host not on approved school allowlist: $host'],
      );
    }
    return const SafetyReport(verdict: SafetyVerdict.allow, reasons: <String>[]);
  }

  /// Blocks third-party ad SDKs in school/child mode and rejects personalized,
  /// sexual, political, or unverified ad creatives.
  SafetyReport validateAdSlot({
    required bool schoolModeEnabled,
    required bool isPersonalized,
    required String category,
    required String destinationUrl,
  }) {
    if (schoolModeEnabled) {
      return const SafetyReport(
        verdict: SafetyVerdict.block,
        reasons: <String>['Ads are disabled in Azie AVC school/offline mode.'],
      );
    }
    final reasons = <String>[];
    if (isPersonalized) {
      reasons.add('Personalized/behavioral ads are disallowed for student safety.');
    }
    final normalizedCat = category.toLowerCase();
    for (final forbidden in const <String>[
      'adult', 'sexual', 'dating', 'gambling', 'politics', 'hate', 'violence',
    ]) {
      if (normalizedCat.contains(forbidden)) {
        reasons.add('Blocked ad category: $category');
      }
    }
    final urlCheck = validateOutboundUrl(destinationUrl);
    if (urlCheck.isBlocked) {
      reasons.addAll(urlCheck.reasons);
    }
    if (reasons.isNotEmpty) {
      return SafetyReport(verdict: SafetyVerdict.block, reasons: reasons);
    }
    return const SafetyReport(verdict: SafetyVerdict.allow, reasons: <String>[]);
  }

  bool _matchesAny(String input, List<RegExp> patterns) {
    for (final re in patterns) {
      if (re.hasMatch(input)) return true;
    }
    return false;
  }

  String encodeAuditEntry(String actor, SafetyReport report) {
    return jsonEncode(<String, dynamic>{
      'timestampUtc': DateTime.now().toUtc().toIso8601String(),
      'actor': actor,
      'verdict': report.verdict.name,
      'sha256': report.sha256Hex,
      'reasons': report.reasons,
    });
  }
}
