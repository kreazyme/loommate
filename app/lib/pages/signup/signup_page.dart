import 'package:example_template/common/screen.dart';
import 'signup_provider.dart';

class SignupPage extends ScreenPage {
  const SignupPage({
    super.key,
    required super.dataProvider,
    required super.route,
  });
  @override
  State<ScreenPage> createState() => _SignupState();
}

class _SignupState extends ScreenState {
  @override
  Widget buildPage() {
    return layout('Tạo tài khoản', [
      field('name', 'Tên hiển thị'),
      field('email', 'Email', email: true),
      field(
        'pw',
        'Mật khẩu',
        password: true,
        check: (s) => s.length < 6 ? 'Nhập ít nhất 6 ký tự.' : null,
      ),
      CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Đồng ý với điều khoản và chính sách'),
        value: draft['agree'] == true,
        onChanged: (v) => select('agree', v),
      ),
      TextButton(
        onPressed: () => open('/policy'),
        child: const Text('Xem điều khoản và quyền riêng tư'),
      ),
      btn(
        'Tạo tài khoản',
        () => save(
          (db) => registerProfile(
            db,
            name: str('name'),
            email: str('email'),
            agreed: draft['agree'] == true,
          ),
          go: '/groups',
        ),
      ),
      const Text(
        'Dùng thông tin mẫu để trải nghiệm trên thiết bị này.',
        style: TextStyle(color: muted, fontSize: 12),
      ),
    ]);
  }
}
