import 'package:example_template/common/screen.dart';
import 'login_provider.dart';

class LoginPage extends ScreenPage {
  const LoginPage({
    super.key,
    required super.dataProvider,
    required super.route,
  });
  @override
  State<ScreenPage> createState() => _LoginState();
}

class _LoginState extends ScreenState {
  @override
  Widget buildPage() {
    return layout('Đăng nhập', [
      field('email', 'Email', email: true),
      field('pw', 'Mật khẩu', password: true),
      btn(
        'Đăng nhập',
        () => save((db) => signIn(db, str('email')), go: '/groups'),
      ),
      Wrap(
        alignment: WrapAlignment.spaceBetween,
        children: [
          TextButton(
            onPressed: () => open('/reset'),
            child: const Text('Quên mật khẩu?'),
          ),
          TextButton(
            onPressed: () => open('/signup'),
            child: const Text('Tạo tài khoản'),
          ),
        ],
      ),
      btn(
        'Dùng tài khoản demo',
        () => save((d) => d['signed'] = true, go: '/groups', validate: false),
        primary: false,
      ),
      const Text(
        'Dùng thông tin mẫu để trải nghiệm trên thiết bị này.',
        style: TextStyle(color: muted, fontSize: 12),
      ),
    ]);
  }
}
