import 'package:example_template/common/screen.dart';
import 'package:example_template/common/widgets/agenda_record_form.dart';
import 'pass_form_provider.dart';

class PassFormPage extends ScreenPage {
  const PassFormPage({
    super.key,
    required super.dataProvider,
    required super.route,
  });
  @override
  State<ScreenPage> createState() => _PassFormState();
}

class _PassFormState extends ScreenState {
  @override
  Widget buildPage() {
    return itemForm('wallet', buildPass);
  }
}
