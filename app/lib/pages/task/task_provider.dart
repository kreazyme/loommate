import 'package:example_template/data/record_data.dart';

RecordData? taskById(RecordData group, String id) =>
    rows(group, 'tasks').where((record) => record['id'] == id).firstOrNull;
