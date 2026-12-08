import 'package:shared_preferences/shared_preferences.dart';

enum AppLanguage {
  english('EN', 'English'),
  twi('TW', 'Twi'),
  fante('FA', 'Fante'),
  ga('GA', 'Ga'),
  ewe('EW', 'Ewe');

  const AppLanguage(this.code, this.label);

  final String code;
  final String label;
}

class LanguageStore {
  static const _key = 'app_language';

  Future<AppLanguage?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    for (final l in AppLanguage.values) {
      if (l.name == saved) return l;
    }
    return null;
  }

  Future<void> save(AppLanguage language) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, language.name);
  }
}