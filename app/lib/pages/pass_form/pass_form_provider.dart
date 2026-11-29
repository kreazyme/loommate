import 'package:example_template/data/record_data.dart';

RecordData buildPass(RecordData? previous, RecordData draft) {
  if ((draft['value']?.toString().trim() ?? '').isEmpty &&
      draft['image'] == null) {
    throw const FormatException('Nhập mã hoặc chọn ảnh vé.');
  }
  return {
    'id': previous?['id'] ?? uid(),
    for (final key in ['name', 'kind', 'value', 'note'])
      key: draft[key]?.toString().trim() ?? '',
    'image': draft['image'],
  };
}
