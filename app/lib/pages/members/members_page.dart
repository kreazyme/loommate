import 'package:example_template/common/screen.dart';
import 'members_provider.dart';

class MembersPage extends ScreenPage {
  const MembersPage({
    super.key,
    required super.dataProvider,
    required super.route,
  });
  @override
  State<ScreenPage> createState() => _MembersState();
}

class _MembersState extends ScreenState {
  @override
  Widget buildPage() {
    final people = groupMembers(group);
    return layout('Thành viên', [
      for (final m in people)
        tile(
          m['name'],
          m['name'] == memberName
              ? 'Chủ nhóm'
              : m['active'] == true
              ? 'Thành viên'
              : 'Đã rời nhóm',
          Icons.person_outline,
          () => open(path('member', m['name'])),
        ),
      if (editable)
        btn(
          'Thêm thành viên',
          () => open(path('memberForm')),
          icon: Icons.person_add_alt,
        ),
      btn('Chia sẻ nhóm', () => open(path('share')), primary: false),
    ], caption: group['name']);
  }
}
