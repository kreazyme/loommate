import 'package:example_template/data/record_data.dart';

RecordData buildEvent(RecordData? previous, RecordData draft) {
  return {
    'id': previous?['id'] ?? uid(),
    for (final key in [
      'name',
      'date',
      'time',
      'place',
      'repeat',
      'remind',
      'note',
    ])
      key: draft[key]?.toString().trim() ?? '',
  };
}
