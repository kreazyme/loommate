import 'package:example_template/common/screen.dart';
import 'member_provider.dart';

class MemberPage extends ScreenPage {
  const MemberPage({
    super.key,
    required super.dataProvider,
    required super.route,
  });
  @override
  State<ScreenPage> createState() => _MemberState();
}

class _MemberState extends ScreenState {
  @override
  Widget buildPage() {
    final m = memberByName(group, id);
    if (m == null) return missing();
    final label = m['active'] == true ? 'Cho rời nhóm' : 'Thêm lại vào nhóm';
    return layout(id, [
      empty(
        id == memberName
            ? 'Chủ nhóm'
            : m['active'] == true
            ? 'Thành viên đang hoạt động'
            : 'Đã rời nhóm',
      ),
      btn('Xem công nợ', () => open(path('balance', id)), primary: false),
      if (editable && id != memberName)
        btn(label, () async {
          if (await confirm(
                '$label?',
                'Lịch sử và số dư của $id được giữ lại.',
                'Xác nhận',
              ) &&
              mounted) {
            editGroup(
              (g) => rows(g, 'members').firstWhere(
                (p) => p['name'] == id,
              )['active'] = m['active'] != true,
              stay: true,
            );
          }
        }),
    ], caption: group['name']);
  }
}
