import 'dart:convert';

typedef RecordData = Map<String, dynamic>;
List<RecordData> rows(RecordData item, String field) =>
    (item[field] as List).cast<RecordData>();
String day(DateTime value) => value.toIso8601String().substring(0, 10);
String niceDate(String value) => value.split('-').reversed.join('/');
String today() => day(DateTime.now());
String uid() => DateTime.now().microsecondsSinceEpoch.toRadixString(36);
RecordData clone(RecordData value) =>
    jsonDecode(jsonEncode(value)) as RecordData;
