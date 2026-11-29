import 'package:example_template/common/screen.dart';
import 'reset_sent_provider.dart';

class ResetSentPage extends ScreenPage {
  const ResetSentPage({
    super.key,
    required super.dataProvider,
    required super.route,
  });
  @override
  State<ScreenPage> createState() => _ResetSentState();
}

class _ResetSentState extends ScreenState {
  @override
  Widget buildPage() {
    return layout('Đã tạo yêu cầu đặt lại', [
      empty(
        'Đã ghi nhận yêu cầu cho ${resetEmail(query)}. Bản dùng thử không gửi email.',
      ),
      btn('Về đăng nhập', () => context.go('/login')),
    ]);
  }
}
