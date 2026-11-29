import 'package:example_template/data/record_data.dart';

List<RecordData> transactionHistory(RecordData group) =>
    rows(group, 'tx').reversed.toList()
      ..sort((a, b) => b['date'].compareTo(a['date']));
