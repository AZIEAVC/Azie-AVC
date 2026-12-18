enum StampPosition {
  upper('የራስጌ ማህተም', 'Upper Stamp'),
  lower('የግርጌ ማህተም', 'Lower Stamp');

  final String amharicLabel;
  final String englishLabel;

  const StampPosition(this.amharicLabel, this.englishLabel);

  static StampPosition fromName(String? raw) {
    return StampPosition.values.firstWhere(
      (p) => p.name == raw,
      orElse: () => StampPosition.upper,
    );
  }
}

class AzieStampReceipt {
  static const String founderNameEn = 'Azanaw Eskeziaw Alemneh';
  static const String founderNameAm = 'አዛናው እስከዚያው አለምነህ';
  static const String roleTitleEn = 'Founder, Owner & General Director';
  static const String signatureAssetPath = 'assets/signatures/founder_signature.png';

  final String receiptId;
  final StampPosition position;
  final bool paid;
  final String directionIndicator;
  final DateTime issuedAtUtc;
  final String archiveSha256;

  const AzieStampReceipt({
    required this.receiptId,
    required this.position,
    required this.paid,
    required this.directionIndicator,
    required this.issuedAtUtc,
    required this.archiveSha256,
  });

  bool matchesArchiveSha256(String candidateHex) {
    final expected = archiveSha256.trim().toLowerCase();
    final candidate = candidateHex.trim().toLowerCase();
    if (expected.isEmpty || candidate.isEmpty) return false;
    return expected == candidate;
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'receiptId': receiptId,
        'position': position.name,
        'amharicLabel': position.amharicLabel,
        'englishLabel': position.englishLabel,
        'paid': paid,
        'directionIndicator': directionIndicator,
        'issuedAtUtc': issuedAtUtc.toUtc().toIso8601String(),
        'archiveSha256': archiveSha256,
        'signatory': <String, dynamic>{
          'nameEn': founderNameEn,
          'nameAm': founderNameAm,
          'roleEn': roleTitleEn,
          'signatureAsset': signatureAssetPath,
        },
      };

  factory AzieStampReceipt.fromJson(Map<String, dynamic> json) {
    final rawDate = json['issuedAtUtc'] as String?;
    final parsedDate =
        rawDate != null ? DateTime.tryParse(rawDate)?.toUtc() : null;
    return AzieStampReceipt(
      receiptId: json['receiptId'] as String? ?? '',
      position: StampPosition.fromName(json['position'] as String?),
      paid: json['paid'] as bool? ?? false,
      directionIndicator: json['directionIndicator'] as String? ?? 'UP',
      issuedAtUtc: parsedDate ?? DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      archiveSha256: (json['archiveSha256'] as String? ?? '').toLowerCase(),
    );
  }
}
