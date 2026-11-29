import 'package:example_template/common/screen.dart';
import 'password_reset_provider.dart';

class PasswordResetPage extends ScreenPage {
  const PasswordResetPage({
    super.key,
    required super.dataProvider,
    required super.route,
  });
  @override
  State<ScreenPage> createState() => _PasswordResetState();
}

class _PasswordResetState extends ScreenState {
  @override
  Widget buildPage() {
    return layout('Quên mật khẩu', [
      field('email', 'Email', email: true),
      btn('Yêu cầu đặt lại', () {
        if (formKey.currentState?.validate() == true) {
          open(resetConfirmationPath(str('email')));
        }
      }),
      const Text(
        'Dùng thông tin mẫu để trải nghiệm trên thiết bị này.',
        style: TextStyle(color: muted, fontSize: 12),
      ),
    ]);
  }
}
