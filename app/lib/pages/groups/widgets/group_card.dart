import 'package:example_template/common/screen.dart';

class GroupCard extends StatelessWidget {
  const GroupCard({super.key, required this.group, required this.onTap});
  final RecordData group;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final trip = group['type'] == 'Du lịch', home = group['type'] == 'Ở chung';
    final members = rows(
      group,
      'members',
    ).where((m) => m['active'] == true).toList();
    final tint = trip ? const Color(0xffe6e1f4) : const Color(0xffdcECE6);
    final tone = trip ? const Color(0xff63499e) : const Color(0xff3c7365);
    return Material(
      color: glass,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              ExcludeSemantics(
                child: Container(
                  width: 60,
                  height: 72,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: tint,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    trip
                        ? Icons.landscape_outlined
                        : home
                        ? Icons.apartment_rounded
                        : Icons.workspaces_outline,
                    size: 34,
                    color: tone,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      group['type'],
                      style: TextStyle(
                        fontSize: 12,
                        color: tone,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      group['name'],
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 18,
                        letterSpacing: -.35,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${members.length} thành viên · ${group['currency']}${group['locked'] == true ? ' · Đã khóa' : ''}',
                      style: const TextStyle(color: muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, size: 18, color: muted),
            ],
          ),
        ),
      ),
    );
  }
}
