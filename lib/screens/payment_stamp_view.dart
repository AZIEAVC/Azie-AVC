import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/payment_stamp_service.dart';

class PaymentStampView extends StatefulWidget {
  const PaymentStampView({super.key});

  @override
  State<PaymentStampView> createState() => _PaymentStampViewState();
}

class _PaymentStampViewState extends State<PaymentStampView> {
  final _passphraseController = TextEditingController();
  final _authorityController = TextEditingController(
    text: PaymentStampService.defaultAuthorityTitle,
  );
  final _payerController = TextEditingController();
  final _amountController = TextEditingController();
  final _referenceController = TextEditingController();

  PaymentStampRecord? _record;
  String? _error;

  @override
  void dispose() {
    _passphraseController.dispose();
    _authorityController.dispose();
    _payerController.dispose();
    _amountController.dispose();
    _referenceController.dispose();
    super.dispose();
  }

  void _issue() {
    final pass = _passphraseController.text.trim();
    final payer = _payerController.text.trim();
    final amount = _amountController.text.trim();
    final ref = _referenceController.text.trim();
    final authority = _authorityController.text.trim();

    if (pass.length < 6) {
      setState(() => _error = 'Enter your admin passphrase (at least 6 characters).');
      return;
    }
    if (payer.isEmpty || amount.isEmpty || ref.isEmpty) {
      setState(() => _error = 'Fill in payer name, amount, and payment reference.');
      return;
    }

    setState(() {
      _error = null;
      _record = PaymentStampService.issueStamp(
        adminPassphrase: pass,
        authorityTitle: authority,
        payerName: payer,
        amountText: amount,
        paymentReference: ref,
      );
    });
  }

  String _hiddenMarker(String code) {
    // Encodes a subtle zero-width bit pattern derived from the HMAC code.
    final clean = code.replaceAll('-', '');
    final buffer = StringBuffer();
    for (var i = 0; i < clean.length && i < 4; i++) {
      final nibble = int.tryParse(clean[i], radix: 16) ?? 0;
      buffer.write((nibble & 1) == 1 ? '\u200B' : '\u200C');
    }
    return buffer.toString();
  }

