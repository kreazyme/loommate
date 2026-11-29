import 'package:example_template/common/screen.dart';
import 'dart:convert';
import 'package:example_template/common/widgets/qr_image.dart';

extension AgendaRecordDetail on ScreenState {
  Widget recordDetail(RecordData? o, String collection) {
    if (o == null) return missing();
    final event = collection == 'events', task = collection == 'tasks';
    final label = event
        ? 'Xóa lịch'
        : task
        ? 'Xóa việc'
        : 'Xóa khỏi ví';
    return layout(
      o['name'],
      [
        if (event) ...[
          tile(
            niceDate(
              query['date'] != null &&
                      occurs(
                        o,
                        DateTime.tryParse(query['date'] ?? '') ??
                            DateTime(1900),
                      )
                  ? query['date']!
                  : o['date'],
            ),
            o['time'],
            Icons.schedule,
            null,
          ),
          tile(
            o['place'] == '' ? 'Chưa chọn địa điểm' : o['place'],
            o['repeat'],
            Icons.place_outlined,
            null,
          ),
          tile(o['remind'], 'Nhắc lịch', Icons.notifications_none, null),
        ] else if (task) ...[
          tile(o['who'], 'Người phụ trách', Icons.person_outline, null),
          tile(niceDate(o['date']), 'Hạn hoàn thành', Icons.event, null),
          empty(o['done'] == true ? 'Đã xong' : 'Cần làm'),
        ] else ...[
          card(
            SelectableText(
              o['value'],
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
            ),
          ),
          if (o['image'] != null)
            Image.memory(
              base64Decode(o['image']),
              semanticLabel: 'Ảnh vé hoặc mã đã lưu',
            ),
          if (o['kind'] == 'Mã QR' && o['value'].toString().length < 1200)
            qrImage(o['value']),
        ],
        if ((o['note'] ?? '') != '') empty(o['note']),
        if (editable) ...[
          if (task)
            btn(
              o['done'] == true ? 'Mở lại việc' : 'Đánh dấu đã xong',
              () => editGroup(
                (g) =>
                    rows(g, 'tasks').firstWhere((t) => t['id'] == id)['done'] =
                        o['done'] != true,
                stay: true,
              ),
            ),
          btn(
            event
                ? 'Sửa lịch'
                : task
                ? 'Sửa việc'
                : 'Sửa',
            () => open(path('${page}Form', id)),
            primary: false,
          ),
          TextButton(
            onPressed: () => removeItem(
              collection,
              label,
              event ? 'Hoạt động và tất cả các lần lặp sẽ được gỡ.' : o['name'],
            ),
            child: Text(label, style: const TextStyle(color: loss)),
          ),
        ],
      ],
      caption: event
          ? 'Lịch nhóm'
          : task
          ? 'Checklist'
          : o['kind'],
    );
  }
}
