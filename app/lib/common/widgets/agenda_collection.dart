import 'package:example_template/common/screen.dart';

extension AgendaCollection on ScreenState {
  Widget collectionView(List<RecordData> items, {required bool tasks}) {
    return layout(tasks ? 'Checklist' : 'Ví nhóm', [
      if (tasks)
        section(
          '${items.where((t) => t['done'] == true).length}/${items.length} việc đã xong',
        ),
      if (editable) ...[
        if (!tasks)
          btn('Quét QR', () => open(path('scan')), icon: Icons.qr_code_scanner),
        btn(
          tasks ? 'Thêm việc' : 'Lưu thủ công',
          () => open(path(tasks ? 'taskForm' : 'passForm')),
          icon: Icons.add,
          primary: tasks,
        ),
      ],
      for (final o in items)
        tile(
          o['name'],
          tasks ? '${o['who']} · ${niceDate(o['date'])}' : o['kind'],
          tasks ? Icons.checklist : Icons.confirmation_number_outlined,
          () => open(path(tasks ? 'task' : 'pass', o['id'])),
          end: tasks ? (o['done'] == true ? 'Đã xong' : 'Cần làm') : '',
        ),
      if (items.isEmpty)
        empty(
          tasks ? 'Nhóm chưa có việc nào.' : 'Chưa có vé hoặc mã dùng chung.',
        ),
    ], caption: group['name']);
  }
}
