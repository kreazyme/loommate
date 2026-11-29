import 'package:example_template/common/screen.dart';
import 'package:example_template/common/widgets/qr_image.dart';
import 'dart:ui' as ui;
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'share_provider.dart';

class SharePage extends ScreenPage {
  const SharePage({
    super.key,
    required super.dataProvider,
    required super.route,
  });
  @override
  State<ScreenPage> createState() => _ShareState();
}

class _ShareState extends ScreenState {
  @override
  Widget buildPage() {
    final value = inviteCode(gid),
        enabled = widget.dataProvider.invitedGroup(gid) != null;
    return layout('QR mời vào nhóm', [
      if (enabled) ...[
        card(qrImage(value)),
        btn('Chia sẻ ảnh QR', () async {
          try {
            final recorder = ui.PictureRecorder();
            final canvas = Canvas(recorder)
              ..drawColor(Colors.white, BlendMode.src)
              ..translate(32, 32);
            QrPainter(
              data: value,
              version: QrVersions.auto,
              gapless: true,
            ).paint(canvas, const Size.square(416));
            final picture = recorder.endRecording();
            final image = await picture.toImage(480, 480);
            final bytes = await image.toByteData(
              format: ui.ImageByteFormat.png,
            );
            picture.dispose();
            image.dispose();
            if (bytes == null || !mounted) return;
            final box = context.findRenderObject() as RenderBox?;
            await SharePlus.instance.share(
              ShareParams(
                files: [
                  XFile.fromData(
                    bytes.buffer.asUint8List(),
                    mimeType: 'image/png',
                  ),
                ],
                fileNameOverrides: ['loommate-qr.png'],
                sharePositionOrigin: box == null
                    ? null
                    : box.localToGlobal(Offset.zero) & box.size,
              ),
            );
          } catch (_) {
            if (mounted) message('Không thể chia sẻ ảnh QR.');
          }
        }, icon: Icons.ios_share),
      ] else
        empty('Nhóm đang ngừng nhận thành viên.'),
      if (editable)
        btn(
          enabled ? 'Tắt QR mời' : 'Bật QR mời',
          () => editGroup((g) => g['invite'] = g['invite'] != true, stay: true),
          primary: false,
        ),
    ], caption: group['name']);
  }
}
