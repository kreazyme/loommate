import 'package:example_template/common/screen.dart';
import 'package:example_template/pages/welcome/widgets/welcome_view.dart';
import 'welcome_provider.dart';

class WelcomePage extends ScreenPage {
  const WelcomePage({
    super.key,
    required super.dataProvider,
    required super.route,
  });
  @override
  State<ScreenPage> createState() => _WelcomeState();
}

class _WelcomeState extends ScreenState {
  @override
  Widget buildPage() {
    return WelcomeView(onStart: () => open(welcomeDestination));
  }
}
