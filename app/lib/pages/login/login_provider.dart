import 'package:example_template/data/record_data.dart';

void signIn(RecordData db, String email) {
  db['signed'] = true;
  db['profile']['email'] = email;
}
