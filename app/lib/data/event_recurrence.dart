import 'record_data.dart';

bool occurs(RecordData event, DateTime date) {
  final current = DateTime.utc(date.year, date.month, date.day);
  final origin = DateTime.parse('${event['date']}T00:00:00Z');
  final days = current.difference(origin).inDays;
  if (days <= 0) return days == 0;
  return switch (event['repeat']) {
    'Hằng ngày' => true,
    'Hằng tuần' => days % 7 == 0,
    'Hằng tháng' => date.day == DateTime.parse(event['date']).day,
    _ => false,
  };
}
