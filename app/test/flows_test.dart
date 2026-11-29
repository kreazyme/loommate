import 'package:example_template/data/ledger.dart';
import 'package:example_template/application.dart';
import 'package:example_template/data/record_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:example_template/data/repositories/demo_loom_repository.dart';
import 'package:example_template/providers/loom_data_provider.dart';
import 'package:example_template/data/event_recurrence.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late DemoLoomRepository repository;
  late LoomDataProvider store;
  setUp(() async {
    repository = DemoLoomRepository();
    store = await LoomDataProvider.load(repository);
  });
  Future<void> launch(WidgetTester t, {bool signed = true}) async {
    await store.change((data) => data['signed'] = signed);
    await t.pumpWidget(LoomApp(dataProvider: store));
    await t.pumpAndSettle();
  }

  Future<void> tap(WidgetTester t, String label) async {
    final target = find.text(label).last;
    await t.pumpAndSettle();
    await t.ensureVisible(target);
    await t.pumpAndSettle();
    await t.tap(target);
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  }

  Future<void> route(WidgetTester t, String path) async {
    GoRouter.of(t.element(find.byType(Scaffold).last)).go(path);
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  }

  testWidgets('Launch, validate sign-in, open a group and navigate modules', (
    t,
  ) async {
    await launch(t, signed: false);
    await tap(t, 'Bắt đầu');
    await tap(t, 'Đăng nhập');
    expect(find.text('Vui lòng nhập email.'), findsOneWidget);
    await tap(t, 'Dùng tài khoản demo');
    await tap(t, 'Đà Lạt cuối tuần');
    await tap(t, 'Chia tiền');
    expect(find.text('Tiền homestay'), findsOneWidget);
    await tap(t, 'Công nợ');
    expect(find.text('Số dư thành viên'), findsOneWidget);
    await tap(t, 'Tổng quan');
    expect(find.text('Chi ròng của nhóm'), findsOneWidget);
  });
  testWidgets('Split a meal then settle without increasing group spending', (
    t,
  ) async {
    await store.change(
      (data) => rows(rows(data, 'groups').first, 'tx').clear(),
    );
    await launch(t);
    await route(t, '/g/da-lat/transaction');
    await t.enterText(find.byKey(const ValueKey('name')), 'Bữa ăn');
    await t.enterText(find.byKey(const ValueKey('amount')), '300000');
    await tap(t, 'Lưu giao dịch');
    RecordData current() => rows(store.data, 'groups').first;
    expect(balances(current()), {
      'An': 200000,
      'Bình': -100000,
      'Chi': -100000,
    });
    await route(t, '/g/da-lat/transaction?from=B%C3%ACnh&to=An&amount=100000');
    await tap(t, 'Xác nhận đã trả');
    expect(balances(current()), {'An': 100000, 'Bình': 0, 'Chi': -100000});
    expect(
      rows(current(), 'tx').where((t) => t['type'] == 'chi').single['total'],
      300000,
    );
    final restored = await LoomDataProvider.load(repository);
    expect(balances(rows(restored.data, 'groups').first), balances(current()));
  });
  testWidgets(
    'Schedule views, personal tasks, invite review and locked group',
    (t) async {
      await launch(t);
      await route(t, '/g/da-lat/schedule');
      for (final tab in ['Bản đồ', 'Tháng', 'Tuần', 'Ngày', 'Danh sách']) {
        await tap(t, tab);
      }
      await tap(t, 'Nhận phòng');
      expect(find.text('Homestay Đà Lạt'), findsOneWidget);
      await route(t, '/personal');
      await tap(t, 'Việc của tôi');
      await tap(t, 'Nhận vé xe cho cả nhóm');
      await tap(t, 'Đánh dấu đã xong');
      expect(
        rows(rows(store.data, 'groups').first, 'tasks').first['done'],
        true,
      );
      await route(t, '/scan');
      await tap(t, 'Thử quét QR mẫu');
      await tap(t, 'Xác nhận tham gia');
      expect(rows(store.data, 'groups').length, 3);
      await store.change((d) => rows(d, 'groups').first['locked'] = true);
      await route(t, '/g/da-lat/finance');
      expect(find.text('Ghi giao dịch'), findsNothing);
    },
  );
  testWidgets('Create a group, manage its members, archive and restore it', (
    t,
  ) async {
    await launch(t);
    await tap(t, 'Tạo nhóm');
    await t.enterText(find.byKey(const ValueKey('name')), 'Nhà mới');
    await tap(t, 'Lưu nhóm');
    await tap(t, 'Thành viên');
    await tap(t, 'Thêm thành viên');
    await t.enterText(find.byKey(const ValueKey('name')), 'Mai');
    await tap(t, 'Thêm vào nhóm');
    await tap(t, 'Mai');
    await tap(t, 'Cho rời nhóm');
    await tap(t, 'Xác nhận');
    final key = rows(store.data, 'groups').last['id'];
    expect(
      rows(rows(store.data, 'groups').last, 'members').last['active'],
      false,
    );
    await route(t, '/g/$key/manage');
    await tap(t, 'Lưu trữ nhóm');
    await tap(t, 'Lưu trữ nhóm');
    expect(find.text('Nhà mới'), findsOneWidget);
    await tap(t, 'Nhà mới');
    await tap(t, 'Quản lý nhóm');
    await tap(t, 'Khôi phục nhóm');
    await tap(t, 'Khôi phục nhóm');
    expect(rows(store.data, 'groups').last['archived'], false);
  });
  testWidgets('Wallet QR review saves a pass and allows editing and deletion', (
    t,
  ) async {
    await launch(t);
    await route(t, '/g/da-lat/wallet');
    await tap(t, 'Quét QR');
    await tap(t, 'Thử quét QR mẫu');
    await t.enterText(find.byKey(const ValueKey('name')), 'Vé xe');
    await tap(t, 'Lưu vào ví');
    expect(find.text('DL-3028'), findsOneWidget);
    await tap(t, 'Sửa');
    await t.enterText(find.byKey(const ValueKey('value')), 'DL-3029');
    await tap(t, 'Lưu vào ví');
    expect(find.text('DL-3029'), findsOneWidget);
    await tap(t, 'Xóa khỏi ví');
    await tap(t, 'Xóa khỏi ví');
    expect(rows(rows(store.data, 'groups').first, 'wallet').length, 1);
  });
  testWidgets('Small screen, large type, date picker and itemized splits', (
    t,
  ) async {
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(320, 690);
    t.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
    await launch(t);
    await route(t, '/g/da-lat/transaction');
    await tap(t, 'Ngày giao dịch');
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    await tap(t, 'Chia đều');
    await tap(t, 'Theo từng món');
    await tap(t, 'Thêm món');
    expect(find.text('Món 2'), findsOneWidget);
    await tap(t, 'Gỡ món');
    await t.enterText(find.byKey(const ValueKey('name')), 'Đồ uống');
    await t.enterText(find.byKey(const ValueKey('amount')), '90000');
    await t.enterText(find.byKey(const ValueKey('lineName0')), 'Cà phê');
    await t.enterText(find.byKey(const ValueKey('lineAmount0')), '90000');
    await tap(t, 'Lưu giao dịch');
    final tnx = rows(rows(store.data, 'groups').first, 'tx').last;
    expect(tnx['shares'], {'An': 30000, 'Bình': 30000, 'Chi': 30000});
  });
  testWidgets(
    'Saved schedule edits appear in the hub, group calendar, map and personal agenda',
    (t) async {
      await launch(t);
      await route(t, '/g/da-lat/event/xe');
      await tap(t, 'Sửa lịch');
      await t.enterText(find.byKey(const ValueKey('name')), 'Xe khởi hành');
      await t.enterText(find.byKey(const ValueKey('place')), 'Cổng số 3');
      await tap(t, 'Lưu lịch');
      expect(find.text('Cổng số 3'), findsOneWidget);
      await route(t, '/g/da-lat/hub');
      await t.scrollUntilVisible(find.text('Xe khởi hành'), 300);
      expect(find.text('Xe khởi hành'), findsOneWidget);
      await route(t, '/g/da-lat/schedule');
      await tap(t, 'Bản đồ');
      expect(find.text('Cổng số 3'), findsOneWidget);
      await tap(t, 'Ngày');
      expect(find.text('Xe khởi hành'), findsOneWidget);
      await route(t, '/personal');
      await t.scrollUntilVisible(find.text('Xe khởi hành'), 300);
      await tap(t, 'Xe khởi hành');
      expect(find.text('Cổng số 3'), findsOneWidget);
    },
  );
  test('Currency conversion preserves transaction and ledger totals', () {
    final g = clone(rows(store.data, 'groups').first);
    convertLedger(g, 'USD', '0.00004');
    expect(rows(g, 'tx').first['total'], 4800);
    for (final tx in rows(g, 'tx')) {
      expect(
        (tx['shares'] as RecordData).values.cast<int>().reduce((a, b) => a + b),
        tx['total'],
      );
    }
    expect(balances(g).values.reduce((a, b) => a + b), 0);
  });
  test('Recurring events and cent rounding', () {
    expect(
      occurs({
        'date': '2026-11-29',
        'repeat': 'Hằng tuần',
      }, DateTime(2026, 12, 6)),
      isTrue,
    );
    expect(
      occurs({
        'date': '2026-11-29',
        'repeat': 'Hằng tuần',
      }, DateTime(2026, 11, 22)),
      isFalse,
    );
    expect(
      distribute(100, {'A': 1, 'B': 1, 'C': 1}).values.reduce((a, b) => a + b),
      100,
    );
  });
}
