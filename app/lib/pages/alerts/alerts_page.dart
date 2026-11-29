import 'package:example_template/common/screen.dart';
import 'alerts_provider.dart';

class AlertsPage extends ScreenPage {
  const AlertsPage({
    super.key,
    required super.dataProvider,
    required super.route,
  });
  @override
  State<ScreenPage> createState() => _AlertsState();
}

class _AlertsState extends ScreenState {
  @override
  Widget buildPage() {
    final notes = notifications(db);
    return layout('Thông báo', [
      if (notes.any((n) => n['read'] != true))
        btn(
          'Đánh dấu tất cả đã đọc',
          () => save((d) {
            for (final n in rows(d, 'notes')) {
              n['read'] = true;
            }
          }, stay: true),
          primary: false,
        ),
      for (final n in notes)
        tile(
          n['title'],
          rows(
                db,
                'groups',
              ).where((g) => g['id'] == n['group']).firstOrNull?['name'] ??
              'Loommate',
          Icons.notifications_outlined,
          () async {
            await save(
              (d) => rows(
                d,
                'notes',
              ).firstWhere((x) => x['id'] == n['id'])['read'] = true,
              stay: true,
            );
            if (mounted) open('/note?id=${n['id']}');
          },
          end: n['read'] == true ? 'Đã đọc' : 'Mới',
        ),
      if (notes.isEmpty) empty('Bạn chưa có thông báo.'),
    ], navigation: true);
  }
}
