import 'package:intl/intl.dart';
import 'record_data.dart';

const types = {'chi': 'Chi phí', 'thu': 'Khoản thu', 'tra': 'Trả nợ'};
const categories = [
  'Ăn uống',
  'Lưu trú',
  'Di chuyển',
  'Tiền nhà',
  'Tiện ích',
  'Khác',
];
const splits = ['Chia đều', 'Theo tỷ trọng', 'Số tiền cụ thể', 'Theo từng món'];
num decimal(String s) =>
    num.tryParse(s.trim().replaceAll(',', '.')) ?? double.nan;
int parseAmount(String s, String cur) {
  final v = decimal(s) * scale(cur);
  if (!v.isFinite ||
      v <= 0 ||
      v > 9007199254740991 ||
      (v - v.round()).abs() > .00001) {
    throw const FormatException('Số tiền phải dương và đúng đơn vị tiền tệ.');
  }
  return v.round();
}

void convertLedger(RecordData g, String cur, String input) {
  final rate = decimal(input);
  if (!rate.isFinite || rate <= 0) {
    throw const FormatException('Nhập tỷ giá lớn hơn 0.');
  }
  for (final t in rows(g, 'tx')) {
    final amount = t['total'] * rate * scale(cur) / scale(g['currency']);
    if (!amount.isFinite || amount < .5 || amount > 9007199254740991) {
      throw const FormatException('Tỷ giá nằm ngoài phạm vi số tiền.');
    }
    final total = amount.round() as int;
    t['total'] = total;
    t['paid'] = <String, int>{(t['paid'] as RecordData).keys.first: total};
    final lines = (t['lines'] as List?)?.cast<RecordData>() ?? [];
    if (lines.isEmpty) {
      t['shares'] = distribute(total, Map<String, num>.from(t['shares']));
      continue;
    }
    final amounts = distribute(total, {
      for (var i = 0; i < lines.length; i++) '$i': lines[i]['amount'],
    });
    for (var i = 0; i < lines.length; i++) {
      final amount = amounts['$i'] ?? 0;
      if (amount == 0) {
        throw const FormatException(
          'Tỷ giá làm một món nhỏ hơn đơn vị tiền mới.',
        );
      }
      lines[i]['amount'] = amount;
    }
    t['shares'] = itemShares(total, lines);
    t['split'] = splits.last;
  }
}

Map<String, int> itemShares(int total, List<RecordData> lines) {
  final weights = <String, double>{};
  for (final line in lines) {
    final people = (line['members'] as List).cast<String>();
    if (people.isEmpty) {
      throw const FormatException('Chọn người dùng cho từng món.');
    }
    final part = (line['amount'] as int) / people.length;
    for (final member in people) {
      weights[member] = (weights[member] ?? 0) + part;
    }
  }
  return distribute(total, weights);
}

int scale(String currency) => currency == 'VND' ? 1 : 100;
String money(int minor, String currency) => NumberFormat.currency(
  locale: 'vi_VN',
  symbol: {'VND': '₫', 'USD': 'US\$', 'EUR': '€', 'THB': '฿'}[currency],
  decimalDigits: scale(currency) == 1 ? 0 : 2,
).format(minor / scale(currency));

Map<String, int> distribute(int total, Map<String, num> weights) {
  final sum = weights.values.fold<num>(0, (a, b) => a + b);
  if (sum <= 0 || !sum.isFinite) {
    throw const FormatException('Chọn ít nhất một phần dương.');
  }
  final result = <String, int>{};
  final remainder = <String, double>{};
  for (final e in weights.entries) {
    final part = total * (e.value / sum);
    result[e.key] = part.floor();
    remainder[e.key] = part - part.floor();
  }
  final order = weights.keys.toList()
    ..sort((a, b) => remainder[b]!.compareTo(remainder[a]!));
  var left = total - result.values.fold(0, (a, b) => a + b);
  for (final key in order) {
    if (left-- <= 0) break;
    result[key] = (result[key] ?? 0) + 1;
  }
  return result;
}

Map<String, int> balances(RecordData g) {
  final result = {for (final m in rows(g, 'members')) m['name'] as String: 0};
  for (final tx in rows(g, 'tx')) {
    final sign = tx['type'] == 'thu' ? -1 : 1;
    for (final field in ['paid', 'shares']) {
      final direction = field == 'paid' ? sign : -sign;
      (tx[field] as Map<String, dynamic>).forEach((name, amount) {
        result[name] = (result[name] ?? 0) + direction * (amount as int);
      });
    }
  }
  return result;
}

typedef Payment = ({String from, String to, int amount});
List<Payment> settlements(RecordData g) {
  if (g['directDebt'] == true) {
    final pairs = <(String, String), int>{};
    for (final tx in rows(g, 'tx')) {
      final payer = (tx['paid'] as Map).keys.first as String;
      (tx['shares'] as RecordData).forEach((person, amount) {
        if (person == payer) return;
        final key = person.compareTo(payer) < 0
            ? (person, payer)
            : (payer, person);
        final sign =
            (key.$1 == person ? 1 : -1) * (tx['type'] == 'thu' ? -1 : 1);
        pairs[key] = (pairs[key] ?? 0) + sign * (amount as int);
      });
    }
    return [
      for (final e in pairs.entries)
        if (e.value != 0)
          (
            from: e.value > 0 ? e.key.$1 : e.key.$2,
            to: e.value > 0 ? e.key.$2 : e.key.$1,
            amount: e.value.abs(),
          ),
    ];
  }
  final b = balances(g);
  final people = b.keys.toList()
    ..sort((a, c) => (b[a] ?? 0).compareTo(b[c] ?? 0));
  int i = 0, j = people.length - 1;
  final result = <Payment>[];
  while (i < j) {
    final a = people[i], c = people[j], debt = -(b[a] ?? 0), credit = b[c] ?? 0;
    if (debt <= 0 || credit <= 0) break;
    final amount = debt < credit ? debt : credit;
    result.add((from: a, to: c, amount: amount));
    b[a] = amount - debt;
    b[c] = credit - amount;
    if (amount == debt) i++;
    if (amount == credit) j--;
  }
  return result;
}
