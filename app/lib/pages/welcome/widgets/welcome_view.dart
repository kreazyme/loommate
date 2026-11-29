import 'package:example_template/common/screen.dart';

class WelcomeView extends StatelessWidget {
  const WelcomeView({super.key, required this.onStart});
  final VoidCallback onStart;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xfff1e4e2), Color(0xfff3f8f7), Color(0xffc8cef5)],
        ),
      ),
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 16, 22, 24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: (box.maxHeight - 40).clamp(0, double.infinity),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const LoomBrand(),
                      SizedBox(
                        height: (box.maxHeight * .46).clamp(160, 360),
                        child: const Center(
                          child: AspectRatio(
                            aspectRatio: 1.24,
                            child: CustomPaint(painter: _WelcomePainter()),
                          ),
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Text(
                            'Chia tiền và lên lịch cùng nhóm.',
                            style: TextStyle(
                              fontSize: 36,
                              height: 1.12,
                              letterSpacing: -1.6,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 24),
                          FilledButton(
                            onPressed: onStart,
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text('Bắt đầu'),
                                SizedBox(width: 8),
                                Icon(Icons.arrow_forward, size: 18),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _WelcomePainter extends CustomPainter {
  const _WelcomePainter();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 320, size.height / 258);
    // Layer the three shared tools around the intertwined Loommate mark.
    final wash = Paint()
      ..color = const Color(0x447151bf)
      ..style = PaintingStyle.stroke
      ..strokeWidth = .7;
    for (final inset in [0.0, 14.0, 28.0]) {
      canvas.drawOval(
        Rect.fromLTWH(12 + inset, 22 + inset, 296 - 2 * inset, 212 - 2 * inset),
        wash,
      );
    }
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 21;
    canvas.save();
    canvas.translate(160, 129);
    canvas.rotate(-.55);
    for (final (x, y, color) in [
      (-30.0, -14.0, const Color(0xff7151bf)),
      (30.0, 14.0, const Color(0xff509080)),
    ]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(center: Offset(x, y), width: 72, height: 112),
          const Radius.circular(38),
        ),
        ring..color = color,
      );
    }
    canvas.restore();
    for (final (x, y, icon, color) in [
      (54.0, 56.0, Icons.calendar_month_outlined, purple),
      (
        269.0,
        107.0,
        Icons.account_balance_wallet_outlined,
        const Color(0xff487f70),
      ),
      (86.0, 212.0, Icons.checklist_rounded, const Color(0xff68569c)),
    ]) {
      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(x, y), width: 44, height: 44),
        const Radius.circular(12),
      );
      canvas.drawRRect(rect, Paint()..color = const Color(0xfffafaf9));
      canvas.drawRRect(
        rect,
        Paint()
          ..color = line
          ..style = PaintingStyle.stroke,
      );
      final text = TextPainter(
        text: TextSpan(
          text: String.fromCharCode(icon.codePoint),
          style: TextStyle(
            fontFamily: icon.fontFamily,
            package: icon.fontPackage,
            fontSize: 23,
            color: color,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      text.paint(canvas, Offset(x - text.width / 2, y - text.height / 2));
      text.dispose();
    }
  }

  @override
  bool shouldRepaint(_WelcomePainter old) => false;
}
