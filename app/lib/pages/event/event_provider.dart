import 'package:example_template/data/record_data.dart';

RecordData? eventById(RecordData group, String id) =>
    rows(group, 'events').where((record) => record['id'] == id).firstOrNull;
