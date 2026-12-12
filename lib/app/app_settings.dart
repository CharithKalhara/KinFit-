import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

final appSettings = AppSettings();

class AppSettings extends ChangeNotifier {
  bool onboardingComplete = false;
  bool largeText = false;
  bool voiceFeedback = true;
  bool oledDarkMode = false;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    onboardingComplete = prefs.getBool('kinfit.onboarding.complete') ?? false;
    largeText = prefs.getBool('kinfit.largeText') ?? false;
    voiceFeedback = prefs.getBool('kinfit.voice') ?? true;
    oledDarkMode = prefs.getBool('kinfit.oledDarkMode') ?? false;
  }

  Future<void> completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('kinfit.onboarding.complete', true);
    onboardingComplete = true;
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

  Future<void> setOledDarkMode(bool value) async {
    oledDarkMode = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('kinfit.oledDarkMode', value);
  }
}
