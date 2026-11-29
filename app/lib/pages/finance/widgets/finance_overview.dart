import 'package:example_template/common/widgets/transaction_row.dart';
import 'package:example_template/common/screen.dart';
import 'package:example_template/common/widgets/finance_summary.dart';
import 'package:example_template/pages/finance/widgets/total_card.dart';

extension FinanceOverview on ScreenState {
  List<Widget> overview(List<RecordData> tx) {
    const all = 'Toàn bộ thời gian';
    final months = {
      all,
      today().substring(0, 7),
      for (final t in tx) t['date'].substring(0, 7) as String,
    }.toList();
    if (!months.contains(draft['period'])) draft['period'] = all;
    final period = draft['period'];
    final list = tx
        .where((t) => period == all || t['date'].startsWith(period))
        .toList();
    final expense = list.where((t) => t['type'] == 'chi');
    int sum(Iterable<RecordData> data) =>
        data.fold(0, (a, t) => a + (t['total'] as int));
    final cost = sum(expense),
        income = sum(list.where((t) => t['type'] == 'thu'));
    final own = balances(group)[memberName] ?? 0;
    return [
      pick('period', 'Kỳ thống kê', months),
      summary(
        'Chi ròng của nhóm',
        money(cost - income, currency),
        'Tổng chi sau khi trừ các khoản thu',
      ),
      LayoutBuilder(
        builder: (context, size) {
          final cards = [
            TotalCard(
              label: 'Tổng chi',
              amount: money(cost, currency),
              spending: true,
            ),
            TotalCard(
              label: 'Tổng thu',
              amount: money(income, currency),
              spending: false,
            ),
          ];
          if (size.maxWidth < 350 ||
              MediaQuery.textScalerOf(context).scale(14) > 19) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [cards.first, const SizedBox(height: 8), cards.last],
            );
          }
          return Row(
            children: [
              Expanded(child: cards.first),
              const SizedBox(width: 8),
              Expanded(child: cards.last),
            ],
          );
        },
      ),
      tile(
        own < 0
            ? 'Bạn cần trả'
            : own > 0
            ? 'Bạn được nhận'
            : 'Bạn đã cân bằng',
        'Công nợ qua tất cả các kỳ',
        Icons.swap_horiz,
        () => select('tab', 'Công nợ'),
        end: money(own.abs(), currency),
      ),
      for (final key in ['category', 'date', 'paid']) ...[
        section(
          {
                'category': 'Chi theo danh mục',
                'date': 'Chi theo ngày',
                'paid': 'Số tiền từng thành viên đã trả',
              }[key] ??
              '',
        ),
        chart(expense, key),
      ],
      section('Giao dịch gần đây'),
      ...list.take(3).map(txRow),
      if (list.isEmpty) empty('Chưa có giao dịch trong kỳ.'),
    ];
  }

  Widget chart(Iterable<RecordData> transactions, String key) {
    final data = <String, int>{};
    for (final t in transactions) {
      final name = key == 'paid'
          ? (t['paid'] as Map).keys.first as String
          : t[key] as String;
      data[name] = (data[name] ?? 0) + (t['total'] as int);
    }
    if (data.isEmpty) return empty('Chưa có chi phí trong kỳ.');
    final max = data.values.reduce((a, b) => a > b ? a : b);
    final entries = data.entries.toList()
      ..sort(
        (a, b) =>
            key == 'date' ? a.key.compareTo(b.key) : b.value.compareTo(a.value),
      );
    return card(
      Column(
        children: [
          for (final e in entries)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(key == 'date' ? niceDate(e.key) : e.key),
                      ),
                      Text(money(e.value, currency)),
                    ],
                  ),
                  const SizedBox(height: 5),
                  LinearProgressIndicator(
                    value: e.value / max,
                    minHeight: 5,
                    borderRadius: BorderRadius.circular(4),
                    backgroundColor: const Color(0xffe8e6e4),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
