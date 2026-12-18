import 'package:flutter/material.dart';

import '../data/payment_stamp_service.dart';

class ReceiptVerifierPanel extends StatefulWidget {
  const ReceiptVerifierPanel({super.key});

  @override
  State<ReceiptVerifierPanel> createState() => _ReceiptVerifierPanelState();
}

class _ReceiptVerifierPanelState extends State<ReceiptVerifierPanel> {
  final _passController = TextEditingController();
  final _stampIdController = TextEditingController();
  final _authorityController = TextEditingController(
    text: PaymentStampService.defaultAuthorityTitle,
  );
  final _payerController = TextEditingController();
  final _amountController = TextEditingController();
  final _refController = TextEditingController();
  final _isoController = TextEditingController();
  final _codeController = TextEditingController();

  bool? _isValid;
  String? _statusMessage;

  @override
  void dispose() {
    _passController.dispose();
    _stampIdController.dispose();
    _authorityController.dispose();
    _payerController.dispose();
    _amountController.dispose();
    _refController.dispose();
    _isoController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _verify() {
    final record = PaymentStampRecord(
      stampId: _stampIdController.text.trim(),
      issuerName: PaymentStampService.defaultIssuerName,
      authorityTitle: _authorityController.text.trim(),
      appName: PaymentStampService.defaultAppName,
      payerName: _payerController.text.trim(),
      amountText: _amountController.text.trim(),
      paymentReference: _refController.text.trim(),
      issuedAtIso: _isoController.text.trim(),
      verificationCode: _codeController.text.trim(),
    );

    final ok = PaymentStampService.verifyStamp(
      record: record,
      adminPassphrase: _passController.text.trim(),
    );

    setState(() {
      _isValid = ok;
      _statusMessage = ok
          ? 'VERIFIED: HMAC signature matches receipt fields and passphrase.'
          : 'REJECTED: Receipt was tampered with, fields differ, or passphrase is wrong.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Offline Receipt Verifier',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _passController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Admin Passphrase',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _stampIdController,
              decoration: const InputDecoration(labelText: 'Stamp ID', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _payerController,
              decoration: const InputDecoration(labelText: 'Payer Name', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _amountController,
              decoration: const InputDecoration(labelText: 'Amount', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _refController,
              decoration: const InputDecoration(labelText: 'Payment Reference', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _isoController,
              decoration: const InputDecoration(labelText: 'Issued At (UTC ISO-8601)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _codeController,
              decoration: const InputDecoration(labelText: 'Verification Code', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _verify,
              icon: const Icon(Icons.fact_check_outlined),
              label: const Text('Verify Receipt Integrity'),
            ),
            if (_statusMessage != null) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                _statusMessage!,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: _isValid == true ? Colors.green.shade800 : Colors.red.shade800,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
