import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef RecordData = Map<String, dynamic>;
List<RecordData> rows(RecordData item, String field) =>
    (item[field] as List).cast<RecordData>();
String day(DateTime value) => value.toIso8601String().substring(0, 10);
String niceDate(String value) => value.split('-').reversed.join('/');
String today() => day(DateTime.now());
String uid() => DateTime.now().microsecondsSinceEpoch.toRadixString(36);
int scale(String currency) => currency == 'VND' ? 1 : 100;
String money(int minor, String currency) => NumberFormat.currency(
  locale: 'vi_VN',
  symbol: {'VND': '₫', 'USD': 'US\$', 'EUR': '€', 'THB': '฿'}[currency],
  decimalDigits: scale(currency) == 1 ? 0 : 2,
).format(minor / scale(currency));
RecordData clone(RecordData value) =>
    jsonDecode(jsonEncode(value)) as RecordData;
RecordData newGroup(String name, String currency) => {
  'id': uid(),
  'name': name,
  'type': 'Chưa phân loại',
  'currency': currency,
  'members': [
    {'name': 'An', 'active': true},
  ],
  'archived': false,
  'locked': false,
  'invite': true,
  'events': [],
  'tasks': [],
  'tx': [],
  'wallet': [],
};

class LoomStore extends ChangeNotifier {
  LoomStore(this.data, this.preferences);
  RecordData data;
  final SharedPreferences preferences;
  static const key = 'loommate.local.v1';
  static Future<LoomStore> load() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getString(key);
    if (stored != null) {
      return LoomStore(jsonDecode(stored) as RecordData, prefs);
    }
    final data =
        jsonDecode(await rootBundle.loadString('assets/demo/groups.json'))
            as RecordData;
    final anchor = DateTime.parse('2026-12-01');
    for (final group in rows(data, 'groups')) {
      for (final tx in rows(group, 'tx')) {
        tx['date'] = today();
      }
      for (final item in [...rows(group, 'events'), ...rows(group, 'tasks')]) {
        final offset = DateTime.parse(item['date']).difference(anchor).inDays;
        item['date'] = day(DateTime.now().add(Duration(days: offset)));
      }
    }
    return LoomStore(data, prefs);
  }

  bool _writing = false;
  Future<void> change(void Function(RecordData data) edit) async {
    if (_writing) {
      throw const FormatException('Đang lưu thay đổi. Vui lòng thử lại.');
    }
    _writing = true;
    try {
      final next = clone(data);
      edit(next);
      if (!await preferences.setString(key, jsonEncode(next))) {
        throw const FormatException(
          'Không thể lưu trên thiết bị. Hãy thử lại.',
        );
      }
      data = next;
      notifyListeners();
    } finally {
      _writing = false;
    }
  }
}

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

bool occurs(RecordData event, DateTime date) {
  final current = DateTime.utc(date.year, date.month, date.day);
  final origin = DateTime.parse('${event['date']}T00:00:00Z');
  final days = current.difference(origin).inDays;
  if (days <= 0) return days == 0;
  return switch (event['repeat']) {
    'Hằng ngày' => true,
    'Hằng tuần' => days % 7 == 0,
    'Hằng tháng' => date.day == DateTime.parse(event['date']).day,
    _ => false,
  };
}
