import 'package:example_template/data/record_data.dart';

RecordData? memberByName(RecordData group, String name) =>
    rows(group, 'members').where((m) => m['name'] == name).firstOrNull;
