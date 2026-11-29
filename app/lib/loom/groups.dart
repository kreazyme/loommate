part of 'application.dart';

const currencies = ['VND', 'USD', 'EUR', 'THB'];
const modules = {
  'finance': ('Chia tiền', Icons.account_balance_wallet_outlined),
  'schedule': ('Lịch nhóm', Icons.calendar_month_outlined),
  'tasks': ('Checklist', Icons.checklist_rounded),
  'wallet': ('Ví nhóm', Icons.confirmation_number_outlined),
  'members': ('Thành viên', Icons.people_outline),
  'manage': ('Quản lý nhóm', Icons.tune),
};

extension _Groups on _ScreenState {
  Widget groupScreen() => switch (page) {
    'welcome' || 'login' || 'signup' || 'reset' || 'sent' => auth(),
    'groups' => groupsHome(),
    'hub' => hub(),
    'groupForm' => groupForm(),
    'members' || 'member' || 'memberForm' => members(),
    'manage' => manage(),
    'settings' ||
    'profile' ||
    'prefs' ||
    'policy' ||
    'alerts' ||
    'note' => account(),
    _ => missing(),
  };
  Widget auth() {
    void sign(bool profile) => save((d) {
      if (page == 'signup' && draft['agree'] != true) {
        throw const FormatException(
          'Vui lòng đồng ý với điều khoản và chính sách.',
        );
      }
      d['signed'] = true;
      d['profile']['email'] = str('email');
      if (profile) d['profile'] = {'name': str('name'), 'email': str('email')};
    }, go: '/groups');
    if (page == 'welcome') {
      return _Welcome(onStart: () => open('/login'));
    }
    if (page == 'sent') {
      return layout('Đã tạo yêu cầu đặt lại', [
        empty(
          'Đã ghi nhận yêu cầu cho ${query['email'] ?? ''}. Bản dùng thử không gửi email.',
        ),
        btn('Về đăng nhập', () => context.go('/login')),
      ]);
    }
    final signup = page == 'signup', reset = page == 'reset';
    return layout(
      signup
          ? 'Tạo tài khoản'
          : reset
          ? 'Quên mật khẩu'
          : 'Đăng nhập',
      [
        if (signup) field('name', 'Tên hiển thị'),
        field('email', 'Email', email: true),
        if (!reset)
          field(
            'pw',
            'Mật khẩu',
            password: true,
            check: (s) =>
                signup && s.length < 6 ? 'Nhập ít nhất 6 ký tự.' : null,
          ),
        if (signup) ...[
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
        ],
        btn(
          signup
              ? 'Tạo tài khoản'
              : reset
              ? 'Yêu cầu đặt lại'
              : 'Đăng nhập',
          () {
            if (reset) {
              if (formKey.currentState?.validate() == true) {
                open('/sent?email=${Uri.encodeQueryComponent(str('email'))}');
              }
            } else {
              sign(signup);
            }
          },
        ),
        if (!signup && !reset) ...[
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
            () =>
                save((d) => d['signed'] = true, go: '/groups', validate: false),
            primary: false,
          ),
        ],
        const Text(
          'Dùng thông tin mẫu để trải nghiệm trên thiết bị này.',
          style: TextStyle(color: muted, fontSize: 12),
        ),
      ],
    );
  }

  Widget groupsHome() {
    final archived = val('archived', query['archived'] == 'true') == true;
    final groups = rows(
      db,
      'groups',
    ).where((g) => (g['archived'] == true) == archived).toList();
    return layout(
      'Nhóm của bạn',
      [
        segments(
          ['Đang hoạt động', 'Đã lưu trữ'],
          archived ? 'Đã lưu trữ' : 'Đang hoạt động',
          (s) => select('archived', s == 'Đã lưu trữ'),
        ),
        for (final g in groups)
          _GroupCard(group: g, onTap: () => open('/g/${g['id']}/hub')),
        if (groups.isEmpty)
          empty(
            archived ? 'Chưa có nhóm lưu trữ.' : 'Chưa có nhóm đang hoạt động.',
          ),
        if (!archived) ...[
          btn('Tạo nhóm', () => open('/groupForm'), icon: Icons.add),
          btn(
            'Quét QR tham gia',
            () => open('/scan'),
            primary: false,
            icon: Icons.qr_code_scanner,
          ),
        ],
      ],
      caption: db['profile']['name'],
      navigation: true,
    );
  }

  Widget hub() {
    final upcoming = agenda([group], DateTime.now(), 30).take(2);
    final tasks = rows(
      group,
      'tasks',
    ).where((t) => t['who'] == 'An' && t['done'] != true);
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

  Widget groupForm() {
    final editing = gid.isNotEmpty, g = group;
    if (editing && !editable) return missing();
    final converting =
        editing &&
        rows(g, 'tx').isNotEmpty &&
        val('currency', currency) != currency;
    return layout(editing ? 'Sửa nhóm' : 'Tạo nhóm', [
      field('name', 'Tên nhóm', initial: g['name'] ?? ''),
      if (editing)
        pick('type', 'Loại nhóm', [
          'Chưa phân loại',
          'Du lịch',
          'Ở chung',
        ], initial: g['type']),
      pick('currency', 'Tiền tệ của nhóm', currencies, initial: g['currency']),
      if (converting) field('rate', 'Tỷ giá cho 1 $currency', number: true),
      btn('Lưu nhóm', () {
        if (editing) {
          editGroup((g) {
            if (converting) convertLedger(g, str('currency'), str('rate'));
            g.addAll({
              'name': str('name'),
              'type': str('type'),
              'currency': str('currency'),
            });
          });
        } else {
          final g = newGroup(str('name'), str('currency'));
          save((d) => rows(d, 'groups').add(g), go: '/g/${g['id']}/hub');
        }
      }),
    ]);
  }

  Widget manage() {
    final archived = group['archived'] == true,
        locked = group['locked'] == true;
    Future<void> toggle(String key, String label, String explanation) async {
      if (await confirm('$label?', explanation, label) && mounted) {
        editGroup(
          (g) => g[key] = g[key] != true,
          management: true,
          stay: key == 'locked',
          go: key == 'archived'
              ? (archived ? path('hub') : '/groups?archived=true')
              : null,
        );
      }
    }

    return layout('Quản lý nhóm', [
      if (editable)
        tile(
          'Sửa thông tin nhóm',
          currency,
          Icons.edit_outlined,
          () => open(path('groupForm')),
        ),
      tile(
        'Thành viên',
        '${active.length} người đang tham gia',
        Icons.people_outline,
        () => open(path('members')),
      ),
      if (!archived) ...[
        tile(
          'Chia sẻ nhóm',
          group['invite'] == true ? 'Đang bật lời mời' : 'Lời mời đang tắt',
          Icons.qr_code,
          () => open(path('share')),
        ),
        tile(
          locked ? 'Mở khóa nhóm' : 'Khóa nhóm',
          locked ? 'Cho phép cập nhật trở lại' : 'Giữ lịch sử ở chế độ chỉ xem',
          Icons.lock_outline,
          () => toggle(
            'locked',
            locked ? 'Mở khóa nhóm' : 'Khóa nhóm',
            'Lịch sử, lịch và công nợ vẫn xem được.',
          ),
        ),
      ],
      tile(
        archived ? 'Khôi phục nhóm' : 'Lưu trữ nhóm',
        group['name'],
        Icons.inventory_2_outlined,
        () => toggle(
          'archived',
          archived ? 'Khôi phục nhóm' : 'Lưu trữ nhóm',
          archived
              ? 'Nhóm sẽ xuất hiện trong danh sách đang hoạt động.'
              : 'Bạn có thể khôi phục nhóm từ danh sách đã lưu trữ.',
        ),
      ),
    ], caption: group['name']);
  }

  Widget members() {
    final people = rows(group, 'members');
    if (page == 'memberForm' && editable) {
      return layout('Thêm thành viên', [
        field('name', 'Tên trong nhóm'),
        btn(
          'Thêm vào nhóm',
          () => editGroup((g) {
            if (rows(g, 'members').any(
              (m) =>
                  m['name'].toString().toLowerCase() ==
                  str('name').toLowerCase(),
            )) {
              throw const FormatException('Tên này đã có trong nhóm.');
            }
            rows(g, 'members').add({'name': str('name'), 'active': true});
          }),
        ),
      ]);
    }
    if (page == 'member') {
      final m = people.where((m) => m['name'] == id).firstOrNull;
      if (m == null) return missing();
      final label = m['active'] == true ? 'Cho rời nhóm' : 'Thêm lại vào nhóm';
      return layout(id, [
        empty(
          id == 'An'
              ? 'Chủ nhóm'
              : m['active'] == true
              ? 'Thành viên đang hoạt động'
              : 'Đã rời nhóm',
        ),
        btn('Xem công nợ', () => open(path('balance', id)), primary: false),
        if (editable && id != 'An')
          btn(label, () async {
            if (await confirm(
                  '$label?',
                  'Lịch sử và số dư của $id được giữ lại.',
                  'Xác nhận',
                ) &&
                mounted) {
              editGroup(
                (g) => rows(g, 'members').firstWhere(
                  (p) => p['name'] == id,
                )['active'] = m['active'] != true,
                stay: true,
              );
            }
          }),
      ], caption: group['name']);
    }
    return layout('Thành viên', [
      for (final m in people)
        tile(
          m['name'],
          m['name'] == 'An'
              ? 'Chủ nhóm'
              : m['active'] == true
              ? 'Thành viên'
              : 'Đã rời nhóm',
          Icons.person_outline,
          () => open(path('member', m['name'])),
        ),
      if (editable)
        btn(
          'Thêm thành viên',
          () => open(path('memberForm')),
          icon: Icons.person_add_alt,
        ),
      btn('Chia sẻ nhóm', () => open(path('share')), primary: false),
    ], caption: group['name']);
  }

  Widget account() {
    final p = db['profile'];
    if (page == 'policy') {
      return layout('Điều khoản & quyền riêng tư', [
        section('Dữ liệu nhóm'),
        empty(
          'Chi phí, lịch, checklist và nội dung trong ví dùng chung cho các thành viên của nhóm.',
        ),
        section('Thông tin cá nhân'),
        empty(
          'Bản dùng thử lưu dữ liệu trên thiết bị này. Mật khẩu nhập thử không được lưu.',
        ),
      ]);
    }
    if (page == 'profile') {
      return layout('Hồ sơ cá nhân', [
        field('name', 'Tên hiển thị', initial: p['name']),
        field('email', 'Email', initial: p['email'], email: true),
        empty('Trong các nhóm mẫu, hồ sơ của bạn liên kết với thành viên An.'),
        btn(
          'Lưu hồ sơ',
          () => save(
            (d) => d['profile'] = {'name': str('name'), 'email': str('email')},
          ),
        ),
      ]);
    }
    if (page == 'prefs') {
      const prefs = {
        'schedule': 'Lịch và nhắc hẹn',
        'finance': 'Thay đổi giao dịch',
        'task': 'Checklist và phân công',
      };
      return layout('Tùy chọn thông báo', [
        for (final e in prefs.entries)
          card(
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(e.value),
              value: val(e.key, db['prefs'][e.key]),
              onChanged: (v) => select(e.key, v),
            ),
          ),
        btn(
          'Lưu tùy chọn',
          () => save(
            (d) => d['prefs'] = {for (final k in prefs.keys) k: draft[k]},
          ),
        ),
      ]);
    }
    if (page == 'note') {
      final note = rows(
        db,
        'notes',
      ).where((n) => n['id'] == query['id']).firstOrNull;
      if (note == null) return missing();
      return layout(note['title'], [
        btn('Xem trong nhóm', () => open('/g/${note['path']}')),
      ], caption: 'Thông báo');
    }
    if (page == 'alerts') {
      final notes = rows(db, 'notes');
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
    return layout('Cài đặt', [
      tile(p['name'], p['email'], Icons.person_outline, () => open('/profile')),
      section('Tài khoản'),
      tile(
        'Tùy chọn thông báo',
        'Lịch, công nợ và việc được giao',
        Icons.notifications_active_outlined,
        () => open('/prefs'),
      ),
      tile(
        'Điều khoản & quyền riêng tư',
        'Quy định và dữ liệu nhóm',
        Icons.privacy_tip_outlined,
        () => open('/policy'),
      ),
      tile('Đăng xuất', 'Kết thúc phiên trên thiết bị', Icons.logout, () async {
        if (await confirm(
              'Đăng xuất?',
              'Dữ liệu nhóm sẽ được giữ lại trên thiết bị.',
              'Đăng xuất',
            ) &&
            mounted) {
          save((d) => d['signed'] = false, go: '/login');
        }
      }),
    ], navigation: true);
  }
}

