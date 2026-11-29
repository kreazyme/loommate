import 'package:example_template/common/screen.dart';
import 'package:example_template/pages/members/members_page.dart';
import 'member_form_provider.dart';

class MemberFormPage extends ScreenPage {
  const MemberFormPage({
    super.key,
    required super.dataProvider,
    required super.route,
  });
  @override
  State<ScreenPage> createState() => _MemberFormState();
}

class _MemberFormState extends ScreenState {
  @override
  Widget buildPage() {
    if (!editable) {
      return MembersPage(
        dataProvider: widget.dataProvider,
        route: widget.route,
      );
    }
    return layout('Thêm thành viên', [
      field('name', 'Tên trong nhóm'),
      btn('Thêm vào nhóm', () => editGroup((g) => addMember(g, str('name')))),
    ]);
  }
}
