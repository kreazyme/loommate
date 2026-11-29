import 'package:example_template/data/record_data.dart';

RecordData? transactionById(RecordData group, String id) =>
    rows(group, 'tx').where((t) => t['id'] == id).firstOrNull;
