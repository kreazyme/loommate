import 'package:example_template/common/screen.dart';
import 'package:example_template/data/agenda.dart';
import 'package:example_template/pages/schedule/widgets/stop_map.dart';
import 'package:example_template/common/widgets/event_tile.dart';
import 'schedule_provider.dart';

class SchedulePage extends ScreenPage {
  const SchedulePage({
    super.key,
    required super.dataProvider,
    required super.route,
  });
  @override
  State<ScreenPage> createState() => _ScheduleState();
}

class _ScheduleState extends ScreenState {
  @override
  Widget buildPage() {
    final events = scheduledEvents(group);
    final date = DateTime.parse(
      val('selected', events.firstOrNull?['date'] ?? today()),
    );
    const modes = ['Danh sách', 'Bản đồ', 'Tháng', 'Tuần', 'Ngày'];
    final mode = val('mode', modes.first);
    final stops = events.where((e) => e['place']?.isNotEmpty == true).toList();
    final start = mode == 'Tháng'
        ? DateTime(date.year, date.month)
        : mode == 'Tuần'
        ? DateTime(date.year, date.month, date.day - date.weekday + 1)
        : date;
    final days = mode == 'Tháng'
        ? DateTime(date.year, date.month + 1, 0).day
        : mode == 'Tuần'
        ? 7
        : 1;
    void move(int dir) => select(
      'selected',
      day(
        mode == 'Tháng'
            ? DateTime(date.year, date.month + dir)
            : DateTime(date.year, date.month, date.day + dir * days),
      ),
    );
    final occurrences = mode == modes.first || mode == modes[1]
        ? <Occurrence>[]
        : agenda([group], start, days);
    return layout('Lịch nhóm', [
      if (editable)
        btn(
          'Thêm lịch',
          () => open('${path('eventForm')}?date=${day(date)}'),
          icon: Icons.add,
        ),
      Wrap(
        spacing: 6,
        children: [
          for (final m in modes)
            ChoiceChip(
              label: Text(m),
              selected: mode == m,
              onSelected: (_) => select('mode', m),
            ),
        ],
      ),
      if (mode == modes.first) ...[
        for (final e in events) eventTile(group, e, e['date']),
        if (events.isEmpty) empty('Chưa có lịch. Thêm hoạt động đầu tiên.'),
      ] else if (mode == modes[1]) ...[
        section('Điểm hẹn'),
        if (stops.isNotEmpty)
          card(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Sơ đồ theo thứ tự trong lịch',
                  style: TextStyle(color: muted),
                ),
                const SizedBox(height: 12),
                StopMap(
                  stops: stops,
                  onTap: (i) => open(path('event', stops[i]['id'])),
                ),
                for (var i = 0; i < stops.length; i++)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(radius: 18, child: Text('${i + 1}')),
                    title: Text(stops[i]['place']),
                    subtitle: Text('${stops[i]['time']} · ${stops[i]['name']}'),
                    onTap: () => open(path('event', stops[i]['id'])),
                  ),
              ],
            ),
          )
        else
          empty('Chưa có địa điểm.'),
      ] else ...[
        Row(
          children: [
            IconButton(
              tooltip: 'Trước',
              onPressed: () => move(-1),
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Text(
                mode == 'Tháng'
                    ? 'Tháng ${date.month}/${date.year}'
                    : niceDate(day(start)),
                textAlign: TextAlign.center,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            IconButton(
              tooltip: 'Sau',
              onPressed: () => move(1),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        if (days > 1) calendar(start, days, events, date),
        section('Hoạt động'),
        for (final o in occurrences) eventTile(group, o.e, o.date),
        if (occurrences.isEmpty) empty('Chưa có hoạt động trong khoảng này.'),
      ],
    ], caption: group['name']);
  }

  Widget calendar(
    DateTime start,
    int days,
    List<RecordData> events,
    DateTime selected,
  ) {
    final offset = start.weekday - 1;
    Widget cell(int i) {
      if (i < 0 || i >= days) return const SizedBox.shrink();
      final d = DateTime(start.year, start.month, start.day + i);
      final has = events.any((e) => occurs(e, d));
      return Semantics(
        label: '${niceDate(day(d))}${has ? ', có hoạt động' : ''}',
        button: true,
        child: InkWell(
          onTap: () => change(() {
            draft['selected'] = day(d);
            draft['mode'] = 'Ngày';
          }),
          child: Container(
            alignment: Alignment.center,
            constraints: const BoxConstraints(minHeight: 45),
            decoration: BoxDecoration(
              color: day(selected) == day(d) ? const Color(0xffe7dff6) : null,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Text('${d.day}'),
                Container(
                  width: 4,
                  height: 4,
                  decoration: BoxDecoration(
                    color: has ? purple : Colors.transparent,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return card(
      Table(
        children: [
          TableRow(
            children: [
              for (final s in ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'])
                Center(
                  child: Text(
                    s,
                    style: const TextStyle(color: muted, fontSize: 12),
                  ),
                ),
            ],
          ),
          for (var i = 0; i < days + offset; i += 7)
            TableRow(
              children: [for (int j = 0; j < 7; j++) cell(i + j - offset)],
            ),
        ],
      ),
    );
  }
}
