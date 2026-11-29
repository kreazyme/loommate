import 'package:example_template/data/record_data.dart';

RecordData? notificationById(RecordData db, String? id) =>
    rows(db, 'notes').where((n) => n['id'] == id).firstOrNull;