  Future<void> _copyVerificationText() async {
    final r = _record;
    if (r == null) return;
    final zw = _hiddenMarker(r.verificationCode);
    final text =
        'VERIFIED PAYMENT — ${r.appName}$zw\n'
        'Authority: ${r.authorityTitle}\n'
        'Issued By: ${r.issuerName}\n'
        'Stamp ID: ${r.stampId}\n'
        'Payer: ${r.payerName}\n'
        'Amount: ${r.amountText}\n'
        'Reference: ${r.paymentReference}\n'
        'Date: ${r.formattedDate}\n'
        'Time: ${r.formattedTime}\n'
        'Issued (UTC): ${r.issuedAtIso}\n'
        'Code: ${r.verificationCode}';
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Signed receipt with anti-cheat marker copied.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final record = _record;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Text(
          'Admin Digital Payment Stamp',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 6),
        const Text(
          'Restricted to admin passphrase. Generates a circular security seal with HMAC micro-ticks, authority title, date, and time.',
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _passphraseController,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'Admin Passphrase (never saved)',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.lock_outline),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _authorityController,
          decoration: const InputDecoration(
            labelText: 'Authority Title / Office',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.verified_user_outlined),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _payerController,
          decoration: const InputDecoration(
            labelText: 'Payer / Institution Name',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _amountController,
          decoration: const InputDecoration(
            labelText: 'Amount & Currency (e.g., 1,500 ETB / \$25)',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _referenceController,
          decoration: const InputDecoration(
            labelText: 'Payment / Transaction Reference',
            border: OutlineInputBorder(),
          ),
        ),
        if (_error != null) ...<Widget>[
          const SizedBox(height: 8),
          Text(
            _error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _issue,
          icon: const Icon(Icons.verified_outlined),
          label: const Text('Issue Verified Stamp'),
        ),
        if (record != null) ...<Widget>[
          const SizedBox(height: 20),
          Center(
            child: Column(
              children: <Widget>[
                SizedBox(
                  width: 260,
                  height: 260,
                  child: CustomPaint(
                    painter: _DigitalStampPainter(
                      record: record,
                      color: const Color(0xFF0B4F6C),
                      accentColor: const Color(0xFF0F766E),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  record.authorityTitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: Color(0xFF0B4F6C),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Date: ${record.formattedDate}   |   Time: ${record.formattedTime}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                    color: Color(0xFF0B4F6C),
                    letterSpacing: 0.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Stamp ID: ${record.stampId}'),
                  Text('Authority: ${record.authorityTitle}'),
                  Text('Issuer: ${record.issuerName}'),
                  Text('App: ${record.appName}'),
                  Text('Payer: ${record.payerName}'),
                  Text('Amount: ${record.amountText}'),
                  Text('Reference: ${record.paymentReference}'),
                  Text('Date: ${record.formattedDate}'),
                  Text('Time: ${record.formattedTime}'),
                  const Divider(),
                  SelectableText(
                    'Code: ${record.verificationCode}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _copyVerificationText,
            icon: const Icon(Icons.copy),
            label: const Text('Copy Receipt Summary'),
          ),
        ],
      ],
    );
  }
}

class _DigitalStampPainter extends CustomPainter {
  final PaymentStampRecord record;
  final Color color;
  final Color accentColor;

  const _DigitalStampPainter({
    required this.record,
    required this.color,
    required this.accentColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerR = math.min(size.width, size.height) / 2 - 8;
    final midR = outerR - 14;
    final innerR = outerR - 30;

    final ringPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5;

    final thinPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    final tickPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final dotPaint = Paint()
      ..color = accentColor.withOpacity(0.85)
      ..style = PaintingStyle.fill;

    // Outer double security rings
    canvas.drawCircle(center, outerR, ringPaint);
    canvas.drawCircle(center, outerR - 5, thinPaint);
    canvas.drawCircle(center, innerR, thinPaint);

    // Hidden Feature 1: 72 deterministic micro-ticks keyed to HMAC verification code
    final cleanCode = record.verificationCode.replaceAll('-', '');
    for (var i = 0; i < 72; i++) {
      final angle = (2 * math.pi * i) / 72;
      final ch = cleanCode.isNotEmpty ? cleanCode.codeUnitAt(i % cleanCode.length) : 0;
      final isLong = ((ch + i) % 3) == 0;
      final tickLen = isLong ? 7.5 : 3.5;
      final p1 = Offset(
        center.dx + (outerR - 6) * math.cos(angle),
        center.dy + (outerR - 6) * math.sin(angle),
      );
      final p2 = Offset(
        center.dx + (outerR - 6 - tickLen) * math.cos(angle),
        center.dy + (outerR - 6 - tickLen) * math.sin(angle),
      );
      canvas.drawLine(p1, p2, tickPaint);
    }

    // Hidden Feature 2: 8 micro-dot checksum nodes around the inner border
    final seedByte = int.tryParse(cleanCode.isNotEmpty ? cleanCode.substring(0, math.min(2, cleanCode.length)) : '0', radix: 16) ?? 0;
    for (var b = 0; b < 8; b++) {
      final angle = (2 * math.pi * b) / 8 - math.pi / 2;
      final bitSet = ((seedByte >> b) & 1) == 1;
      final r = bitSet ? innerR + 4.5 : innerR - 4.5;
      final pt = Offset(center.dx + r * math.cos(angle), center.dy + r * math.sin(angle));
      canvas.drawCircle(pt, bitSet ? 2.6 : 1.5, dotPaint);
    }

    // Subtle guilloché star lines inside center
    final subtleStar = Paint()
      ..color = color.withOpacity(0.10)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(center, midR * 0.58, subtleStar);

    // Center monogram: A · አ · E
    final monogram = TextPainter(
      text: TextSpan(
        text: 'A · አ · E',
        style: TextStyle(
          color: color,
          fontSize: 22,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.5,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    monogram.paint(
      canvas,
      center - Offset(monogram.width / 2, monogram.height / 2 + 12),
    );

    final verified = TextPainter(
      text: TextSpan(
        text: 'VERIFIED PAID',
        style: TextStyle(
          color: accentColor,
          fontSize: 13,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.4,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    verified.paint(
      canvas,
      center - Offset(verified.width / 2, -10),
    );

    final codePainter = TextPainter(
      text: TextSpan(
        text: record.verificationCode,
        style: TextStyle(
          color: color,
          fontSize: 9.5,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    codePainter.paint(
      canvas,
      center - Offset(codePainter.width / 2, -30),
    );

    final issuer = TextPainter(
      text: TextSpan(
        text: record.issuerName.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 8.5,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout(maxWidth: innerR * 1.65);
    issuer.paint(
      canvas,
      center - Offset(issuer.width / 2, innerR * 0.62),
    );

    final app = TextPainter(
      text: TextSpan(
        text: 'AZIE AVC INTEGRATED PLATFORM',
        style: TextStyle(
          color: color,
          fontSize: 7.2,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    )..layout(maxWidth: innerR * 1.65);
    app.paint(
      canvas,
      center + Offset(-app.width / 2, innerR * 0.48),
    );
  }

  @override
  bool shouldRepaint(covariant _DigitalStampPainter oldDelegate) {
    return oldDelegate.record != record ||
        oldDelegate.color != color ||
        oldDelegate.accentColor != accentColor;
  }
}
