import 'package:example_template/providers/loom_data_provider.dart';
import 'package:example_template/data/repositories/demo_loom_repository.dart';
import 'package:example_template/data/repositories/preferences_loom_repository.dart';
import 'package:example_template/data/record_data.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FailOncePreferences extends Fake implements SharedPreferences {
  _FailOncePreferences(this.delegate);
  final SharedPreferences delegate;
  bool failNext = true;

  @override
  String? getString(String key) => delegate.getString(key);

  @override
  Future<bool> setString(String key, String value) async {
    if (failNext) {
      failNext = false;
      return false;
    }
    return delegate.setString(key, value);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'record and notification commit together after a failed save and retry',
    () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = _FailOncePreferences(
        await SharedPreferences.getInstance(),
      );
      final seed = await DemoLoomRepository().load();
      seed['prefs']['task'] = true;
      final repository = PreferencesLoomRepository(
        preferences: () async => preferences,
        fallback: DemoLoomRepository(seed: seed),
      );
      final store = await LoomDataProvider.load(repository);
      final groupId = rows(store.data, 'groups').first['id'] as String;
      final before = clone(store.data);
      var notifications = 0;
      store.addListener(() => notifications++);
      Future<void> saveTask(String name) => store.saveGroupRecord(
        groupId,
        collection: 'tasks',
        kind: 'task',
        detail: 'task',
        record: {'id': 'test-task', 'name': name},
      );

      await expectLater(saveTask('Draft'), throwsFormatException);
      expect(store.data, before);
      expect(notifications, 0);
      await saveTask('Draft');
      await saveTask('Edited');
      final reloaded = await LoomDataProvider.load(repository);
      final group = rows(reloaded.data, 'groups').first;
      expect(
        rows(
          group,
          'tasks',
        ).where((item) => item['id'] == 'test-task').single['name'],
        'Edited',
      );
      expect(
        rows(reloaded.data, 'notes').first['path'],
        '$groupId/task/test-task',
      );
      expect(
        rows(reloaded.data, 'notes').length,
        rows(before, 'notes').length + 2,
      );
      expect(notifications, 2);

      for (final flag in ['locked', 'archived']) {
        await store.changeGroup(
          groupId,
          (group) => group[flag] = true,
          management: true,
        );
        final restricted = clone(store.data);
        await expectLater(saveTask('Blocked'), throwsFormatException);
        expect(store.data, restricted);
        await store.changeGroup(
          groupId,
          (group) => group[flag] = false,
          management: true,
        );
      }
    },
  );
}
