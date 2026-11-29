import 'package:example_template/common/screen.dart';
import 'package:example_template/common/widgets/agenda_record_form.dart';
import 'task_form_provider.dart';

class TaskFormPage extends ScreenPage {
  const TaskFormPage({
    super.key,
    required super.dataProvider,
    required super.route,
  });
  @override
  State<ScreenPage> createState() => _TaskFormState();
}

class _TaskFormState extends ScreenState {
  @override
  Widget buildPage() {
    return itemForm('tasks', buildTask);
  }
}
