import 'package:example_template/common/screen.dart';
import 'package:example_template/common/widgets/agenda_record_detail.dart';
import 'event_provider.dart';

class EventPage extends ScreenPage {
  const EventPage({
    super.key,
    required super.dataProvider,
    required super.route,
  });
  @override
  State<ScreenPage> createState() => _EventState();
}

class _EventState extends ScreenState {
  @override
  Widget buildPage() {
    return recordDetail(eventById(group, id), 'events');
  }
}
