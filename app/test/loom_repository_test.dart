import 'dart:convert';

import 'package:example_template/data/repositories/demo_loom_repository.dart';
import 'package:example_template/data/repositories/preferences_loom_repository.dart';
import 'package:example_template/providers/loom_data_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'providers can use independent repositories with the same seed',
    () async {
      final seed = {'memberName': 'Chi', 'signed': false};
      final first = DemoLoomRepository(seed: seed);
      final second = DemoLoomRepository(seed: seed);
      final provider = await LoomDataProvider.load(first);
      addTearDown(provider.dispose);
      await provider.change((data) => data['signed'] = true);
      expect((await first.load())['signed'], true);
      expect((await second.load())['signed'], false);
      expect(seed['signed'], false);
    },
  );

  test(
    'existing local snapshot takes priority over demo and retains its member identity',
    () async {
      SharedPreferences.setMockInitialValues({
        PreferencesLoomRepository.key: jsonEncode({
          'signed': true,
          'profile': {'name': 'Tên mới'},
          'groups': [],
        }),
      });
      final repository = PreferencesLoomRepository(
        preferences: SharedPreferences.getInstance,
        fallback: DemoLoomRepository(
          seed: {'signed': false, 'memberName': 'Chi'},
        ),
      );
      final data = await repository.load();
      expect(data['memberName'], 'An');
      expect(data['profile']['name'], 'Tên mới');
      expect(data['groups'], isEmpty);
      expect(data['signed'], true);
    },
  );
}
