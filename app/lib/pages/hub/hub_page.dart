import 'package:example_template/common/screen.dart';
import 'package:example_template/data/agenda.dart';
import 'package:example_template/common/widgets/event_tile.dart';
import 'hub_provider.dart';

class HubPage extends ScreenPage {
  const HubPage({super.key, required super.dataProvider, required super.route});
  @override
  State<ScreenPage> createState() => _HubState();
}

class _HubState extends ScreenState {
  @override
  Widget buildPage() {
    final upcoming = agenda([group], DateTime.now(), 30).take(2);
    final tasks = pendingPersonalTasks(group, memberName);
    return layout(group['name'], [
      card(
        Row(
          children: [
            const Icon(Icons.people_outline, color: purple),
            const SizedBox(width: 8),
            Expanded(
              child: Text('${active.length} thành viên   ·   $currency'),
            ),
          ],
        ),
      ),
      if (!editable)
        empty(
          group['archived'] == true
              ? 'Nhóm đã lưu trữ · Chỉ xem'
              : 'Nhóm đã khóa · Chỉ xem',
        ),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final entry in modules.entries)
            LayoutBuilder(
              builder: (c, constraints) => SizedBox(
                width: (constraints.maxWidth - 8) / 2,
                child: Material(
                  color: glass,
                  borderRadius: BorderRadius.circular(12),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => open(path(entry.key)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(entry.value.$2, color: purple),
                          const SizedBox(height: 18),
                          Text(
                            entry.value.$1,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      section('Lịch sắp tới'),
      for (final o in upcoming) eventTile(group, o.e, o.date),
      if (upcoming.isEmpty) empty('Chưa có hoạt động trong khoảng này.'),
      section('Việc của bạn'),
      for (final t in tasks)
        tile(
          t['name'],
          niceDate(t['date']),
          Icons.checklist,
          () => open(path('task', t['id'])),
        ),
      if (tasks.isEmpty) empty('Bạn đã hoàn tất các việc được giao.'),
    ], caption: group['type']);
  }

  static const modules = {
    'finance': ('Chia tiền', Icons.account_balance_wallet_outlined),
    'schedule': ('Lịch nhóm', Icons.calendar_month_outlined),
    'tasks': ('Checklist', Icons.checklist_rounded),
    'wallet': ('Ví nhóm', Icons.confirmation_number_outlined),
    'members': ('Thành viên', Icons.people_outline),
    'manage': ('Quản lý nhóm', Icons.tune),
  };
}
