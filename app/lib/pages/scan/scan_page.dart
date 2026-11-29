import 'package:example_template/common/screen.dart';
import 'package:example_template/data/group_invite.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import '../../data/decode_native.dart'
    if (dart.library.js_interop) '../../data/decode_web.dart';
import 'scan_provider.dart';

class ScanPage extends ScreenPage {
  const ScanPage({
    super.key,
    required super.dataProvider,
    required super.route,
  });
  @override
  State<ScreenPage> createState() => _ScanState();
}

class _ScanState extends ScreenState {
  @override
  Widget buildPage() {
    if (gid.isNotEmpty && !editable) return missing();
    final join = isJoinScan(gid);
    return layout(join ? 'Quét QR để tham gia' : 'Quét QR vào ví', [
      empty(
        join
            ? 'Quét mã mời do nhóm chia sẻ.'
            : 'Quét QR trên vé hoặc mã đặt chỗ rồi kiểm tra nội dung trước khi lưu.',
      ),
      if (draft['camera'] == true) ...[
        SizedBox(
          height: 280,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: MobileScanner(
              onDetect: (capture) {
                final v = capture.barcodes.firstOrNull?.rawValue;
                if (v != null && draft['camera'] == true) scanned(v);
              },
              errorBuilder: (c, e) => empty(
                'Không thể mở camera. Kiểm tra quyền camera trong cài đặt hoặc chọn ảnh QR.',
              ),
            ),
          ),
        ),
        btn('Đóng camera', () => select('camera', false), primary: false),
      ] else
        btn(
          'Mở camera',
          () => select('camera', true),
          icon: Icons.camera_alt_outlined,
        ),
      btn('Chọn ảnh QR', scanPhoto, primary: false, icon: Icons.photo_outlined),
      TextButton(
        onPressed: () =>
            scanned(widget.dataProvider.sampleQrCode(joinGroup: join)),
        child: const Text('Thử quét QR mẫu'),
      ),
    ], caption: join ? 'Lời mời nhóm' : group['name']);
  }

  void scanned(String value) {
    if (!mounted) return;
    change(() {
      draft['camera'] = false;
      error = '';
    });
    if (value.startsWith(invitePrefix)) {
      final key = value.substring(invitePrefix.length);
      if (widget.dataProvider.invitedGroup(key) == null) {
        change(
          () => error =
              'Mã mời không còn hiệu lực hoặc nhóm chưa có trên thiết bị này.',
        );
        return;
      }
      open('/join?group=${Uri.encodeQueryComponent(key)}');
    } else if (gid.isNotEmpty && value.isNotEmpty) {
      open('${path('passForm')}?value=${Uri.encodeQueryComponent(value)}');
    } else {
      change(() => error = 'Đây không phải mã mời nhóm Loommate.');
    }
  }

  Future<void> scanPhoto() async {
    try {
      final file = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (file == null) return;
      final value = await decodePhoto(file.path);
      if (!mounted) return;
      if (value == null) {
        message('Không tìm thấy QR. Hãy chọn ảnh rõ hơn.');
      } else {
        scanned(value);
      }
    } catch (_) {
      if (mounted) {
        message('Không thể đọc ảnh QR. Hãy thử camera hoặc một ảnh khác.');
      }
    }
  }
}
