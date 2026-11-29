import 'package:example_template/common/screen.dart';
import 'package:example_template/common/widgets/agenda_record_detail.dart';
import 'task_provider.dart';

class TaskPage extends ScreenPage {
  const TaskPage({
    super.key,
    required super.dataProvider,
    required super.route,
  });
  @override
  State<ScreenPage> createState() => _TaskState();
}

class _TaskState extends ScreenState {
  @override
  Widget buildPage() {
    return recordDetail(taskById(group, id), 'tasks');
  }
}
