import 'package:example_template/common/screen.dart';
import 'package:example_template/data/agenda.dart';
import 'package:example_template/common/widgets/event_tile.dart';
import 'personal_provider.dart';

class PersonalPage extends ScreenPage {
  const PersonalPage({
    super.key,
    required super.dataProvider,
    required super.route,
  });
  @override
  State<ScreenPage> createState() => _PersonalState();
}

class _PersonalState extends ScreenState {
  @override
  Widget buildPage() {
    final groups = personalGroups(db);
    final tasks = val('mode', 'Lịch chung') == 'Việc của tôi';
    final items = tasks
        ? [
            for (final g in groups)
              for (final t in rows(
                g,
                'tasks',
              ).where((t) => t['who'] == memberName))
                tile(
                  t['name'],
                  '${g['name']} · ${niceDate(t['date'])}',
                  Icons.checklist,
                  () => open('/g/${g['id']}/task/${t['id']}'),
                  end: t['done'] == true ? 'Đã xong' : 'Cần làm',
                ),
          ]
        : [
            for (final o in agenda(groups, DateTime.now(), 30))
              eventTile(o.g, o.e, o.date, personal: true),
          ];
    return layout('Lịch & việc của tôi', [
      segments(
        ['Lịch chung', 'Việc của tôi'],
        draft['mode'],
        (s) => select('mode', s),
      ),
      if (!tasks) section('30 ngày tới'),
      ...items,
      if (items.isEmpty)
        empty(
          tasks
              ? 'Bạn chưa có việc được giao.'
              : 'Chưa có lịch trong khoảng này.',
        ),
    ], navigation: true);
  }
}
