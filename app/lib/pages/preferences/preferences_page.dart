import 'package:example_template/common/screen.dart';
import 'preferences_provider.dart';

class PreferencesPage extends ScreenPage {
  const PreferencesPage({
    super.key,
    required super.dataProvider,
    required super.route,
  });
  @override
  State<ScreenPage> createState() => _PreferencesState();
}

class _PreferencesState extends ScreenState {
  @override
  Widget buildPage() {
    return layout('Tùy chọn thông báo', [
      for (final e in notificationOptions.entries)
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
          (d) => d['prefs'] = {
            for (final k in notificationOptions.keys) k: draft[k],
          },
        ),
      ),
    ]);
  }
}
