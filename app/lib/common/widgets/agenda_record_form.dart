import 'package:example_template/common/screen.dart';
import 'dart:convert';
import 'package:image_picker/image_picker.dart';

const repeats = ['Không lặp', 'Hằng ngày', 'Hằng tuần', 'Hằng tháng'];
const reminders = [
  'Không nhắc',
  'Trước 15 phút',
  'Trước 30 phút',
  'Trước 1 giờ',
  'Trước 1 ngày',
];
const passKinds = ['Mã đặt chỗ', 'Mã phòng', 'Mã QR', 'Khác'];

extension AgendaRecordForm on ScreenState {
  Widget itemForm(
    String collection,
    RecordData Function(RecordData?, RecordData) buildRecord,
  ) {
    if (!editable) return missing();
    final o = id.isEmpty ? null : item(collection);
    if (id.isNotEmpty && o == null) return missing();
    final event = collection == 'events', task = collection == 'tasks';
    final title = event
        ? (o == null ? 'Thêm lịch' : 'Sửa hoạt động')
        : task
        ? (o == null ? 'Thêm việc' : 'Sửa việc')
        : (o == null ? 'Lưu mã hoặc vé' : 'Chỉnh sửa');
    final names = {
      ...active,
      if (o?['who'] != null) o?['who'] as String,
    }.toList();
    return layout(title, [
      field('name', event ? 'Tên hoạt động' : 'Tên', initial: o?['name'] ?? ''),
      if (event || task) ...[
        if (task) pick('who', 'Giao cho', names, initial: o?['who']),
        dateField(
          'date',
          event ? 'Ngày' : 'Hạn hoàn thành',
          o?['date'] ?? query['date'] ?? today(),
        ),
        if (event) ...[
          tile(
            'Giờ',
            val('time', o?['time'] ?? '09:00'),
            Icons.schedule,
            () async {
              final parts = str('time').split(':');
              final t = await showTimePicker(
                context: context,
                initialTime: TimeOfDay(
                  hour: int.parse(parts[0]),
                  minute: int.parse(parts[1]),
                ),
              );
              if (t != null && mounted) {
                select(
                  'time',
                  '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}',
                );
              }
            },
          ),
          field(
            'place',
            'Địa điểm',
            required: false,
            initial: o?['place'] ?? '',
          ),
          pick('repeat', 'Lặp lại', repeats, initial: o?['repeat']),
          pick(
            'remind',
            'Nhắc lịch',
            reminders,
            initial: o?['remind'] ?? reminders[2],
          ),
        ],
      ] else ...[
        pick(
          'kind',
          'Loại',
          passKinds,
          initial:
              o?['kind'] ??
              (query.containsKey('value') ? 'Mã QR' : passKinds.first),
        ),
        field(
          'value',
          'Mã hoặc nội dung',
          required: false,
          initial: o?['value'] ?? query['value'] ?? '',
        ),
        if (val('image', o?['image']) != null)
          Image.memory(base64Decode(draft['image']), height: 140),
        btn(
          'Chọn ảnh vé hoặc mã',
          attachPhoto,
          primary: false,
          icon: Icons.photo_outlined,
        ),
      ],
      if (!task)
        field(
          'note',
          'Ghi chú',
          lines: 3,
          required: false,
          initial: o?['note'] ?? '',
        ),
      btn(
        event
            ? 'Lưu lịch'
            : task
            ? 'Lưu việc'
            : 'Lưu vào ví',
        () => saveRecord(
          collection,
          event
              ? 'schedule'
              : task
              ? 'task'
              : 'wallet',
          event
              ? 'event'
              : task
              ? 'task'
              : 'pass',
          () => buildRecord(o, draft),
        ),
      ),
    ], caption: group['name']);
  }

  Future<void> attachPhoto() async {
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1400,
        maxHeight: 1400,
        imageQuality: 80,
      );
      if (file == null) return;
      if (await file.length() > 500000) {
        throw const FormatException('Chọn ảnh nhỏ hơn 500 KB.');
      }
      final bytes = await file.readAsBytes();
      if (mounted) select('image', base64Encode(bytes));
    } catch (e) {
      if (mounted) {
        message(
          e is FormatException
              ? e.message
              : 'Không thể mở ảnh. Vui lòng chọn lại.',
        );
      }
    }
  }
}
