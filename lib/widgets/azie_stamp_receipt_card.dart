import 'package:flutter/material.dart';

import '../data/azie_stamp_receipt.dart';

class AzieStampReceiptCard extends StatelessWidget {
  final AzieStampReceipt receipt;
  final String? currentArchiveSha256;
  final VoidCallback? onVerifyPressed;

  const AzieStampReceiptCard({
    super.key,
    required this.receipt,
    this.currentArchiveSha256,
    this.onVerifyPressed,
  });

  bool get _hasCandidateHash =>
      currentArchiveSha256 != null && currentArchiveSha256!.trim().isNotEmpty;

  bool get _isVerified =>
      _hasCandidateHash && receipt.matchesArchiveSha256(currentArchiveSha256!);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isVerified = _isVerified;

    final Color statusColor;
    final IconData statusIcon;
    final String statusText;

    if (!_hasCandidateHash) {
      statusColor = theme.colorScheme.secondary;
      statusIcon = Icons.schedule;
      statusText = 'Awaiting Archive Hash';
    } else if (isVerified) {
      statusColor = Colors.green.shade700;
      statusIcon = Icons.verified_user;
      statusText = 'SHA-256 Verified';
    } else {
      statusColor = theme.colorScheme.error;
      statusIcon = Icons.gpp_bad;
      statusText = 'Hash Mismatch / Tampered';
    }

    final directionIcon =
        receipt.directionIndicator.toUpperCase() == 'DOWN'
            ? Icons.south
            : Icons.north;

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: statusColor.withValues(alpha: 0.45), width: 1.2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(directionIcon, color: const Color(0xFF0047AB)),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '${receipt.position.amharicLabel} • ${receipt.position.englishLabel}',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Receipt: ${receipt.receiptId}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Chip(
                  avatar: Icon(statusIcon, size: 16, color: statusColor),
                  label: Text(
                    statusText,
                    style: TextStyle(
                      color: statusColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  side: BorderSide(color: statusColor.withValues(alpha: 0.4)),
                ),
              ],
            ),
            const Divider(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 84,
                  height: 52,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: theme.colorScheme.outlineVariant),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Image.asset(
                    AzieStampReceipt.signatureAssetPath,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Center(
                      child: Icon(Icons.draw, size: 22),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        AzieStampReceipt.founderNameEn,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        AzieStampReceipt.founderNameAm,
                        style: theme.textTheme.bodyMedium,
                      ),
                      Text(
                        AzieStampReceipt.roleTitleEn,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: <Widget>[
                Text(
                  receipt.paid ? 'Status: PAID' : 'Status: UNPAID',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const Spacer(),
                Text(
                  receipt.issuedAtUtc.toIso8601String(),
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            SelectableText(
              'SHA-256: ${receipt.archiveSha256}',
              style: theme.textTheme.bodySmall?.copyWith(fontFamily: 'monospace'),
            ),
            if (onVerifyPressed != null) ...<Widget>[
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton.icon(
                  onPressed: onVerifyPressed,
                  icon: const Icon(Icons.fact_check_outlined),
                  label: const Text('Re-verify Archive'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
