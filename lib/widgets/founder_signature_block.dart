import 'package:flutter/material.dart';

class FounderSignatureBlock extends StatelessWidget {
  final String authorityTitle;
  final String formattedDate;
  final String formattedTime;
  final String assetPath;

  const FounderSignatureBlock({
    super.key,
    required this.authorityTitle,
    required this.formattedDate,
    required this.formattedTime,
    this.assetPath = 'assets/signatures/founder_signature.png',
  });

  @override
  Widget build(BuildContext context) {
    const royalBlue = Color(0xFF0047AB);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        SizedBox(
          height: 68,
          width: 210,
          child: Image.asset(
            assetPath,
            fit: BoxFit.contain,
            color: royalBlue,
            colorBlendMode: BlendMode.srcIn,
            errorBuilder: (context, error, stackTrace) => Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: royalBlue.withOpacity(0.5), width: 1.2),
                ),
              ),
              child: Text(
                'Signature pending asset',
                style: TextStyle(
                  fontSize: 11,
                  fontStyle: FontStyle.italic,
                  color: royalBlue.withOpacity(0.75),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          authorityTitle,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 13,
            color: royalBlue,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          'Date: $formattedDate   |   Time: $formattedTime',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 12,
            color: royalBlue,
            letterSpacing: 0.4,
          ),
        ),
      ],
    );
  }
}
