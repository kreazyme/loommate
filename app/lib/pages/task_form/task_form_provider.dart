import 'package:example_template/data/record_data.dart';

RecordData buildTask(RecordData? previous, RecordData draft) {
  return {
    'id': previous?['id'] ?? uid(),
    for (final key in ['name', 'date', 'who'])
      key: draft[key]?.toString().trim() ?? '',
    'done': previous?['done'] ?? false,
  };
}
