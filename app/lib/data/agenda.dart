import 'event_recurrence.dart';
import 'package:example_template/data/record_data.dart';

typedef Occurrence = ({RecordData g, RecordData e, String date});
List<Occurrence> agenda(Iterable<RecordData> groups, DateTime start, int days) {
  final items = <Occurrence>[];
  for (var i = 0; i < days; i++) {
    final date = DateTime(start.year, start.month, start.day + i);
    for (final g in groups) {
      for (final e in rows(g, 'events').where((e) => occurs(e, date))) {
        items.add((g: g, e: e, date: day(date)));
      }
    }
  }
  items.sort(
    (a, b) => ('${a.date}${a.e['time']}').compareTo('${b.date}${b.e['time']}'),
  );
  return items;
}
