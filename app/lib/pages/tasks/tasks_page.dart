import 'package:example_template/common/screen.dart';
import 'package:example_template/common/widgets/agenda_collection.dart';
import 'tasks_provider.dart';

class TasksPage extends ScreenPage {
  const TasksPage({
    super.key,
    required super.dataProvider,
    required super.route,
  });
  @override
  State<ScreenPage> createState() => _TasksState();
}

class _TasksState extends ScreenState {
  @override
  Widget buildPage() {
    return collectionView(tasksItems(group), tasks: true);
  }
}
