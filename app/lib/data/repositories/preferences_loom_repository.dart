import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../record_data.dart';
import 'loom_repository.dart';

class PreferencesLoomRepository implements LoomRepository {
  PreferencesLoomRepository({
    required this.preferences,
    required this.fallback,
  });

  final Future<SharedPreferences> Function() preferences;
  final LoomRepository fallback;
  static const key = 'loommate.local.v1';

  @override
  Future<RecordData> load() async {
    final stored = (await preferences()).getString(key);
    if (stored == null) return fallback.load();
    final snapshot = jsonDecode(stored) as RecordData;
    // Earlier snapshots associated the local profile with An independently of its display name.
    snapshot.putIfAbsent('memberName', () => 'An');
    return snapshot;
  }

  @override
  Future<void> save(RecordData snapshot) async {
    if (!await (await preferences()).setString(key, jsonEncode(snapshot))) {
      throw const FormatException('Không thể lưu trên thiết bị. Hãy thử lại.');
    }
  }

  @override
  RecordData? invitationFor(String groupId) => fallback.invitationFor(groupId);

  @override
  String sampleQrCode({required bool joinGroup}) =>
      fallback.sampleQrCode(joinGroup: joinGroup);
}
