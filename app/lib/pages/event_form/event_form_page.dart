import 'package:example_template/common/screen.dart';
import 'package:example_template/common/widgets/agenda_record_form.dart';
import 'event_form_provider.dart';

class EventFormPage extends ScreenPage {
  const EventFormPage({
    super.key,
    required super.dataProvider,
    required super.route,
  });
  @override
  State<ScreenPage> createState() => _EventFormState();
}

class _EventFormState extends ScreenState {
  @override
  Widget buildPage() {
    return itemForm('events', buildEvent);
  }
}
