part of 'application.dart';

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

extension _Finance on _ScreenState {
  Widget txRow(RecordData t) => tile(
    t['name'],
    '${types[t['type']]} · ${niceDate(t['date'])}',
    t['type'] == 'chi' ? Icons.north_east : Icons.south_west,
    () => open(path('tx', t['id'])),
    end: money(t['total'], currency),
    tone: t['type'] == 'thu' ? gain : purple,
  );
  Widget financeScreen() {
    final tx = rows(group, 'tx').reversed.toList()
      ..sort((a, b) => b['date'].compareTo(a['date']));
    if (page == 'transaction') return editable ? txForm() : missing();
    if (page == 'balance') {
      return layout(id, [
        for (final t in tx.where(
          (t) => t['paid'].containsKey(id) || t['shares'].containsKey(id),
        ))
          txRow(t),
        if (!tx.any(
          (t) => t['paid'].containsKey(id) || t['shares'].containsKey(id),
        ))
          empty('Chưa có giao dịch liên quan.'),
      ], caption: 'Công nợ');
    }
    if (page == 'tx') {
      final t = item('tx');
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
    const tabs = ['Giao dịch', 'Công nợ', 'Tổng quan'];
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

  Widget summary(String label, String value, String sub) => card(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: muted)),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w600,
            letterSpacing: -1,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
        Text(sub, style: const TextStyle(fontSize: 12, color: muted)),
      ],
    ),
    color: const Color(0xffe6def6),
  );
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
    final own = balances(group)['An'] ?? 0;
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
            _TotalCard(
              label: 'Tổng chi',
              amount: money(cost, currency),
              spending: true,
            ),
            _TotalCard(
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

  Widget txForm() {
    final t = id.isEmpty ? null : item('tx');
    if (id.isNotEmpty && t == null) return missing();
    final settling = query.containsKey('from');
    final type = val('type', types[t?['type'] ?? (settling ? 'tra' : 'chi')]);
    final transfer = type == types['tra'];
    final paid = t?['paid'] as RecordData? ?? {},
        shares = t?['shares'] as RecordData? ?? {};
    final names = {
      ...active,
      ...paid.keys,
      ...shares.keys,
      ...[query['from'], query['to']].nonNulls,
    }.toList();
    final split = val(
      'split',
      t?['split'] ?? (t == null ? splits.first : splits[2]),
    );
    final init = t?['total'] ?? int.tryParse(query['amount'] ?? '');
    return layout(
      t != null
          ? 'Sửa giao dịch'
          : settling
          ? 'Ghi nhận đã trả'
          : 'Ghi giao dịch',
      [
        if (settling)
          empty(
            'Chỉ ghi nhận sau khi ${query['from']} đã chuyển tiền cho ${query['to']}.',
          ),
        pick('type', 'Loại giao dịch', types.values.toList()),
        field(
          'name',
          'Nội dung',
          initial: t?['name'] ?? (settling ? 'Trả nợ nhóm' : ''),
        ),
        field(
          'amount',
          'Số tiền ($currency)',
          initial: init == null ? '' : major(init),
          number: true,
          check: (v) {
            try {
              parseAmount(v, currency);
              return null;
            } on FormatException catch (e) {
              return e.message;
            }
          },
        ),
        dateField('date', 'Ngày giao dịch', t?['date'] ?? today(), past: true),
        if (!transfer)
          pick(
            'category',
            'Danh mục',
            categories,
            initial: categories.contains(t?['category'])
                ? (t?['category'])
                : 'Khác',
          ),
        pick(
          'payer',
          transfer
              ? 'Người gửi'
              : type == types['thu']
              ? 'Người nhận tiền'
              : 'Người trả tiền',
          names,
          initial: query['from'] ?? paid.keys.firstOrNull ?? names.first,
        ),
        if (transfer)
          pick(
            'receiver',
            'Người nhận',
            names,
            initial: query['to'] ?? shares.keys.firstOrNull ?? names.last,
          )
        else ...[
          section(type == types['thu'] ? 'Người hưởng' : 'Người chịu phí'),
          pick('split', 'Cách chia', splits),
          if (split == splits.last)
            ...lineFields(t, names)
          else
            for (final n in names) ...[
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(n),
                value: val('use:$n', t == null || shares.containsKey(n)),
                onChanged: (v) => select('use:$n', v),
              ),
              if (draft['use:$n'] == true && split != splits.first)
                field(
                  '$split:$n',
                  split == splits[1] ? 'Tỷ trọng của $n' : 'Phần của $n',
                  initial: split == splits[1]
                      ? '${t?['weights']?[n] ?? 1}'
                      : major(shares[n] ?? 0),
                  number: true,
                ),
            ],
        ],
        btn(
          settling ? 'Xác nhận đã trả' : 'Lưu giao dịch',
          () => saveRecord('tx', 'finance', 'tx', () => buildTx(names, t)),
        ),
      ],
      caption: group['name'],
    );
  }

  String major(int minor) =>
      scale(currency) == 1 ? '$minor' : (minor / 100).toStringAsFixed(2);
  List<Widget> lineFields(RecordData? t, List<String> names) {
    final old = (t?['lines'] as List?) ?? [];
    final keys =
        val('lineKeys', [
              for (var i = 0; i < (old.isEmpty ? 1 : old.length); i++) '$i',
            ])
            as List;
    return [
      for (final k in keys) ...[
        section('Món ${keys.indexOf(k) + 1}'),
        field(
          'lineName$k',
          'Tên món',
          initial:
              old.elementAtOrNull(int.tryParse(k) ?? old.length)?['name'] ?? '',
        ),
        field(
          'lineAmount$k',
          'Giá món ($currency)',
          number: true,
          initial: old.elementAtOrNull(int.tryParse(k) ?? old.length) == null
              ? ''
              : major(old[int.parse(k)]['amount']),
        ),
        for (final n in names)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(n),
            value: val(
              'line$k:$n',
              old
                      .elementAtOrNull(
                        int.tryParse(k) ?? old.length,
                      )?['members']
                      .contains(n) ??
                  true,
            ),
            onChanged: (v) => select('line$k:$n', v),
          ),
        if (keys.length > 1)
          TextButton(
            onPressed: () => change(() => keys.remove(k)),
            child: const Text('Gỡ món'),
          ),
      ],
      btn('Thêm món', () => change(() => keys.add(uid())), primary: false),
    ];
  }

  RecordData buildTx(List<String> names, RecordData? t) {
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
        throw const FormatException(
          'Tổng các món phải bằng số tiền giao dịch.',
        );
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
      'id': t?['id'] ?? uid(),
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

  void saveRecord(
    String collection,
    String kind,
    String detail,
    RecordData Function() make,
  ) {
    String savedId = "";
    save(
      (d) {
        final g = groupIn(d);
        if (g == null || g['locked'] == true || g['archived'] == true) {
          throw const FormatException('Nhóm đang ở chế độ chỉ xem.');
        }
        final record = make(), items = rows(g, collection);
        savedId = record['id'];
        final i = items.indexWhere((e) => e['id'] == record['id']);
        if (i < 0) {
          items.add(record);
        } else {
          items[i] = record;
        }
        if (d['prefs'][kind] == true) {
          rows(d, 'notes').insert(0, {
            'id': uid(),
            'group': gid,
            'title': record['name'],
            'path': '$gid/$detail/${record['id']}',
            'read': false,
          });
        }
      },
      onSaved: () {
        if (id.isEmpty) {
          context.pushReplacement(path(detail, savedId));
        } else {
          back();
        }
      },
    );
  }

  Future<void> removeItem(
    String collection,
    String label,
    String explanation,
  ) async {
    if (await confirm('$label?', explanation, label) && mounted) {
      editGroup((g) => rows(g, collection).removeWhere((e) => e['id'] == id));
    }
  }
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({
    required this.label,
    required this.amount,
    required this.spending,
  });
  final String label, amount;
  final bool spending;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(12),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: spending
            ? const [Color(0xff60b9fc), Color(0xff437bd7)]
            : const [Color(0xffa47af8), Color(0xff8258df)],
      ),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(spending ? Icons.north_east : Icons.south_west, size: 16),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            amount,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ],
    ),
  );
}
