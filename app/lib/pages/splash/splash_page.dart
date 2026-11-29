import 'splash_provider.dart';
import 'package:example_template/common/app_router.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> {
  @override
  void initState() {
    super.initState();
    init();
  }

  Future<void> init() async {
    final onboarding = ref.read(splashOnboardingProvider);
    await onboarding.markComplete();
    await Future<void>.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    final complete = await onboarding.isComplete();
    if (mounted) {
      context.go(complete ? AppRoutePaths.home : AppRoutePaths.onboarding);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: Text('Splash Page')));
  }
}
