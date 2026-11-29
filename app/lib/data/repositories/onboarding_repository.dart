import 'package:shared_preferences/shared_preferences.dart';

class OnboardingRepository {
  OnboardingRepository(this._preferences);
  final Future<SharedPreferences> Function() _preferences;

  Future<bool> isComplete() async =>
      (await _preferences()).getBool('onboarding') ?? false;
  Future<void> markComplete() async {
    await (await _preferences()).setBool('onboarding', true);
  }
}
