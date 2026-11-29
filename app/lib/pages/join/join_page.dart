import 'package:example_template/common/screen.dart';
import 'join_provider.dart';

class JoinPage extends ScreenPage {
  const JoinPage({
    super.key,
    required super.dataProvider,
    required super.route,
  });
  @override
  State<ScreenPage> createState() => _JoinState();
}

class _JoinState extends ScreenState {
  @override
  Widget buildPage() {
    final key = invitationId(query), g = widget.dataProvider.invitedGroup(key);
    if (g == null) return missing();
    final existing = rows(db, 'groups').any((g) => g['id'] == key);
    return layout(g['name'], [
      empty(g['type']),
      btn(
        existing ? 'Mở nhóm của bạn' : 'Xác nhận tham gia',
        () => save((d) {
          if (!existing) rows(d, 'groups').add(g);
        }, go: '/g/$key/hub'),
      ),
    ], caption: 'Lời mời tham gia');
  }
}
