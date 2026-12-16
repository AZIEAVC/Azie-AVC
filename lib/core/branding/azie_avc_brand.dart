import 'package:material_ui/material_ui.dart';

class AzieAvcBrand {
  static const String appName = 'Azie AVC';
  static const String tagline = 'Integrated Digital Platform & Research Center';
  static const String logoAssetPath = 'assets/branding/azie_avc_logo.png';

  static const Color primaryDeepBlue = Color(0xFF0D47A1);
  static const Color darkCanvasNavy = Color(0xFF0B1017);
  static const Color accentElectricCyan = Color(0xFF00ACC1);
  static const Color accentNeonMagenta = Color(0xFFD946EF);
  static const Color warmGoldAccent = Color(0xFFFFB300);

  static ThemeData lightTheme() {
    final scheme = ColorScheme.fromSeed(
      seedColor: primaryDeepBlue,
      primary: primaryDeepBlue,
      secondary: accentElectricCyan,
      tertiary: warmGoldAccent,
      brightness: Brightness.light,
    );

    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }

  static ThemeData darkTheme() {
    final scheme = ColorScheme.fromSeed(
      seedColor: primaryDeepBlue,
      primary: const Color(0xFF42A5F5),
      secondary: accentElectricCyan,
      tertiary: accentNeonMagenta,
      surface: darkCanvasNavy,
      brightness: Brightness.dark,
    );

    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: darkCanvasNavy,
      useMaterial3: true,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: darkCanvasNavy,
        foregroundColor: scheme.onSurface,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFF121A26),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }
}

class AzieAvcBrandMark extends StatelessWidget {
  final double size;
  final bool showWordmark;

  const AzieAvcBrandMark({
    super.key,
    this.size = 34,
    this.showWordmark = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final badge = ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.24),
      child: SizedBox(
        width: size,
        height: size,
        child: Image.asset(
          AzieAvcBrand.logoAssetPath,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => CustomPaint(
            painter: _AeMonogramPainter(
              primary: theme.colorScheme.primary,
              secondary: theme.colorScheme.secondary,
              accent: theme.colorScheme.tertiary,
            ),
          ),
        ),
      ),
    );

    if (!showWordmark) return badge;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        badge,
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              AzieAvcBrand.appName,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: 0.4,
              ),
            ),
            Text(
              AzieAvcBrand.tagline,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _AeMonogramPainter extends CustomPainter {
  final Color primary;
  final Color secondary;
  final Color accent;

  _AeMonogramPainter({
    required this.primary,
    required this.secondary,
    required this.accent,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [primary, secondary],
      ).createShader(rect);

    canvas.drawRect(rect, bgPaint);

    final arcPaint = Paint()
      ..color = accent.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.06
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromLTWH(size.width * 0.14, size.height * 0.14, size.width * 0.72, size.height * 0.72),
      0.4,
      5.4,
      false,
      arcPaint,
    );
  }
  @override
  bool shouldRepaint(covariant _AeMonogramPainter oldDelegate) => false;
}
