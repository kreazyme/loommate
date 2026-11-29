import 'package:example_template/common/screen.dart';
import 'package:example_template/data/transaction_history.dart';
import 'package:example_template/pages/finance/widgets/finance_overview.dart';
import 'package:example_template/common/widgets/transaction_row.dart';
import 'package:example_template/data/ledger.dart';
import 'finance_provider.dart';

class FinancePage extends ScreenPage {
  const FinancePage({
    super.key,
    required super.dataProvider,
    required super.route,
  });
  @override
  State<ScreenPage> createState() => _FinanceState();
}

class _FinanceState extends ScreenState {
  @override
  Widget buildPage() {
    final tx = transactionHistory(group);
    final tab = val('tab', tabs.first);
    return layout('Chia tiền', [
      segments(tabs, tab, (s) => select('tab', s)),
      if (!editable) empty('Nhóm đang ở chế độ chỉ xem.'),
      if (tab == tabs.first) ...[
        if (editable)
          btn(
            'Ghi giao dịch',
            () => open(path('transaction')),
            icon: Icons.add,
          ),
        pick('filter', 'Loại giao dịch', ['Tất cả', ...types.values]),
        ...filteredTx(tx),
      ] else if (tab == tabs[1]) ...[
        section('Số dư thành viên'),
        for (final e in balances(group).entries)
          tile(
            e.key,
            e.value == 0
                ? 'Đã cân bằng'
                : e.value > 0
                ? 'Được nhận'
                : 'Cần trả',
            Icons.person_outline,
            () => open(path('balance', e.key)),
            end: money(e.value.abs(), currency),
            tone: e.value < 0 ? loss : gain,
          ),
        section('Đề xuất trả nợ'),
        if (editable)
          btn(
            group['directDebt'] == true
                ? 'Bật tối giản nợ'
                : 'Xem nợ trực tiếp',
            () => editGroup(
              (g) => g['directDebt'] = g['directDebt'] != true,
              stay: true,
            ),
            primary: false,
          ),
        for (final p in settlements(group))
          tile(
            '${p.from} trả ${p.to}',
            editable ? 'Ghi nhận đã trả' : 'Khoản cần trả',
            Icons.swap_horiz,
            editable
                ? () => open(
                    Uri(
                      path: path('transaction'),
                      queryParameters: {
                        'from': p.from,
                        'to': p.to,
                        'amount': '${p.amount}',
                      },
                    ).toString(),
                  )
                : null,
            end: money(p.amount, currency),
          ),
        if (settlements(group).isEmpty) empty('Cả nhóm đã cân bằng.'),
      ] else
        ...overview(tx),
    ], caption: group['name']);
  }

  List<Widget> filteredTx(List<RecordData> tx) {
    final items = tx.where(
      (t) => draft['filter'] == 'Tất cả' || types[t['type']] == draft['filter'],
    );
    return items.isEmpty
        ? [empty('Chưa có giao dịch trong mục này.')]
        : items.map(txRow).toList();
  }
}
