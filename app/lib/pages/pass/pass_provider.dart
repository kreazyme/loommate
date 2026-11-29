import 'package:example_template/data/record_data.dart';

RecordData? passById(RecordData group, String id) =>
    rows(group, 'wallet').where((record) => record['id'] == id).firstOrNull;
