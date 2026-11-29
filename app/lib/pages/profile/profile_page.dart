import 'package:example_template/common/screen.dart';
import 'profile_provider.dart';

class ProfilePage extends ScreenPage {
  const ProfilePage({
    super.key,
    required super.dataProvider,
    required super.route,
  });
  @override
  State<ScreenPage> createState() => _ProfileState();
}

class _ProfileState extends ScreenState {
  @override
  Widget buildPage() {
    final p = currentProfile(db);
    return layout('Hồ sơ cá nhân', [
      field('name', 'Tên hiển thị', initial: p['name']),
      field('email', 'Email', initial: p['email'], email: true),
      empty(
        'Trong các nhóm mẫu, hồ sơ của bạn liên kết với thành viên $memberName.',
      ),
      btn(
        'Lưu hồ sơ',
        () => save(
          (d) => d['profile'] = {'name': str('name'), 'email': str('email')},
        ),
      ),
    ]);
  }
}
