import 'package:example_template/data/record_data.dart';

List<RecordData> scheduledEvents(RecordData group) =>
    rows(group, 'events').toList()..sort(
      (a, b) =>
          ('${a['date']}${a['time']}').compareTo('${b['date']}${b['time']}'),
    );
