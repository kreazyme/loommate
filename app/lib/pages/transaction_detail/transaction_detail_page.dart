import 'package:example_template/common/screen.dart';
import 'package:example_template/data/ledger.dart';
import 'package:example_template/common/widgets/finance_summary.dart';
import 'transaction_detail_provider.dart';

class TransactionDetailPage extends ScreenPage {
  const TransactionDetailPage({
    super.key,
    required super.dataProvider,
    required super.route,
  });
  @override
  State<ScreenPage> createState() => _TransactionDetailState();
}

class _TransactionDetailState extends ScreenState {
  @override
  Widget buildPage() {
    final t = transactionById(group, id);
    if (t == null) return missing();
    return layout(t['name'], [
      summary(
        types[t['type']] ?? '',
        money(t['total'], currency),
        niceDate(t['date']),
      ),
      section(
        t['type'] == 'tra'
            ? 'Người gửi'
            : t['type'] == 'thu'
            ? 'Người nhận tiền'
            : 'Người trả tiền',
      ),
      ...ledger(t['paid']),
      for (final l in (t['lines'] ?? []))
        tile(
          l['name'],
          l['members'].join(', '),
          Icons.receipt_long_outlined,
          null,
          end: money(l['amount'], currency),
        ),
      section(
        t['type'] == 'tra'
            ? 'Người nhận'
            : t['type'] == 'thu'
            ? 'Phần mỗi người hưởng'
            : 'Phần mỗi người chịu',
      ),
      ...ledger(t['shares']),
      if (editable) ...[
        btn(
          'Sửa giao dịch',
          () => open(path('transaction', id)),
          primary: false,
        ),
        TextButton(
          onPressed: () =>
              removeItem('tx', 'Xóa giao dịch', 'Số dư sẽ được tính lại.'),
          child: const Text('Xóa giao dịch', style: TextStyle(color: loss)),
        ),
      ],
    ], caption: t['category']);
  }

  List<Widget> ledger(RecordData entries) => [
    for (final e in entries.entries)
      tile(
        e.key,
        '',
        Icons.person_outline,
        null,
        end: money(e.value, currency),
      ),
  ];
}
