import 'package:flutter/foundation.dart';

enum AppLanguage {
  english('en', 'English'),
  amharic('am', 'አማርኛ'),
  oromo('om', 'Afaan Oromo');

  final String code;
  final String label;
  const AppLanguage(this.code, this.label);
}

class AppLocaleController extends ChangeNotifier {
  AppLanguage _current = AppLanguage.english;
  AppLanguage get current => _current;

  void setLanguage(AppLanguage language) {
    if (_current == language) return;
    _current = language;
    notifyListeners();
  }

  String t(String key) => AppStrings.translate(_current.code, key);
}

class AppStrings {
  static const Map<String, Map<String, String>> _values = {
    'en': {
      'app_title': 'Azie AVC',
      'tab_simulation': 'Simulation Lab',
      'tab_pages': 'Text-to-Pages',
      'tab_slides': 'Slide Deck',
      'tab_canvas': 'Interactive Canvas',
      'tab_av_stage': 'AV Stage',
      'settings_language': 'Language',
      'workflow_instructions': 'Instructions',
      'workflow_step_1': '1. Choose a workspace tab below to begin.',
      'workflow_step_2': '2. Work offline; changes save automatically.',
      'workflow_step_3': '3. Export a .azie backup when you finish.',
      'action_save': 'Save',
      'action_export': 'Export .azie',
      'action_import': 'Import .azie',
      'action_reset': 'Reset',
      'status_offline_ready': 'Offline ready',
    },
    'am': {
      'app_title': 'አዚ AVC',
      'tab_simulation': 'የሙከራ ላብ',
      'tab_pages': 'ጽሑፍ-ወደ-ገጾች',
      'tab_slides': 'ስላይድ ዴክ',
      'tab_canvas': 'በይነተገናኝ ካንቫስ',
      'tab_av_stage': 'AV መድረክ',
      'settings_language': 'ቋንቋ',
      'workflow_instructions': 'መመሪያዎች',
      'workflow_step_1': '1. ለመጀመር ከታች ያለውን የስራ ቦታ ትር ይምረጡ።',
      'workflow_step_2': '2. ከመስመር ውጭ ይስሩ፤ ለውጦች በራስ-ሰር ይቀመጣሉ።',
      'workflow_step_3': '3. ሲጨርሱ የ .azie ምትኬ ይላኩ።',
      'action_save': 'አስቀምጥ',
      'action_export': '.azie ላክ',
      'action_import': '.azie አስገባ',
      'action_reset': 'ዳግም አስጀምር',
      'status_offline_ready': 'ከመስመር ውጭ ዝግጁ',
    },
    'om': {
      'app_title': 'Azie AVC',
      'tab_simulation': 'Laabii Yaalii',
      'tab_pages': 'Barreeffama-gara-Fuulaa',
      'tab_slides': 'Islaayidii',
      'tab_canvas': 'Kaanvaasii',
      'tab_av_stage': 'Waltajjii AV',
      'settings_language': 'Afaan',
      'workflow_instructions': 'Qajeelfama',
      'workflow_step_1': '1. Jalqabuuf taabii hojii armaan gadii filadhu.',
      'workflow_step_2': '2. Intarneetii malee hojjedhu; ofumaan olkaa\'ama.',
      'workflow_step_3': '3. Yeroo xumurtu .azie baakaappii baasi.',
      'action_save': 'Olkaa\'i',
      'action_export': '.azie Baasi',
      'action_import': '.azie Galchi',
      'action_reset': 'Haaromsuu',
      'status_offline_ready': 'Intarneetii malee qophii',
    },
  };

  static String translate(String langCode, String key) {
    return _values[langCode]?[key] ?? _values['en']?[key] ?? key;
  }
}
