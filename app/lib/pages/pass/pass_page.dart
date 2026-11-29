import 'package:example_template/common/screen.dart';
import 'package:example_template/common/widgets/agenda_record_detail.dart';
import 'pass_provider.dart';

class PassPage extends ScreenPage {
  const PassPage({
    super.key,
    required super.dataProvider,
    required super.route,
  });
  @override
  State<ScreenPage> createState() => _PassState();
}

class _PassState extends ScreenState {
  @override
  Widget buildPage() {
    return recordDetail(passById(group, id), 'wallet');
  }
}
