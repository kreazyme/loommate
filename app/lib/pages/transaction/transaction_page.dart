import 'package:example_template/common/screen.dart';
import 'package:example_template/data/ledger.dart';
import 'transaction_provider.dart';

class TransactionPage extends ScreenPage {
  const TransactionPage({
    super.key,
    required super.dataProvider,
    required super.route,
  });
  @override
  State<ScreenPage> createState() => _TransactionState();
}

class _TransactionState extends ScreenState {
  @override
  Widget buildPage() {
    if (!editable) return missing();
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
          () => saveRecord(
            'tx',
            'finance',
            'tx',
            () => buildTransaction(
              draft: draft,
              names: names,
              currency: currency,
              id: t?['id'] ?? uid(),
            ),
          ),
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
}
