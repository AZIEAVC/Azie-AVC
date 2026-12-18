import 'dart:convert';

import 'package:crypto/crypto.dart';

class PaymentStampRecord {
  final String stampId;
  final String issuerName;
  final String authorityTitle;
  final String appName;
  final String payerName;
  final String amountText;
  final String paymentReference;
  final String issuedAtIso;
  final String verificationCode;

  const PaymentStampRecord({
    required this.stampId,
    required this.issuerName,
    required this.authorityTitle,
    required this.appName,
    required this.payerName,
    required this.amountText,
    required this.paymentReference,
    required this.issuedAtIso,
    required this.verificationCode,
  });

  String get formattedDate {
    final dt = DateTime.tryParse(issuedAtIso)?.toLocal();
    if (dt == null) return issuedAtIso;
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String get formattedTime {
    final dt = DateTime.tryParse(issuedAtIso)?.toLocal();
    if (dt == null) return '';
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    final ss = dt.second.toString().padLeft(2, '0');
    return '$hh:$mm:$ss';
  }

  String get canonicalPayload =>
      '$stampId|$issuerName|$authorityTitle|$appName|$payerName|$amountText|$paymentReference|$issuedAtIso';

  Map<String, dynamic> toJson() => <String, dynamic>{
        'stampId': stampId,
        'issuerName': issuerName,
        'authorityTitle': authorityTitle,
        'appName': appName,
        'payerName': payerName,
        'amountText': amountText,
        'paymentReference': paymentReference,
        'issuedAtIso': issuedAtIso,
        'verificationCode': verificationCode,
      };
}

class PaymentStampService {
  static const String defaultIssuerName = 'Azanaw Eskeziaw Alemineh';
  static const String defaultIssuerNameAmharic = 'አዛናው እስከዚያው አለሚነህ';
  static const String defaultAppNameAmharic = 'አዚ ኤቪሲ የተቀናጀ መድረክ';
  static const String defaultAuthorityTitle =
      'Authorized Administrator & Payment Verification Officer';
  static const String defaultAppName = 'Azie AVC Integrated Platform';

  /// Generates a deterministic HMAC-SHA256 verification code using the
  /// admin-only passphrase. The passphrase is never saved on disk.
  static String computeCode({
    required String canonicalPayload,
    required String adminPassphrase,
  }) {
    final key = utf8.encode(adminPassphrase.trim());
    final msg = utf8.encode(canonicalPayload);
    final digest = Hmac(sha256, key).convert(msg).toString().toUpperCase();
    return '${digest.substring(0, 4)}-${digest.substring(4, 8)}-${digest.substring(8, 12)}-${digest.substring(12, 16)}';
  }

  static PaymentStampRecord issueStamp({
    required String adminPassphrase,
    required String payerName,
    required String amountText,
    required String paymentReference,
    String authorityTitle = defaultAuthorityTitle,
    DateTime? issuedAt,
  }) {
    final now = (issuedAt ?? DateTime.now()).toUtc();
    final iso = now.toIso8601String();
    final stampId =
        'AZIE-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-${now.millisecondsSinceEpoch.toString().substring(8)}';

    final cleanAuthority = authorityTitle.trim().isEmpty
        ? defaultAuthorityTitle
        : authorityTitle.trim();

    final draft = PaymentStampRecord(
      stampId: stampId,
      issuerName: defaultIssuerName,
      authorityTitle: cleanAuthority,
      appName: defaultAppName,
      payerName: payerName.trim(),
      amountText: amountText.trim(),
      paymentReference: paymentReference.trim(),
      issuedAtIso: iso,
      verificationCode: '',
    );

    final code = computeCode(
      canonicalPayload: draft.canonicalPayload,
      adminPassphrase: adminPassphrase,
    );

    return PaymentStampRecord(
      stampId: draft.stampId,
      issuerName: draft.issuerName,
      authorityTitle: draft.authorityTitle,
      appName: draft.appName,
      payerName: draft.payerName,
      amountText: draft.amountText,
      paymentReference: draft.paymentReference,
      issuedAtIso: draft.issuedAtIso,
      verificationCode: code,
    );
  }

  static bool verifyStamp({
    required PaymentStampRecord record,
    required String adminPassphrase,
  }) {
    final expected = computeCode(
      canonicalPayload: record.canonicalPayload,
      adminPassphrase: adminPassphrase,
    );
    return expected == record.verificationCode;
  }
}
