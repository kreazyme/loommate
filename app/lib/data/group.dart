import 'record_data.dart';

RecordData newGroup(
  String name,
  String currency, {
  required String memberName,
}) => {
  'id': uid(),
  'name': name,
  'type': 'Chưa phân loại',
  'currency': currency,
  'members': [
    {'name': memberName, 'active': true},
  ],
  'archived': false,
  'locked': false,
  'invite': true,
  'events': [],
  'tasks': [],
  'tx': [],
  'wallet': [],
};
