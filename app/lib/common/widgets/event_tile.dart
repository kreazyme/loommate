import 'package:example_template/common/screen.dart';

extension EventTile on ScreenState {
  Widget eventTile(
    RecordData g,
    RecordData e,
    String date, {
    bool personal = false,
  }) => tile(
    e['name'],
    '${personal ? g['name'] : e['place']} · ${niceDate(date)}',
    Icons.event_outlined,
    () => open('/g/${g['id']}/event/${e['id']}?date=$date'),
    end: e['time'],
  );
}
