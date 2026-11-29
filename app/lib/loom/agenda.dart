part of 'application.dart';

const repeats = ['Không lặp', 'Hằng ngày', 'Hằng tuần', 'Hằng tháng'];
const reminders = [
  'Không nhắc',
  'Trước 15 phút',
  'Trước 30 phút',
  'Trước 1 giờ',
  'Trước 1 ngày',
];
const passKinds = ['Mã đặt chỗ', 'Mã phòng', 'Mã QR', 'Khác'];
typedef Occurrence = ({RecordData g, RecordData e, String date});
List<Occurrence> agenda(Iterable<RecordData> groups, DateTime start, int days) {
  final items = <Occurrence>[];
  for (var i = 0; i < days; i++) {
    final date = DateTime(start.year, start.month, start.day + i);
    for (final g in groups) {
      for (final e in rows(g, 'events').where((e) => occurs(e, date))) {
        items.add((g: g, e: e, date: day(date)));
      }
    }
  }
  items.sort(
    (a, b) => ('${a.date}${a.e['time']}').compareTo('${b.date}${b.e['time']}'),
  );
  return items;
}

extension _AgendaScreens on _ScreenState {
  Widget agendaScreen() => switch (page) {
    'schedule' => schedule(),
    'personal' => personal(),
    'eventForm' || 'taskForm' || 'passForm' => itemForm(),
    'event' || 'task' || 'pass' => detail(),
    _ => collectionView(),
  };
  Widget eventTile(
    RecordData g,
    RecordData e,
    String date, {
    bool personal = false,
  }) => tile(
    e['name'],
    '${personal ? g['name'] : e['place']} · ${niceDate(date)}',
    Icons.event_outlined,
    () => open('/g/${g['id']}/event/${e['id']}?date=$date'),
    end: e['time'],
  );
  Widget personal() {
    final groups = rows(db, 'groups').where((g) => g['archived'] != true);
    final tasks = val('mode', 'Lịch chung') == 'Việc của tôi';
    final items = tasks
        ? [
            for (final g in groups)
              for (final t in rows(g, 'tasks').where((t) => t['who'] == 'An'))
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

  Widget schedule() {
    final events = rows(group, 'events').toList()
      ..sort(
        (a, b) =>
            ('${a['date']}${a['time']}').compareTo('${b['date']}${b['time']}'),
      );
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
                _StopMap(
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

  Widget collectionView() {
    final tasks = page == 'tasks';
    final items = rows(group, tasks ? 'tasks' : 'wallet');
    return layout(tasks ? 'Checklist' : 'Ví nhóm', [
      if (tasks)
        section(
          '${items.where((t) => t['done'] == true).length}/${items.length} việc đã xong',
        ),
      if (editable) ...[
        if (!tasks)
          btn('Quét QR', () => open(path('scan')), icon: Icons.qr_code_scanner),
        btn(
          tasks ? 'Thêm việc' : 'Lưu thủ công',
          () => open(path(tasks ? 'taskForm' : 'passForm')),
          icon: Icons.add,
          primary: tasks,
        ),
      ],
      for (final o in items)
        tile(
          o['name'],
          tasks ? '${o['who']} · ${niceDate(o['date'])}' : o['kind'],
          tasks ? Icons.checklist : Icons.confirmation_number_outlined,
          () => open(path(tasks ? 'task' : 'pass', o['id'])),
          end: tasks ? (o['done'] == true ? 'Đã xong' : 'Cần làm') : '',
        ),
      if (items.isEmpty)
        empty(
          tasks ? 'Nhóm chưa có việc nào.' : 'Chưa có vé hoặc mã dùng chung.',
        ),
    ], caption: group['name']);
  }

  String get collection => page.startsWith('event')
      ? 'events'
      : page.startsWith('task')
      ? 'tasks'
      : 'wallet';
  Widget detail() {
    final o = item(collection);
    if (o == null) return missing();
    final event = page == 'event', task = page == 'task';
    final label = event
        ? 'Xóa lịch'
        : task
        ? 'Xóa việc'
        : 'Xóa khỏi ví';
    return layout(
      o['name'],
      [
        if (event) ...[
          tile(
            niceDate(
              query['date'] != null &&
                      occurs(
                        o,
                        DateTime.tryParse(query['date'] ?? '') ??
                            DateTime(1900),
                      )
                  ? query['date']!
                  : o['date'],
            ),
            o['time'],
            Icons.schedule,
            null,
          ),
          tile(
            o['place'] == '' ? 'Chưa chọn địa điểm' : o['place'],
            o['repeat'],
            Icons.place_outlined,
            null,
          ),
          tile(o['remind'], 'Nhắc lịch', Icons.notifications_none, null),
        ] else if (task) ...[
          tile(o['who'], 'Người phụ trách', Icons.person_outline, null),
          tile(niceDate(o['date']), 'Hạn hoàn thành', Icons.event, null),
          empty(o['done'] == true ? 'Đã xong' : 'Cần làm'),
        ] else ...[
          card(
            SelectableText(
              o['value'],
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
            ),
          ),
          if (o['image'] != null)
            Image.memory(
              base64Decode(o['image']),
              semanticLabel: 'Ảnh vé hoặc mã đã lưu',
            ),
          if (o['kind'] == 'Mã QR' && o['value'].toString().length < 1200)
            qrImage(o['value']),
        ],
        if ((o['note'] ?? '') != '') empty(o['note']),
        if (editable) ...[
          if (task)
            btn(
              o['done'] == true ? 'Mở lại việc' : 'Đánh dấu đã xong',
              () => editGroup(
                (g) =>
                    rows(g, 'tasks').firstWhere((t) => t['id'] == id)['done'] =
                        o['done'] != true,
                stay: true,
              ),
            ),
          btn(
            event
                ? 'Sửa lịch'
                : task
                ? 'Sửa việc'
                : 'Sửa',
            () => open(path('${page}Form', id)),
            primary: false,
          ),
          TextButton(
            onPressed: () => removeItem(
              collection,
              label,
              event ? 'Hoạt động và tất cả các lần lặp sẽ được gỡ.' : o['name'],
            ),
            child: Text(label, style: const TextStyle(color: loss)),
          ),
        ],
      ],
      caption: event
          ? 'Lịch nhóm'
          : task
          ? 'Checklist'
          : o['kind'],
    );
  }

  Widget itemForm() {
    if (!editable) return missing();
    final o = id.isEmpty ? null : item(collection);
    if (id.isNotEmpty && o == null) return missing();
    final event = collection == 'events', task = collection == 'tasks';
    final title = event
        ? (o == null ? 'Thêm lịch' : 'Sửa hoạt động')
        : task
        ? (o == null ? 'Thêm việc' : 'Sửa việc')
        : (o == null ? 'Lưu mã hoặc vé' : 'Chỉnh sửa');
    final names = {
      ...active,
      if (o?['who'] != null) o?['who'] as String,
    }.toList();
    return layout(title, [
      field('name', event ? 'Tên hoạt động' : 'Tên', initial: o?['name'] ?? ''),
      if (event || task) ...[
        if (task) pick('who', 'Giao cho', names, initial: o?['who']),
        dateField(
          'date',
          event ? 'Ngày' : 'Hạn hoàn thành',
          o?['date'] ?? query['date'] ?? today(),
        ),
        if (event) ...[
          tile(
            'Giờ',
            val('time', o?['time'] ?? '09:00'),
            Icons.schedule,
            () async {
              final parts = str('time').split(':');
              final t = await showTimePicker(
                context: context,
                initialTime: TimeOfDay(
                  hour: int.parse(parts[0]),
                  minute: int.parse(parts[1]),
                ),
              );
              if (t != null && mounted) {
                select(
                  'time',
                  '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}',
                );
              }
            },
          ),
          field(
            'place',
            'Địa điểm',
            required: false,
            initial: o?['place'] ?? '',
          ),
          pick('repeat', 'Lặp lại', repeats, initial: o?['repeat']),
          pick(
            'remind',
            'Nhắc lịch',
            reminders,
            initial: o?['remind'] ?? reminders[2],
          ),
        ],
      ] else ...[
        pick(
          'kind',
          'Loại',
          passKinds,
          initial:
              o?['kind'] ??
              (query.containsKey('value') ? 'Mã QR' : passKinds.first),
        ),
        field(
          'value',
          'Mã hoặc nội dung',
          required: false,
          initial: o?['value'] ?? query['value'] ?? '',
        ),
        if (val('image', o?['image']) != null)
          Image.memory(base64Decode(draft['image']), height: 140),
        btn(
          'Chọn ảnh vé hoặc mã',
          attachPhoto,
          primary: false,
          icon: Icons.photo_outlined,
        ),
      ],
      if (!task)
        field(
          'note',
          'Ghi chú',
          lines: 3,
          required: false,
          initial: o?['note'] ?? '',
        ),
      btn(
        event
            ? 'Lưu lịch'
            : task
            ? 'Lưu việc'
            : 'Lưu vào ví',
        () => saveRecord(
          collection,
          event
              ? 'schedule'
              : task
              ? 'task'
              : 'wallet',
          event
              ? 'event'
              : task
              ? 'task'
              : 'pass',
          () {
            if (!event &&
                !task &&
                str('value').isEmpty &&
                draft['image'] == null) {
              throw const FormatException('Nhập mã hoặc chọn ảnh vé.');
            }
            return {
              'id': o?['id'] ?? uid(),
              'name': str('name'),
              if (event || task) 'date': str('date'),
              if (event) ...{
                for (final k in ['time', 'place', 'repeat', 'remind'])
                  k: str(k),
              },
              if (task) ...{'who': str('who'), 'done': o?['done'] ?? false},
              if (!event && !task) ...{
                'kind': str('kind'),
                'value': str('value'),
                'image': draft['image'],
              },
              if (!task) 'note': str('note'),
            };
          },
        ),
      ),
    ], caption: group['name']);
  }

  Future<void> attachPhoto() async {
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1400,
        maxHeight: 1400,
        imageQuality: 80,
      );
      if (file == null) return;
      if (await file.length() > 500000) {
        throw const FormatException('Chọn ảnh nhỏ hơn 500 KB.');
      }
      final bytes = await file.readAsBytes();
      if (mounted) select('image', base64Encode(bytes));
    } catch (e) {
      if (mounted) {
        message(
          e is FormatException
              ? e.message
              : 'Không thể mở ảnh. Vui lòng chọn lại.',
        );
      }
    }
  }
}

class _StopMap extends StatelessWidget {
  const _StopMap({required this.stops, required this.onTap});
  final List<RecordData> stops;
  final ValueChanged<int> onTap;
  @override
  Widget build(BuildContext context) {
    final count = stops.length;
    return SizedBox(
      height: 156,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Container(
          width: (count * 76.0 + 36).clamp(280, double.infinity),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: const Color(0xffe6eee8),
            borderRadius: BorderRadius.circular(10),
          ),
          child: LayoutBuilder(
            builder: (c, box) {
              final points = [
                for (var i = 0; i < count; i++)
                  Offset((i + .5) * box.maxWidth / count, i.isEven ? 92 : 56),
              ];
              return Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(painter: _RouteDrawing(points)),
                  ),
                  for (var i = 0; i < count; i++)
                    Positioned(
                      left: points[i].dx - 22,
                      top: points[i].dy - 22,
                      width: 44,
                      height: 44,
                      child: Tooltip(
                        message: stops[i]['name'],
                        child: IconButton.filled(
                          onPressed: () => onTap(i),
                          icon: Text(
                            '${i + 1}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _RouteDrawing extends CustomPainter {
  const _RouteDrawing(this.points);
  final List<Offset> points;
  @override
  void paint(Canvas canvas, Size size) {
    final road = Paint()
      ..color = Colors.white
      ..strokeWidth = 7;
    for (double x = -80; x < size.width + 80; x += 64) {
      canvas.drawLine(Offset(x, 0), Offset(x + 72, size.height), road);
    }
    for (double y = 16; y < size.height; y += 52) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y - 32), road);
    }
    final route = Paint()
      ..color = purple.withValues(alpha: .6)
      ..strokeWidth = 2;
    for (var i = 1; i < points.length; i++) {
      canvas.drawLine(points[i - 1], points[i], route);
    }
  }

  @override
  bool shouldRepaint(_RouteDrawing old) =>
      old.points.length != points.length ||
      old.points.firstOrNull != points.firstOrNull;
}
