import 'package:example_template/data/record_data.dart';
import 'package:example_template/data/transaction_history.dart';

Iterable<RecordData> transactionsForMember(RecordData group, String id) =>
    transactionHistory(
      group,
    ).where((t) => t['paid'].containsKey(id) || t['shares'].containsKey(id));
