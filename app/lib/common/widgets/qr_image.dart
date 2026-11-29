import 'package:example_template/common/screen.dart';
import 'package:qr_flutter/qr_flutter.dart';

Widget qrImage(String value) => Center(
  child: QrImageView(
    data: value,
    size: 220,
    backgroundColor: Colors.white,
    padding: const EdgeInsets.all(16),
    semanticsLabel: 'Mã QR',
  ),
);
