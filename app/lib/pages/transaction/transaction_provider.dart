import '../../data/record_data.dart';
import '../../data/ledger.dart';

RecordData buildTransaction({
  required RecordData draft,
  required List<String> names,
  required String currency,
  required String id,
}) {
  String str(String key) => draft[key]?.toString().trim() ?? '';
  final type = types.entries.firstWhere((e) => e.value == str('type')).key;
  final amount = parseAmount(str('amount'), currency),
      payer = str('payer'),
      split = str('split');
  final shares = <String, int>{},
      weights = <String, num>{},
      lines = <RecordData>[];
  if (type == 'tra') {
    if (payer == str('receiver')) {
      throw const FormatException('Người gửi và người nhận phải khác nhau.');
    }
    shares[str('receiver')] = amount;
  } else if (split == splits.last) {
    var sum = 0;
    for (final k in draft['lineKeys']) {
      final price = parseAmount(str('lineAmount$k'), currency);
      final members = names.where((n) => draft['line$k:$n'] == true).toList();
      sum += price;
      lines.add({
        'name': str('lineName$k'),
        'amount': price,
        'members': members,
      });
    }
    if (sum != amount) {
      throw const FormatException('Tổng các món phải bằng số tiền giao dịch.');
    }
    shares.addAll(itemShares(amount, lines));
  } else {
    for (final n in names.where((n) => draft['use:$n'] == true)) {
      final part = split == splits.first ? 1 : decimal(str('$split:$n'));
      if (!part.isFinite || part < 0) {
        throw const FormatException('Phần chia phải là số không âm.');
      }
      weights[n] = part;
      if (split == splits[2]) {
        shares[n] = part == 0 ? 0 : parseAmount(str('$split:$n'), currency);
      }
    }
    if (split == splits[2]) {
      if (shares.values.fold(0, (a, b) => a + b) != amount) {
        throw const FormatException(
          'Tổng các phần phải bằng số tiền giao dịch.',
        );
      }
    } else {
      shares.addAll(distribute(amount, weights));
    }
  }
  return {
    'id': id,
    'type': type,
    'name': str('name'),
    'date': str('date'),
    'total': amount,
    'paid': {payer: amount},
    'shares': shares,
    'lines': lines,
    'weights': weights,
    'split': split,
    'category': type == 'tra' ? 'Trả nợ' : str('category'),
  };
}
