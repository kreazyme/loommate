import 'package:example_template/common/screen.dart';
import 'package:example_template/data/ledger.dart';

extension TransactionRow on ScreenState {
  Widget txRow(RecordData t) => tile(
    t['name'],
    '${types[t['type']]} · ${niceDate(t['date'])}',
    t['type'] == 'chi' ? Icons.north_east : Icons.south_west,
    () => open(path('tx', t['id'])),
    end: money(t['total'], currency),
    tone: t['type'] == 'thu' ? gain : purple,
  );
}
