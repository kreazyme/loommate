part of 'screen.dart';

extension RecordActions on ScreenState {
  Future<void> editGroup(
    void Function(RecordData) edit, {
    bool stay = false,
    String? go,
    bool management = false,
  }) => runSave(
    () => widget.dataProvider.changeGroup(gid, edit, management: management),
    stay: stay,
    go: go,
  );
  Future<void> saveRecord(
    String collection,
    String kind,
    String detail,
    RecordData Function() make,
  ) {
    late String savedId;
    return runSave(
      () async {
        final record = make();
        savedId = record['id'];
        await widget.dataProvider.saveGroupRecord(
          gid,
          collection: collection,
          kind: kind,
          detail: detail,
          record: record,
        );
      },
      onSaved: () {
        if (id.isEmpty) {
          context.pushReplacement(path(detail, savedId));
        } else {
          back();
        }
      },
    );
  }

  Future<void> removeItem(
    String collection,
    String label,
    String explanation,
  ) async {
    if (await confirm('$label?', explanation, label) && mounted) {
      await editGroup(
        (g) => rows(g, collection).removeWhere((e) => e['id'] == id),
      );
    }
  }
}
