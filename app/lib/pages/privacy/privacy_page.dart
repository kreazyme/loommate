import 'package:example_template/common/screen.dart';
import 'privacy_provider.dart';

class PrivacyPage extends ScreenPage {
  const PrivacyPage({
    super.key,
    required super.dataProvider,
    required super.route,
  });
  @override
  State<ScreenPage> createState() => _PrivacyState();
}

class _PrivacyState extends ScreenState {
  @override
  Widget buildPage() {
    return layout(privacyTitle, [
      section('Dữ liệu nhóm'),
      empty(
        'Chi phí, lịch, checklist và nội dung trong ví dùng chung cho các thành viên của nhóm.',
      ),
      section('Thông tin cá nhân'),
      empty(
        'Bản dùng thử lưu dữ liệu trên thiết bị này. Mật khẩu nhập thử không được lưu.',
      ),
    ]);
  }
}
