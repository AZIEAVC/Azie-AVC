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
        'VERIFIED PAYMENT — ${r.appName} / ${PaymentStampService.defaultAppNameAmharic}$zw\n'
        'Authority: ${r.authorityTitle}\n'
        'Issued By: ${r.issuerName} / ${PaymentStampService.defaultIssuerNameAmharic}\n'
        'Stamp ID: ${r.stampId}\n'
        'Payer: ${r.payerName}\n'
        'Amount: ${r.amountText}\n'
        'Reference: ${r.paymentReference}\n'
        'Date: ${r.formattedDate}\n'
        'Time: ${r.formattedTime}\n'
        'Code: ${r.verificationCode}';
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Signed bilingual receipt copied.')),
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
          'Bilingual circular seal (English & Amharic) with center logo, HMAC micro-ticks, authority title, date, and time.',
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
                  width: 310,
                  height: 310,
                  child: CustomPaint(
                    painter: _BilingualCircularStampPainter(
                      record: record,
                      primaryColor: const Color(0xFF0B4F6C),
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
                  Text(
                    'Issuer: ${record.issuerName} (${PaymentStampService.defaultIssuerNameAmharic})',
                  ),
                  Text(
                    'App: ${record.appName} (${PaymentStampService.defaultAppNameAmharic})',
                  ),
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
            label: const Text('Copy Bilingual Receipt'),
          ),
        ],
      ],
    );
  }
}

class _BilingualCircularStampPainter extends CustomPainter {
  final PaymentStampRecord record;
  final Color primaryColor;
  final Color accentColor;

  const _BilingualCircularStampPainter({
    required this.record,
    required this.primaryColor,
    required this.accentColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerR = math.min(size.width, size.height) / 2 - 4;
    final textTrackR = outerR - 14;
    final tickOuterR = outerR - 28;
    final innerR = outerR - 44;

    final outerPaint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;

    final thinPaint = Paint()
      ..color = primaryColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;

    final tickPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final dotPaint = Paint()
      ..color = accentColor.withOpacity(0.9)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(center, outerR, outerPaint);
    canvas.drawCircle(center, tickOuterR, thinPaint);
    canvas.drawCircle(center, innerR, thinPaint);

    // Curved bilingual text around the circular path:
    // Top arc: Full Name (English + Amharic)
    _drawArcText(
      canvas: canvas,
      center: center,
      radius: textTrackR,
      text: '${record.issuerName.toUpperCase()} • ${PaymentStampService.defaultIssuerNameAmharic}',
      startAngle: -math.pi * 0.94,
      sweepAngle: math.pi * 0.88,
      clockwise: true,
      style: TextStyle(
        color: primaryColor,
        fontSize: 8.6,
        fontWeight: FontWeight.w700,
      ),
    );

    // Bottom arc: App Full Name (English + Amharic)
    _drawArcText(
      canvas: canvas,
      center: center,
      radius: textTrackR,
      text: '${record.appName.toUpperCase()} • ${PaymentStampService.defaultAppNameAmharic}',
      startAngle: math.pi * 0.94,
      sweepAngle: math.pi * 0.88,
      clockwise: false,
      style: TextStyle(
        color: accentColor,
        fontSize: 8.2,
        fontWeight: FontWeight.w700,
      ),
    );

    // Hidden Feature 1: 72 HMAC micro-ticks
    final cleanCode = record.verificationCode.replaceAll('-', '');
    for (var i = 0; i < 72; i++) {
      final angle = (2 * math.pi * i) / 72;
      final ch = cleanCode.isNotEmpty ? cleanCode.codeUnitAt(i % cleanCode.length) : 0;
      final isLong = ((ch + i) % 3) == 0;
      final len = isLong ? 7.0 : 3.2;
      final p1 = Offset(
        center.dx + tickOuterR * math.cos(angle),
        center.dy + tickOuterR * math.sin(angle),
      );
      final p2 = Offset(
        center.dx + (tickOuterR - len) * math.cos(angle),
        center.dy + (tickOuterR - len) * math.sin(angle),
      );
      canvas.drawLine(p1, p2, tickPaint);
    }

    // Hidden Feature 2: 8 inner checksum dots
    final seedByte = int.tryParse(
          cleanCode.isNotEmpty ? cleanCode.substring(0, math.min(2, cleanCode.length)) : '0',
          radix: 16,
        ) ??
        0;
    for (var b = 0; b < 8; b++) {
      final angle = (2 * math.pi * b) / 8 - math.pi / 2;
      final bitSet = ((seedByte >> b) & 1) == 1;
      final r = bitSet ? innerR + 4.0 : innerR - 4.0;
      canvas.drawCircle(
        Offset(center.dx + r * math.cos(angle), center.dy + r * math.sin(angle)),
        bitSet ? 2.5 : 1.4,
        dotPaint,
      );
    }

    // Center logo mark: A · አ · E + VERIFIED PAID + HMAC Code
    final logo = TextPainter(
      text: TextSpan(
        text: 'A · አ · E',
        style: TextStyle(
          color: primaryColor,
          fontSize: 23,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.4,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    logo.paint(canvas, center - Offset(logo.width / 2, logo.height / 2 + 16));

    final badge = TextPainter(
      text: TextSpan(
        text: 'VERIFIED PAID',
        style: TextStyle(
          color: accentColor,
          fontSize: 12.5,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    badge.paint(canvas, center - Offset(badge.width / 2, -6));

    final code = TextPainter(
      text: TextSpan(
        text: record.verificationCode,
        style: TextStyle(
          color: primaryColor,
          fontSize: 9.2,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    code.paint(canvas, center - Offset(code.width / 2, 14));
  }

  void _drawArcText({
    required Canvas canvas,
    required Offset center,
    required double radius,
    required String text,
    required double startAngle,
    required double sweepAngle,
    required bool clockwise,
    required TextStyle style,
  }) {
    final chars = text.runes.map(String.fromCharCode).toList();
    if (chars.isEmpty) return;

    final step = sweepAngle / chars.length;
    for (var i = 0; i < chars.length; i++) {
      final angle = clockwise
          ? startAngle + step * (i + 0.5)
          : startAngle - step * (i + 0.5);
      final tp = TextPainter(
        text: TextSpan(text: chars[i], style: style),
        textDirection: TextDirection.ltr,
      )..layout();

      canvas.save();
      final pos = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      canvas.translate(pos.dx, pos.dy);
      canvas.rotate(clockwise ? angle + math.pi / 2 : angle - math.pi / 2);
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _BilingualCircularStampPainter oldDelegate) {
    return oldDelegate.record != record ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.accentColor != accentColor;
  }
}
