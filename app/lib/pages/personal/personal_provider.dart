import 'package:example_template/data/record_data.dart';

Iterable<RecordData> personalGroups(RecordData db) =>
    rows(db, 'groups').where((g) => g['archived'] != true);