class _Welcome extends StatelessWidget {
  const _Welcome({required this.onStart});
  final VoidCallback onStart;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xfff1e4e2), Color(0xfff3f8f7), Color(0xffc8cef5)],
        ),
      ),
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: (box.maxHeight - 40).clamp(0, double.infinity),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const _Brand(),
                      SizedBox(
                        height: (box.maxHeight * .46).clamp(160, 360),
                        child: const Center(
                          child: AspectRatio(
                            aspectRatio: 1.24,
                            child: CustomPaint(painter: _WelcomePainter()),
                          ),
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Chia tiền và lên lịch cùng nhóm.',
                            style: TextStyle(
                              fontSize: 36,
                              height: 1.12,
                              letterSpacing: -1.6,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 24),
                          FilledButton(
                            onPressed: onStart,
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text('Bắt đầu'),
                                SizedBox(width: 8),
                                Icon(Icons.arrow_forward, size: 18),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _WelcomePainter extends CustomPainter {
  const _WelcomePainter();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 320, size.height / 258);
    // Layer the three shared tools around the intertwined Loommate mark.
    final wash = Paint()
      ..color = const Color(0x447151bf)
      ..style = PaintingStyle.stroke
      ..strokeWidth = .7;
    for (final inset in [0.0, 14.0, 28.0]) {
      canvas.drawOval(
        Rect.fromLTWH(12 + inset, 22 + inset, 296 - 2 * inset, 212 - 2 * inset),
        wash,
      );
    }
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 21;
    canvas.save();
    canvas.translate(160, 129);
    canvas.rotate(-.55);
    for (final (x, y, color) in [
      (-30.0, -14.0, const Color(0xff7151bf)),
      (30.0, 14.0, const Color(0xff509080)),
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(x, y), width: 72, height: 112),
          const Radius.circular(38),
        ),
        ring..color = color,
      );
    }
    canvas.restore();
    for (final (x, y, icon, color) in [
      (54.0, 56.0, Icons.calendar_month_outlined, purple),
      (
        269.0,
        107.0,
        Icons.account_balance_wallet_outlined,
        const Color(0xff487f70),
      ),
      (86.0, 212.0, Icons.checklist_rounded, const Color(0xff68569c)),
    ]) {
      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(x, y), width: 44, height: 44),
        const Radius.circular(12),
      );
      canvas.drawRRect(rect, Paint()..color = const Color(0xfffafaf9));
      canvas.drawRRect(
        rect,
        Paint()
          ..color = line
          ..style = PaintingStyle.stroke,
      );
      final text = TextPainter(
        text: TextSpan(
          text: String.fromCharCode(icon.codePoint),
          style: TextStyle(
            fontFamily: icon.fontFamily,
            package: icon.fontPackage,
            fontSize: 23,
            color: color,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, Offset(x - text.width / 2, y - text.height / 2));
      text.dispose();
    }
  }

  @override
  bool shouldRepaint(_WelcomePainter old) => false;
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({required this.group, required this.onTap});
  final RecordData group;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final trip = group['type'] == 'Du lịch', home = group['type'] == 'Ở chung';
    final members = rows(
      group,
      'members',
    ).where((m) => m['active'] == true).toList();
    final tint = trip ? const Color(0xffe6e1f4) : const Color(0xffdcECE6);
    final tone = trip ? const Color(0xff63499e) : const Color(0xff3c7365);
    return Material(
      color: glass,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              ExcludeSemantics(
                child: Container(
                  width: 60,
                  height: 72,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: tint,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    trip
                        ? Icons.landscape_outlined
                        : home
                        ? Icons.apartment_rounded
                        : Icons.workspaces_outline,
                    size: 34,
                    color: tone,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      group['type'],
                      style: TextStyle(
                        fontSize: 12,
                        color: tone,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      group['name'],
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 18,
                        letterSpacing: -.35,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${members.length} thành viên · ${group['currency']}${group['locked'] == true ? ' · Đã khóa' : ''}',
                      style: const TextStyle(color: muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, size: 18, color: muted),
            ],
          ),
        ),
      ),
    );
  }
}
