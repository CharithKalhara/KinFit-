import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

final appSettings = AppSettings();

class AppSettings extends ChangeNotifier {
  bool largeText = false;
  bool voiceFeedback = true;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    largeText = prefs.getBool('kinfit.largeText') ?? false;
    voiceFeedback = prefs.getBool('kinfit.voice') ?? true;
  }

  Future<void> setLargeText(bool value) async {
    largeText = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('kinfit.largeText', value);
  }

  Future<void> setVoiceFeedback(bool value) async {
    voiceFeedback = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('kinfit.voice', value);
  }
}
