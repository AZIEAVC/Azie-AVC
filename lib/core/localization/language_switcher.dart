import 'package:flutter/material.dart';
import 'app_localizations.dart';

class LanguageSwitcher extends StatelessWidget {
  final AppLocaleController controller;

  const LanguageSwitcher({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return PopupMenuButton<AppLanguage>(
          tooltip: controller.t('settings_language'),
          icon: const Icon(Icons.translate),
          initialValue: controller.current,
          onSelected: controller.setLanguage,
          itemBuilder: (context) => AppLanguage.values
              .map(
                (lang) => PopupMenuItem<AppLanguage>(
                  value: lang,
                  child: Row(
                    children: [
                      if (lang == controller.current)
                        const Icon(Icons.check, size: 18)
                      else
                        const SizedBox(width: 18),
                      const SizedBox(width: 8),
                      Text(lang.label),
                    ],
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }
}
