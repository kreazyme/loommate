import 'package:example_template/common/screen.dart';
import 'manage_provider.dart';

class ManagePage extends ScreenPage {
  const ManagePage({
    super.key,
    required super.dataProvider,
    required super.route,
  });
  @override
  State<ScreenPage> createState() => _ManageState();
}

class _ManageState extends ScreenState {
  @override
  Widget buildPage() {
    final archived = isGroupArchived(group), locked = group['locked'] == true;
    Future<void> toggle(String key, String label, String explanation) async {
      if (await confirm('$label?', explanation, label) && mounted) {
        editGroup(
          (g) => g[key] = g[key] != true,
          management: true,
          stay: key == 'locked',
          go: key == 'archived'
              ? (archived ? path('hub') : '/groups?archived=true')
              : null,
        );
      }
    }

    return layout('Quản lý nhóm', [
      if (editable)
        tile(
          'Sửa thông tin nhóm',
          currency,
          Icons.edit_outlined,
          () => open(path('groupForm')),
        ),
      tile(
        'Thành viên',
        '${active.length} người đang tham gia',
        Icons.people_outline,
        () => open(path('members')),
      ),
      if (!archived) ...[
        tile(
          'Chia sẻ nhóm',
          group['invite'] == true ? 'Đang bật lời mời' : 'Lời mời đang tắt',
          Icons.qr_code,
          () => open(path('share')),
        ),
        tile(
          locked ? 'Mở khóa nhóm' : 'Khóa nhóm',
          locked ? 'Cho phép cập nhật trở lại' : 'Giữ lịch sử ở chế độ chỉ xem',
          Icons.lock_outline,
          () => toggle(
            'locked',
            locked ? 'Mở khóa nhóm' : 'Khóa nhóm',
            'Lịch sử, lịch và công nợ vẫn xem được.',
          ),
        ),
      ],
      tile(
        archived ? 'Khôi phục nhóm' : 'Lưu trữ nhóm',
        group['name'],
        Icons.inventory_2_outlined,
        () => toggle(
          'archived',
          archived ? 'Khôi phục nhóm' : 'Lưu trữ nhóm',
          archived
              ? 'Nhóm sẽ xuất hiện trong danh sách đang hoạt động.'
              : 'Bạn có thể khôi phục nhóm từ danh sách đã lưu trữ.',
        ),
      ),
    ], caption: group['name']);
  }
}
