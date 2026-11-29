import 'package:example_template/common/screen.dart';
import 'package:example_template/pages/groups/widgets/group_card.dart';
import 'groups_provider.dart';

class GroupsPage extends ScreenPage {
  const GroupsPage({
    super.key,
    required super.dataProvider,
    required super.route,
  });
  @override
  State<ScreenPage> createState() => _GroupsState();
}

class _GroupsState extends ScreenState {
  @override
  Widget buildPage() {
    final archived = val('archived', query['archived'] == 'true') == true;
    final groups = visibleGroups(db, archived);
    return layout(
      'Nhóm của bạn',
      [
        segments(
          ['Đang hoạt động', 'Đã lưu trữ'],
          archived ? 'Đã lưu trữ' : 'Đang hoạt động',
          (s) => select('archived', s == 'Đã lưu trữ'),
        ),
        for (final g in groups)
          GroupCard(group: g, onTap: () => open('/g/${g['id']}/hub')),
        if (groups.isEmpty)
          empty(
            archived ? 'Chưa có nhóm lưu trữ.' : 'Chưa có nhóm đang hoạt động.',
          ),
        if (!archived) ...[
          btn('Tạo nhóm', () => open('/groupForm'), icon: Icons.add),
          btn(
            'Quét QR tham gia',
            () => open('/scan'),
            primary: false,
            icon: Icons.qr_code_scanner,
          ),
        ],
      ],
      caption: db['profile']['name'],
      navigation: true,
    );
  }
}
