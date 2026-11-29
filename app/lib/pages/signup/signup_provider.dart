import 'package:example_template/data/record_data.dart';

void registerProfile(
  RecordData db, {
  required String name,
  required String email,
  required bool agreed,
}) {
  if (!agreed) {
    throw const FormatException(
      'Vui lòng đồng ý với điều khoản và chính sách.',
    );
  }
  db['signed'] = true;
  db['profile'] = {'name': name, 'email': email};
}
