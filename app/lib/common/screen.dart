import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import '../providers/loom_data_provider.dart';
import '../data/record_data.dart';
export 'package:material_ui/material_ui.dart';
export 'package:go_router/go_router.dart' show GoRouterState, GoRouterHelper;
export '../providers/loom_data_provider.dart';
export '../data/record_data.dart';
export '../data/group.dart';
export '../data/ledger.dart'
    show balances, distribute, money, Payment, scale, settlements;
export '../data/event_recurrence.dart' show occurs;
part 'screen_controls.dart';
part 'screen_layout.dart';
part 'record_actions.dart';
part 'page_body.dart';
part 'loom_theme.dart';

const navLabels = ['Nhóm', 'Lịch & việc', 'Thông báo', 'Cài đặt'];
const roots = ['groups', 'personal', 'alerts', 'settings'];
const navIcons = [
  Icons.workspaces_outline,
  Icons.calendar_month_outlined,
  Icons.notifications_none,
  Icons.tune,
];

abstract class ScreenPage extends StatefulWidget {
  const ScreenPage({
    super.key,
    required this.dataProvider,
    required this.route,
  });
  final LoomDataProvider dataProvider;
  final GoRouterState route;
}

abstract class ScreenState extends State<ScreenPage> {
  final draft = <String, dynamic>{};
  final formKey = GlobalKey<FormState>();
  bool busy = false, hidePassword = true;
  String error = '';
  String get page => widget.route.pathParameters['page'] ?? 'welcome';
  String get gid => widget.route.pathParameters['group'] ?? '';
  String get id => widget.route.pathParameters['id'] ?? '';
  Map<String, String> get query => widget.route.uri.queryParameters;
  RecordData get db => widget.dataProvider.data;
  String get memberName => db['memberName'] as String;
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
  }) => runSave(
    () => widget.dataProvider.change(edit),
    go: go,
    stay: stay,
    validate: validate,
    onSaved: onSaved,
  );

  Future<void> runSave(
    Future<void> Function() persist, {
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
      await persist();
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

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.dataProvider,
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
      return buildPage();
    },
  );
  Widget buildPage();
  Widget missing({String title = 'Mục này không còn tồn tại'}) =>
      layout(title, [btn('Nhóm của bạn', () => context.go('/groups'))]);
}
