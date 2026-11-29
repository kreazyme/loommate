import 'package:flutter/foundation.dart';
import '../data/record_data.dart';
import '../data/repositories/loom_repository.dart';

class LoomDataProvider extends ChangeNotifier {
  LoomDataProvider._(this._repository, this._data);
  final LoomRepository _repository;
  RecordData _data;
  RecordData get data => _data;
  static Future<LoomDataProvider> load(LoomRepository repository) async =>
      LoomDataProvider._(repository, await repository.load());

  String sampleQrCode({required bool joinGroup}) =>
      _repository.sampleQrCode(joinGroup: joinGroup);
  RecordData? invitedGroup(String groupId) {
    final found = rows(
      data,
      'groups',
    ).where((g) => g['id'] == groupId).firstOrNull;
    if (found == null) return _repository.invitationFor(groupId);
    return found['invite'] == true &&
            found['locked'] != true &&
            found['archived'] != true
        ? found
        : null;
  }

  RecordData _requireGroup(
    RecordData snapshot,
    String id, {
    bool management = false,
  }) {
    final group = rows(
      snapshot,
      'groups',
    ).where((group) => group['id'] == id).firstOrNull;
    if (group == null ||
        (!management &&
            (group['locked'] == true || group['archived'] == true))) {
      throw const FormatException('Nhóm đang ở chế độ chỉ xem.');
    }
    return group;
  }

  Future<void> changeGroup(
    String groupId,
    void Function(RecordData) edit, {
    bool management = false,
  }) => change(
    (snapshot) =>
        edit(_requireGroup(snapshot, groupId, management: management)),
  );

  Future<void> saveGroupRecord(
    String groupId, {
    required String collection,
    required String kind,
    required String detail,
    required RecordData record,
  }) => change((snapshot) {
    final items = rows(_requireGroup(snapshot, groupId), collection);
    final index = items.indexWhere((item) => item['id'] == record['id']);
    final saved = clone(record);
    if (index < 0) {
      items.add(saved);
    } else {
      items[index] = saved;
    }
    if (snapshot['prefs'][kind] == true) {
      rows(snapshot, 'notes').insert(0, {
        'id': uid(),
        'group': groupId,
        'title': saved['name'],
        'path': "$groupId/$detail/${saved['id']}",
        'read': false,
      });
    }
  });

  bool _disposed = false;
  bool _writing = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  Future<void> change(void Function(RecordData data) edit) async {
    if (_writing) {
      throw const FormatException('Đang lưu thay đổi. Vui lòng thử lại.');
    }
    _writing = true;
    try {
      final next = clone(data);
      edit(next);
      await _repository.save(next);
      _data = next;
      if (!_disposed) notifyListeners();
    } finally {
      _writing = false;
    }
  }
}
