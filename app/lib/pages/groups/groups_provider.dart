import 'package:example_template/data/record_data.dart';

List<RecordData> visibleGroups(RecordData db, bool archived) => rows(
  db,
  'groups',
).where((g) => (g['archived'] == true) == archived).toList();
