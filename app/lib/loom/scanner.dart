part of 'application.dart';

const invitePrefix = 'loommate:join:';
const sampleId = 'bien-cuoi-tuan';
Widget qrImage(String value) => Center(
  child: QrImageView(
    data: value,
    size: 220,
    backgroundColor: Colors.white,
    padding: const EdgeInsets.all(16),
    semanticsLabel: 'Mã QR',
  ),
);

extension _ScanScreens on _ScreenState {
  RecordData? invited(String key) {
    final found = rows(db, 'groups').where((g) => g['id'] == key).firstOrNull;
    if (found != null) {
      return found['invite'] == true &&
              found['locked'] != true &&
              found['archived'] != true
          ? found
          : null;
    }
    if (key != sampleId) return null;
    return newGroup('Đi biển cuối tuần', 'VND')..addAll({
      'id': sampleId,
      'type': 'Du lịch',
      'members': [
        {'name': 'Bình', 'active': true},
        {'name': 'An', 'active': true},
      ],
    });
  }

  void scanned(String value) {
    if (!mounted) return;
    change(() {
      draft['camera'] = false;
      error = '';
    });
    if (value.startsWith(invitePrefix)) {
      final key = value.substring(invitePrefix.length);
      if (invited(key) == null) {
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

  Widget scanScreen() {
    if (page == 'join') {
      final key = query['group'] ?? '', g = invited(key);
      if (g == null) return missing();
      final existing = rows(db, 'groups').any((g) => g['id'] == key);
      return layout(g['name'], [
        empty(g['type']),
        btn(
          existing ? 'Mở nhóm của bạn' : 'Xác nhận tham gia',
          () => save((d) {
            if (!existing) rows(d, 'groups').add(g);
          }, go: '/g/$key/hub'),
        ),
      ], caption: 'Lời mời tham gia');
    }
    if (page == 'share') {
      final value = '$invitePrefix$gid', enabled = invited(gid) != null;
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
            () =>
                editGroup((g) => g['invite'] = g['invite'] != true, stay: true),
            primary: false,
          ),
      ], caption: group['name']);
    }
    if (gid.isNotEmpty && !editable) return missing();
    final join = gid.isEmpty;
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
        onPressed: () => scanned(join ? '$invitePrefix$sampleId' : 'DL-3028'),
        child: const Text('Thử quét QR mẫu'),
      ),
    ], caption: join ? 'Lời mời nhóm' : group['name']);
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
