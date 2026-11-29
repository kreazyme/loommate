import 'package:example_template/data/record_data.dart';

void addMember(RecordData group, String name) {
  final people = rows(group, 'members');
  if (people.any(
    (m) => m['name'].toString().toLowerCase() == name.toLowerCase(),
  )) {
    throw const FormatException('Tên này đã có trong nhóm.');
  }
  people.add({'name': name, 'active': true});
}
