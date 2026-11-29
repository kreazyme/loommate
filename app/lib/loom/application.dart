import 'dart:ui' as ui;
import 'dart:convert';
import 'package:share_plus/share_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'store.dart';
import 'decode_native.dart' if (dart.library.js_interop) 'decode_web.dart';
part 'groups.dart';
part 'finance.dart';
part 'agenda.dart';
part 'scanner.dart';

const purple = Color(0xff7151bf),
    ink = Color(0xff171719),
    muted = Color(0xff595053),
    line = Color(0x19272047),
    glass = Color(0xb0ffffff),
    gain = Color(0xff21815a),
    loss = Color(0xffb34248);
const navLabels = ['Nhóm', 'Lịch & việc', 'Thông báo', 'Cài đặt'];
const roots = ['groups', 'personal', 'alerts', 'settings'];
const navIcons = [
  Icons.workspaces_outline,
  Icons.calendar_month_outlined,
  Icons.notifications_none,
  Icons.tune,
];

class LoomApp extends StatefulWidget {
  const LoomApp({super.key, required this.store});
  final LoomStore store;
  @override
  State<LoomApp> createState() => _LoomAppState();
}

class _LoomAppState extends State<LoomApp> {
  late final router = GoRouter(
    redirect: (c, s) {
      final signed = widget.store.data['signed'] == true;
      final open = ['/', '/login', '/signup', '/reset', '/sent', '/policy'];
      if (!signed && !open.contains(s.uri.path)) return '/login';
      if (signed && ['/', '/login', '/signup'].contains(s.uri.path)) {
        return '/groups';
      }
      return null;
    },
    routes: [
      for (final pattern in [
        '/',
        '/g/:group/:page/:id',
        '/g/:group/:page',
        '/:page',
      ])
        GoRoute(
          path: pattern,
          builder: (c, s) =>
              _Screen(key: ValueKey(s.uri), store: widget.store, route: s),
        ),
    ],
    errorBuilder: (c, s) => Scaffold(
      body: Center(
        child: TextButton(
          onPressed: () => c.go('/groups'),
          child: const Text('Trở về nhóm của bạn'),
        ),
      ),
    ),
  );
  @override
  void dispose() {
    router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: line),
    );
    return MaterialApp.router(
      title: 'Loommate',
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      locale: const Locale('vi'),
      supportedLocales: const [Locale('vi')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: purple).copyWith(
          primary: purple,
          surface: Colors.white,
          onSurface: ink,
          error: loss,
        ),
        scaffoldBackgroundColor: const Color(0xfff3f8f7),
        focusColor: const Color(0x33432f85),
        textTheme: const TextTheme(
          bodyMedium: TextStyle(fontSize: 14, height: 1.45, color: ink),
          titleMedium: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 17,
            color: ink,
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: border,
          enabledBorder: border,
          focusedBorder: border.copyWith(
            borderSide: const BorderSide(color: purple, width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 14,
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(44, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(44, 48),
            backgroundColor: glass,
            side: const BorderSide(color: line),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ),
    );
  }
}

class _Screen extends StatefulWidget {
  const _Screen({super.key, required this.store, required this.route});
  final LoomStore store;
  final GoRouterState route;
  @override
  State<_Screen> createState() => _ScreenState();
}

class _ScreenState extends State<_Screen> {
  final draft = <String, dynamic>{};
  final formKey = GlobalKey<FormState>();
  bool busy = false, hidePassword = true;
  String error = '';
  String get page => widget.route.pathParameters['page'] ?? 'welcome';
  String get gid => widget.route.pathParameters['group'] ?? '';
  String get id => widget.route.pathParameters['id'] ?? '';
  Map<String, String> get query => widget.route.uri.queryParameters;
  RecordData get db => widget.store.data;
  RecordData? groupIn(RecordData db) =>
      rows(db, 'groups').where((g) => g['id'] == gid).firstOrNull;
  RecordData get group => groupIn(db) ?? {};
  bool get editable => group['locked'] != true && group['archived'] != true;
  List<String> get active => [
    for (final m in rows(group, 'members'))
      if (m['active'] == true) m['name'] as String,
  ];
  RecordData? item(String collection) =>
      rows(group, collection).where((o) => o['id'] == id).firstOrNull;
  String get currency => group['currency'];
  String path(String p, [String? key]) =>
      '/g/${Uri.encodeComponent(gid)}/$p${key == null ? '' : '/${Uri.encodeComponent(key)}'}';
  void open(String p) => context.push(p);
  void back() {
    if (context.canPop()) {
      context.pop();
    } else {
      final parent = switch (page) {
        'tx' || 'balance' || 'transaction' => 'finance',
        'event' || 'eventForm' => 'schedule',
        'task' || 'taskForm' => 'tasks',
        'pass' || 'passForm' => 'wallet',
        'member' || 'memberForm' => 'members',
        _ => 'hub',
      };
      if (db['signed'] != true) {
        context.go(page == 'login' ? '/' : '/login');
      } else if (gid.isEmpty || page == 'hub') {
        context.go(
          group['archived'] == true ? '/groups?archived=true' : '/groups',
        );
      } else {
        context.go(path(parent));
      }
    }
  }

  void change(VoidCallback fn) => setState(fn);
  void select(String key, dynamic value) => change(() => draft[key] = value);
  dynamic val(String key, dynamic initial) =>
      draft.putIfAbsent(key, () => initial);
  void message(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  Future<void> save(
    void Function(RecordData) edit, {
    String? go,
    bool stay = false,
    bool validate = true,
    VoidCallback? onSaved,
  }) async {
    if (busy || (validate && !(formKey.currentState?.validate() ?? true))) {
      return;
    }
    change(() {
      busy = true;
      error = '';
    });
    try {
      await widget.store.change(edit);
      if (!mounted) return;
      if (go != null) {
        context.go(go);
      } else if (onSaved != null) {
        onSaved();
      } else if (!stay) {
        back();
      }
    } catch (e) {
      if (mounted) {
        change(
          () => error = e is FormatException
              ? e.message
              : 'Không thể lưu. Vui lòng thử lại.',
        );
      }
    } finally {
      if (mounted) change(() => busy = false);
    }
  }

  void editGroup(
    void Function(RecordData) edit, {
    bool stay = false,
    String? go,
    bool management = false,
  }) => save(
    (d) {
      final g = groupIn(d);
      if (g == null ||
          (!management && (g['locked'] == true || g['archived'] == true))) {
        throw const FormatException('Nhóm đang ở chế độ chỉ xem.');
      }
      edit(g);
    },
    stay: stay,
    go: go,
  );
  Future<bool> confirm(String title, String text, String label) async =>
      await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(title),
          content: Text(text),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Hủy'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: Text(label),
            ),
          ],
        ),
      ) ??
      false;
  Widget btn(
    String label,
    VoidCallback action, {
    bool primary = true,
    IconData? icon,
  }) {
    final child = Text(label, textAlign: TextAlign.center);
    return primary
        ? FilledButton.icon(
            onPressed: busy ? null : action,
            icon: icon == null ? null : Icon(icon, size: 18),
            label: child,
          )
        : OutlinedButton.icon(
            onPressed: busy ? null : action,
            icon: icon == null ? null : Icon(icon, size: 18),
            label: child,
          );
  }

  Widget card(Widget child, {Color color = glass}) => Material(
    color: color,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: const BorderSide(color: line),
    ),
    child: Padding(padding: const EdgeInsets.all(16), child: child),
  );
  Widget section(String title) => Padding(
    padding: const EdgeInsets.only(top: 12),
    child: Text(title, style: Theme.of(context).textTheme.titleMedium),
  );
  Widget empty(String msg) =>
      card(Text(msg, style: const TextStyle(color: muted)));
  Widget tile(
    String title,
    String sub,
    IconData icon,
    VoidCallback? action, {
    String end = '',
    Color tone = purple,
  }) {
    return Material(
      color: glass,
      borderRadius: BorderRadius.circular(12),
      child: ListTile(
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: line),
          borderRadius: BorderRadius.circular(12),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
        leading: CircleAvatar(
          radius: 18,
          backgroundColor: tone.withValues(alpha: .10),
          child: Icon(icon, size: 19, color: tone),
        ),
        title: Text(
          title,
          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        ),
        subtitle: sub.isEmpty
            ? null
            : Text(sub, style: const TextStyle(fontSize: 12, color: muted)),
        trailing: end.isNotEmpty
            ? ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth:
                      MediaQuery.sizeOf(context).width.clamp(0, 560) * .29,
                ),
                child: Text(
                  end,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontSize: 12,
                    color: tone,
                    fontWeight: FontWeight.w600,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              )
            : action == null
            ? null
            : const Icon(Icons.chevron_right, size: 18, color: muted),
        onTap: action,
      ),
    );
  }

  Widget segments(
    List<String> labels,
    String selected,
    ValueChanged<String> onChange,
  ) => Container(
    padding: const EdgeInsets.all(3),
    decoration: BoxDecoration(
      color: const Color(0xffe8e6e4),
      borderRadius: BorderRadius.circular(24),
    ),
    child: Row(
      children: [
        for (final label in labels)
          Expanded(
            child: Semantics(
              selected: label == selected,
              child: Material(
                color: label == selected ? Colors.white : Colors.transparent,
                borderRadius: BorderRadius.circular(22),
                elevation: label == selected ? 1 : 0,
                child: InkWell(
                  borderRadius: BorderRadius.circular(22),
                  onTap: () => onChange(label),
                  child: Container(
                    alignment: Alignment.center,
                    constraints: const BoxConstraints(minHeight: 44),
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: label == selected
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
  Widget field(
    String key,
    String label, {
    String initial = '',
    bool required = true,
    bool email = false,
    bool password = false,
    bool number = false,
    int lines = 1,
    String? Function(String)? check,
  }) {
    val(key, initial);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        const SizedBox(height: 6),
        TextFormField(
          key: ValueKey(key),
          initialValue: draft[key],
          onChanged: (v) => draft[key] = v,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          obscureText: password && hidePassword,
          maxLines: lines,
          keyboardType: email
              ? TextInputType.emailAddress
              : number
              ? const TextInputType.numberWithOptions(decimal: true)
              : TextInputType.text,
          decoration: InputDecoration(
            semanticCounterText: label,
            hintText: label,
            suffixIcon: password
                ? IconButton(
                    tooltip: hidePassword ? 'Hiện mật khẩu' : 'Ẩn mật khẩu',
                    icon: Icon(
                      hidePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () => change(() => hidePassword = !hidePassword),
                  )
                : null,
          ),
          validator: (value) {
            final v = (value ?? '').trim();
            if (required && v.isEmpty) {
              return 'Vui lòng nhập ${label.toLowerCase()}.';
            }
            if (email && !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v)) {
              return 'Email chưa hợp lệ.';
            }
            return check?.call(v);
          },
        ),
      ],
    );
  }

  String str(String k) => draft[k]?.toString().trim() ?? '';
  Widget pick(
    String key,
    String label,
    List<String> options, {
    String? initial,
  }) {
    final v = val(key, initial ?? options.first);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        const SizedBox(height: 6),
        DropdownButtonFormField<String>(
          key: ValueKey('$key:$v'),
          isExpanded: true,
          initialValue: v,
          items: [
            for (final o in options) DropdownMenuItem(value: o, child: Text(o)),
          ],
          onChanged: (s) {
            if (s != null) select(key, s);
          },
        ),
      ],
    );
  }

  Widget dateField(
    String key,
    String label,
    String initial, {
    bool past = false,
  }) {
    final value = val(key, initial) as String;
    return tile(
      label,
      niceDate(value),
      Icons.calendar_today_outlined,
      () async {
        final date = await showDatePicker(
          context: context,
          initialDate: DateTime.parse(value),
          firstDate: DateTime(1900),
          lastDate: past ? DateTime.now() : DateTime(2200),
        );
        if (date != null && mounted) select(key, day(date));
      },
    );
  }

  Widget layout(
    String title,
    List<Widget> children, {
    String? caption,
    bool navigation = false,
    bool leading = true,
  }) {
    final index = roots.indexOf(page);
    final signed = db['signed'] == true;
    return Scaffold(
      backgroundColor: const Color(0xfff3f8f7),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(-.84, -1),
            radius: 1,
            colors: [Color(0xfff1e4e2), Color(0xfff3f8f7)],
          ),
        ),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(.85, 1),
              radius: .85,
              colors: [Color(0xffb4bdf6), Color(0x00b4bdf6)],
            ),
          ),
          child: SafeArea(
            bottom: !navigation,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 596),
                child: Form(
                  key: formKey,
                  child: _PageBody(
                    eager:
                        page.endsWith("Form") ||
                        [
                          "transaction",
                          "signup",
                          "login",
                          "reset",
                          "profile",
                        ].contains(page),
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 32),
                    children: [
                      Row(
                        children: [
                          if (leading && !navigation)
                            IconButton(
                              tooltip: 'Quay lại',
                              onPressed: back,
                              icon: const Icon(Icons.arrow_back_rounded),
                            ),
                          const Expanded(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: _Brand(),
                              ),
                            ),
                          ),
                          if (signed)
                            CircleAvatar(
                              radius: 16,
                              backgroundColor: const Color(0xffe3dcf3),
                              child: Text(
                                (db['profile']['name'] as String)
                                    .characters
                                    .first,
                                style: const TextStyle(
                                  color: purple,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 26),
                      if (caption != null)
                        Text(
                          caption,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: muted,
                          ),
                        ),
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -.8,
                          height: 1.24,
                        ),
                      ),
                      const SizedBox(height: 18),
                      for (final child in children)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: child,
                        ),
                      if (error.isNotEmpty)
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            error,
                            style: const TextStyle(color: loss),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: navigation
          ? NavigationBar(
              height: 70,
              backgroundColor: Colors.white,
              indicatorColor: const Color(0xffe7dff6),
              selectedIndex: index < 0 ? 0 : index,
              onDestinationSelected: (i) => context.go('/${roots[i]}'),
              destinations: [
                for (int i = 0; i < 4; i++)
                  NavigationDestination(
                    icon: Badge(
                      isLabelVisible:
                          i == 2 &&
                          rows(db, 'notes').any((n) => n['read'] == false),
                      child: Icon(navIcons[i]),
                    ),
                    label: navLabels[i],
                  ),
              ],
            )
          : null,
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.store,
    builder: (c, _) {
      const rootPages = {
        'welcome',
        'login',
        'signup',
        'reset',
        'sent',
        'policy',
        'groups',
        'personal',
        'alerts',
        'note',
        'settings',
        'groupForm',
        'profile',
        'prefs',
        'scan',
        'join',
      };
      if ((gid.isEmpty && !rootPages.contains(page)) ||
          (gid.isNotEmpty && groupIn(db) == null)) {
        return missing();
      }
      return switch (page) {
        'finance' || 'tx' || 'transaction' || 'balance' => financeScreen(),
        'schedule' ||
        'event' ||
        'eventForm' ||
        'tasks' ||
        'task' ||
        'taskForm' ||
        'wallet' ||
        'pass' ||
        'passForm' ||
        'personal' => agendaScreen(),
        'scan' || 'share' || 'join' => scanScreen(),
        _ => groupScreen(),
      };
    },
  );
  Widget missing() => layout('Mục này không còn tồn tại', [
    btn('Nhóm của bạn', () => context.go('/groups')),
  ]);
}

class _Brand extends StatelessWidget {
  const _Brand();
  @override
  Widget build(BuildContext context) => const Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(Icons.all_inclusive_rounded, color: purple, size: 30),
      SizedBox(width: 6),
      Text(
        'Loommate',
        style: TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 18,
          letterSpacing: -.8,
        ),
      ),
    ],
  );
}

class _PageBody extends StatelessWidget {
  const _PageBody({
    required this.eager,
    required this.padding,
    required this.children,
  });
  final bool eager;
  final EdgeInsets padding;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => eager
      ? SingleChildScrollView(
          padding: padding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        )
      : ListView(padding: padding, children: children);
}
