import 'package:example_template/data/repositories/onboarding_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final splashOnboardingProvider = Provider<OnboardingRepository>(
  (ref) => OnboardingRepository(SharedPreferences.getInstance),
);
