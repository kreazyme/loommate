import 'dart:convert';

import 'package:flutter/services.dart';

import '../group.dart';
import '../group_invite.dart';
import '../record_data.dart';
import 'loom_repository.dart';

class DemoLoomRepository implements LoomRepository {
  DemoLoomRepository({RecordData? seed, DateTime Function()? clock})
    : _snapshot = seed == null ? null : clone(seed),
      _clock = clock ?? DateTime.now;

  final DateTime Function() _clock;
  RecordData? _snapshot;
  static const _sampleGroupId = 'bien-cuoi-tuan';

  @override
  Future<RecordData> load() async {
    final cached = _snapshot;
    if (cached != null) return clone(cached);
    final data =
        jsonDecode(await rootBundle.loadString('assets/demo/groups.json'))
            as RecordData;
    final anchor = DateTime(2026, 12, 1);
    final now = _clock();
    for (final group in rows(data, 'groups')) {
      for (final tx in rows(group, 'tx')) {
        tx['date'] = day(now);
      }
      for (final item in [...rows(group, 'events'), ...rows(group, 'tasks')]) {
        final offset = DateTime.parse(item['date']).difference(anchor).inDays;
        item['date'] = day(DateTime(now.year, now.month, now.day + offset));
      }
    }
    _snapshot = data;
    return clone(data);
  }

  @override
  Future<void> save(RecordData snapshot) async {
    _snapshot = clone(snapshot);
  }

  @override
  String sampleQrCode({required bool joinGroup}) =>
      joinGroup ? '$invitePrefix$_sampleGroupId' : 'DL-3028';

  @override
  RecordData? invitationFor(String key) {
    if (key != _sampleGroupId) return null;
    return newGroup('Đi biển cuối tuần', 'VND', memberName: 'Bình')..addAll({
      'id': _sampleGroupId,
      'type': 'Du lịch',
      'members': [
        {'name': 'Bình', 'active': true},
        {'name': 'An', 'active': true},
      ],
    });
  }
}
