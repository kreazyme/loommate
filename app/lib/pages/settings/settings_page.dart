import 'package:example_template/common/screen.dart';
import 'settings_provider.dart';

class SettingsPage extends ScreenPage {
  const SettingsPage({
    super.key,
    required super.dataProvider,
    required super.route,
  });
  @override
  State<ScreenPage> createState() => _SettingsState();
}

class _SettingsState extends ScreenState {
  @override
  Widget buildPage() {
    final p = settingsProfile(db);
    return layout('Cài đặt', [
      tile(p['name'], p['email'], Icons.person_outline, () => open('/profile')),
      section('Tài khoản'),
      tile(
        'Tùy chọn thông báo',
        'Lịch, công nợ và việc được giao',
        Icons.notifications_active_outlined,
        () => open('/prefs'),
      ),
      tile(
        'Điều khoản & quyền riêng tư',
        'Quy định và dữ liệu nhóm',
        Icons.privacy_tip_outlined,
        () => open('/policy'),
      ),
      tile('Đăng xuất', 'Kết thúc phiên trên thiết bị', Icons.logout, () async {
        if (await confirm(
              'Đăng xuất?',
              'Dữ liệu nhóm sẽ được giữ lại trên thiết bị.',
              'Đăng xuất',
            ) &&
            mounted) {
          save((d) => d['signed'] = false, go: '/login');
        }
      }),
    ], navigation: true);
  }
}
