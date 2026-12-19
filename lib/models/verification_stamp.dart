class VerificationStamp {
  const VerificationStamp({
    required this.documentId,
    required this.signatoryName,
    required this.signatoryRole,
    required this.timestampText,
    this.sealAssetPath = 'assets/images/azie_avc_verified_seal.png',
    this.signatureAssetPath,
  });

  final String documentId;
  final String signatoryName;
  final String signatoryRole;
  final String timestampText;
  final String sealAssetPath;
  final String? signatureAssetPath;

  static String normalizeLabel(String? rawLabel) {
    final cleaned = (rawLabel ?? 'Date & Time:')
        .replaceAll(RegExp(r'\s*\(automated\)\s*', caseSensitive: false), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    if (cleaned.isEmpty) return 'Date & Time:';
    return cleaned.endsWith(':') ? cleaned : '$cleaned:';
  }

  factory VerificationStamp.fromJson(Map<String, dynamic> json) {
    final rawTimestamp = (json['timestampText'] as String? ?? '').trim();
    final normalizedTimestamp = rawTimestamp
        .replaceAll(RegExp(r'\s*\(automated\)\s*', caseSensitive: false), '')
        .trim();

    return VerificationStamp(
      documentId: json['documentId'] as String? ?? 'FNV-1A',
      signatoryName:
          json['signatoryName'] as String? ?? 'Azanaw Eskezia Alemneh',
      signatoryRole: json['signatoryRole'] as String? ??
          'Founder, Owner & General Director',
      timestampText: normalizedTimestamp,
      sealAssetPath: json['sealAssetPath'] as String? ??
          'assets/images/azie_avc_verified_seal.png',
      signatureAssetPath: json['signatureAssetPath'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'documentId': documentId,
        'signatoryName': signatoryName,
        'signatoryRole': signatoryRole,
        'label': normalizeLabel('Date & Time:'),
        'timestampText': timestampText,
        'sealAssetPath': sealAssetPath,
        'signatureAssetPath': signatureAssetPath,
      };
}
