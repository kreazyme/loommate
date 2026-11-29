import 'package:example_template/data/record_data.dart';

Iterable<RecordData> pendingPersonalTasks(
  RecordData group,
  String memberName,
) => rows(
  group,
  'tasks',
).where((task) => task['who'] == memberName && task['done'] != true);
