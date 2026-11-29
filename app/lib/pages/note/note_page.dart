import 'package:example_template/common/screen.dart';
import 'note_provider.dart';

class NotePage extends ScreenPage {
  const NotePage({
    super.key,
    required super.dataProvider,
    required super.route,
  });
  @override
  State<ScreenPage> createState() => _NoteState();
}

class _NoteState extends ScreenState {
  @override
  Widget buildPage() {
    final note = notificationById(db, query['id']);
    if (note == null) return missing();
    return layout(note['title'], [
      btn('Xem trong nhóm', () => open('/g/${note['path']}')),
    ], caption: 'Thông báo');
  }
}
