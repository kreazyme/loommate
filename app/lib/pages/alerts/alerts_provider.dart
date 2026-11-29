import 'package:example_template/data/record_data.dart';

List<RecordData> notifications(RecordData db) => rows(db, 'notes');
