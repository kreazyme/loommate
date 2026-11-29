import 'package:example_template/common/screen.dart';
import 'package:example_template/common/widgets/transaction_row.dart';
import 'balance_provider.dart';

class BalancePage extends ScreenPage {
  const BalancePage({
    super.key,
    required super.dataProvider,
    required super.route,
  });
  @override
  State<ScreenPage> createState() => _BalanceState();
}

class _BalanceState extends ScreenState {
  @override
  Widget buildPage() {
    final transactions = transactionsForMember(group, id);
    return layout(id, [
      for (final t in transactions) txRow(t),
      if (transactions.isEmpty) empty('Chưa có giao dịch liên quan.'),
    ], caption: 'Công nợ');
  }
}
