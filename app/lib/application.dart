import 'pages/missing/missing_page.dart';
import 'package:go_router/go_router.dart';
import 'common/screen.dart';
import 'package:example_template/pages/welcome/welcome_page.dart';
import 'package:example_template/pages/reset_sent/reset_sent_page.dart';
import 'package:example_template/pages/login/login_page.dart';
import 'package:example_template/pages/signup/signup_page.dart';
import 'package:example_template/pages/password_reset/password_reset_page.dart';
import 'package:example_template/pages/groups/groups_page.dart';
import 'package:example_template/pages/hub/hub_page.dart';
import 'package:example_template/pages/group_form/group_form_page.dart';
import 'package:example_template/pages/manage/manage_page.dart';
import 'package:example_template/pages/members/members_page.dart';
import 'package:example_template/pages/member/member_page.dart';
import 'package:example_template/pages/member_form/member_form_page.dart';
import 'package:example_template/pages/privacy/privacy_page.dart';
import 'package:example_template/pages/profile/profile_page.dart';
import 'package:example_template/pages/preferences/preferences_page.dart';
import 'package:example_template/pages/note/note_page.dart';
import 'package:example_template/pages/alerts/alerts_page.dart';
import 'package:example_template/pages/settings/settings_page.dart';
import 'package:example_template/pages/finance/finance_page.dart';
import 'package:example_template/pages/balance/balance_page.dart';
import 'package:example_template/pages/transaction_detail/transaction_detail_page.dart';
import 'package:example_template/pages/transaction/transaction_page.dart';
import 'package:example_template/pages/tasks/tasks_page.dart';
import 'package:example_template/pages/wallet/wallet_page.dart';
import 'package:example_template/pages/event_form/event_form_page.dart';
import 'package:example_template/pages/event/event_page.dart';
import 'package:example_template/pages/task_form/task_form_page.dart';
import 'package:example_template/pages/task/task_page.dart';
import 'package:example_template/pages/pass_form/pass_form_page.dart';
import 'package:example_template/pages/pass/pass_page.dart';
import 'package:example_template/pages/personal/personal_page.dart';
import 'package:example_template/pages/schedule/schedule_page.dart';
import 'package:example_template/pages/join/join_page.dart';
import 'package:example_template/pages/share/share_page.dart';
import 'package:example_template/pages/scan/scan_page.dart';

Widget _routePage(LoomDataProvider dataProvider, GoRouterState route) {
  final key = ValueKey(route.uri);
  return switch (route.pathParameters['page'] ?? 'welcome') {
    'welcome' => WelcomePage(
      key: key,
      dataProvider: dataProvider,
      route: route,
    ),
    'sent' => ResetSentPage(key: key, dataProvider: dataProvider, route: route),
    'login' => LoginPage(key: key, dataProvider: dataProvider, route: route),
    'signup' => SignupPage(key: key, dataProvider: dataProvider, route: route),
    'reset' => PasswordResetPage(
      key: key,
      dataProvider: dataProvider,
      route: route,
    ),
    'groups' => GroupsPage(key: key, dataProvider: dataProvider, route: route),
    'hub' => HubPage(key: key, dataProvider: dataProvider, route: route),
    'groupForm' => GroupFormPage(
      key: key,
      dataProvider: dataProvider,
      route: route,
    ),
    'manage' => ManagePage(key: key, dataProvider: dataProvider, route: route),
    'members' => MembersPage(
      key: key,
      dataProvider: dataProvider,
      route: route,
    ),
    'member' => MemberPage(key: key, dataProvider: dataProvider, route: route),
    'memberForm' => MemberFormPage(
      key: key,
      dataProvider: dataProvider,
      route: route,
    ),
    'policy' => PrivacyPage(key: key, dataProvider: dataProvider, route: route),
    'profile' => ProfilePage(
      key: key,
      dataProvider: dataProvider,
      route: route,
    ),
    'prefs' => PreferencesPage(
      key: key,
      dataProvider: dataProvider,
      route: route,
    ),
    'note' => NotePage(key: key, dataProvider: dataProvider, route: route),
    'alerts' => AlertsPage(key: key, dataProvider: dataProvider, route: route),
    'settings' => SettingsPage(
      key: key,
      dataProvider: dataProvider,
      route: route,
    ),
    'finance' => FinancePage(
      key: key,
      dataProvider: dataProvider,
      route: route,
    ),
    'balance' => BalancePage(
      key: key,
      dataProvider: dataProvider,
      route: route,
    ),
    'tx' => TransactionDetailPage(
      key: key,
      dataProvider: dataProvider,
      route: route,
    ),
    'transaction' => TransactionPage(
      key: key,
      dataProvider: dataProvider,
      route: route,
    ),
    'tasks' => TasksPage(key: key, dataProvider: dataProvider, route: route),
    'wallet' => WalletPage(key: key, dataProvider: dataProvider, route: route),
    'eventForm' => EventFormPage(
      key: key,
      dataProvider: dataProvider,
      route: route,
    ),
    'event' => EventPage(key: key, dataProvider: dataProvider, route: route),
    'taskForm' => TaskFormPage(
      key: key,
      dataProvider: dataProvider,
      route: route,
    ),
    'task' => TaskPage(key: key, dataProvider: dataProvider, route: route),
    'passForm' => PassFormPage(
      key: key,
      dataProvider: dataProvider,
      route: route,
    ),
    'pass' => PassPage(key: key, dataProvider: dataProvider, route: route),
    'personal' => PersonalPage(
      key: key,
      dataProvider: dataProvider,
      route: route,
    ),
    'schedule' => SchedulePage(
      key: key,
      dataProvider: dataProvider,
      route: route,
    ),
    'join' => JoinPage(key: key, dataProvider: dataProvider, route: route),
    'share' => SharePage(key: key, dataProvider: dataProvider, route: route),
    'scan' => ScanPage(key: key, dataProvider: dataProvider, route: route),
    _ => MissingPage(key: key, dataProvider: dataProvider, route: route),
  };
}

class LoomApp extends StatefulWidget {
  const LoomApp({super.key, required this.dataProvider});
  final LoomDataProvider dataProvider;
  @override
  State<LoomApp> createState() => _LoomAppState();
}

class _LoomAppState extends State<LoomApp> {
  late final router = GoRouter(
    redirect: (c, s) {
      final signed = widget.dataProvider.data['signed'] == true;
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
          builder: (c, s) => _routePage(widget.dataProvider, s),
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
    return MaterialApp.router(
      title: 'Loommate',
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      locale: const Locale('vi'),
      supportedLocales: const [Locale('vi')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: loomTheme(),
    );
  }
}
