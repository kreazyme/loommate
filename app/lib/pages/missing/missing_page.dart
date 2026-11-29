import '../../common/screen.dart';
import 'missing_provider.dart';

class MissingPage extends ScreenPage {
  const MissingPage({
    super.key,
    required super.dataProvider,
    required super.route,
  });
  @override
  State<ScreenPage> createState() => _MissingState();
}

class _MissingState extends ScreenState {
  @override
  Widget buildPage() => missing(title: missingTitle);
}
