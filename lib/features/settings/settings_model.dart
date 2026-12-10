import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsModel extends ChangeNotifier {
  final SharedPreferencesAsync prefs;
  bool dark;
  String defaultQuery;
  String? photoPath;
  SettingsModel(
    this.prefs, {
    required this.dark,
    required this.defaultQuery,
    this.photoPath,
  });
  Future<void> setDark(bool value) async {
    dark = value;
    notifyListeners();
    await prefs.setBool('darkMode', value);
  }

  Future<void> setQuery(String value) async {
    defaultQuery = value;
    notifyListeners();
    await prefs.setString('bookie_default_query', value);
  }

  Future<void> setPhoto(String path) async {
    photoPath = path;
    notifyListeners();
    await prefs.setString('bookie_photo', path);
  }
}
