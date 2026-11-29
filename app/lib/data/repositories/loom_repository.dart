import '../record_data.dart';

abstract interface class LoomRepository {
  Future<RecordData> load();
  Future<void> save(RecordData snapshot);
  RecordData? invitationFor(String groupId);
  String sampleQrCode({required bool joinGroup});
}
