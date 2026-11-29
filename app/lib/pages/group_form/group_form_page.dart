import 'package:example_template/common/screen.dart';
import 'package:example_template/data/ledger.dart';
import 'group_form_provider.dart';

class GroupFormPage extends ScreenPage {
  const GroupFormPage({
    super.key,
    required super.dataProvider,
    required super.route,
  });
  @override
  State<ScreenPage> createState() => _GroupFormState();
}

class _GroupFormState extends ScreenState {
  @override
  Widget buildPage() {
    final editing = gid.isNotEmpty, g = group;
    if (editing && !editable) return missing();
    final converting =
        editing &&
        rows(g, 'tx').isNotEmpty &&
        val('currency', currency) != currency;
    return layout(editing ? 'Sửa nhóm' : 'Tạo nhóm', [
      field('name', 'Tên nhóm', initial: g['name'] ?? ''),
      if (editing)
        pick('type', 'Loại nhóm', [
          'Chưa phân loại',
          'Du lịch',
          'Ở chung',
        ], initial: g['type']),
      pick('currency', 'Tiền tệ của nhóm', currencies, initial: g['currency']),
      if (converting) field('rate', 'Tỷ giá cho 1 $currency', number: true),
      btn('Lưu nhóm', () {
        if (editing) {
          editGroup((g) {
            if (converting) convertLedger(g, str('currency'), str('rate'));
            g.addAll({
              'name': str('name'),
              'type': str('type'),
              'currency': str('currency'),
            });
          });
        } else {
          final g = newGroup(
            str('name'),
            str('currency'),
            memberName: memberName,
          );
          save((d) => rows(d, 'groups').add(g), go: '/g/${g['id']}/hub');
        }
      }),
    ]);
  }
}
