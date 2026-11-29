import 'package:example_template/common/screen.dart';

class StopMap extends StatelessWidget {
  const StopMap({super.key, required this.stops, required this.onTap});
  final List<RecordData> stops;
  final ValueChanged<int> onTap;
  @override
  Widget build(BuildContext context) {
    final count = stops.length;
    return SizedBox(
      height: 156,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Container(
          width: (count * 76.0 + 36).clamp(280, double.infinity),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: const Color(0xffe6eee8),
            borderRadius: BorderRadius.circular(10),
          ),
          child: LayoutBuilder(
            builder: (c, box) {
              final points = [
                for (var i = 0; i < count; i++)
                  Offset((i + .5) * box.maxWidth / count, i.isEven ? 92 : 56),
              ];
              return Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(painter: _RouteDrawing(points)),
                  ),
                  for (var i = 0; i < count; i++)
                    Positioned(
                      left: points[i].dx - 22,
                      top: points[i].dy - 22,
                      width: 44,
                      height: 44,
                      child: Tooltip(
                        message: stops[i]['name'],
                        child: IconButton.filled(
                          onPressed: () => onTap(i),
                          icon: Text(
                            '${i + 1}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _RouteDrawing extends CustomPainter {
  const _RouteDrawing(this.points);
  final List<Offset> points;
  @override
  void paint(Canvas canvas, Size size) {
    final road = Paint()
      ..color = Colors.white
      ..strokeWidth = 7;
    for (double x = -80; x < size.width + 80; x += 64) {
      canvas.drawLine(Offset(x, 0), Offset(x + 72, size.height), road);
    }
    for (double y = 16; y < size.height; y += 52) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y - 32), road);
    }
    final route = Paint()
      ..color = purple.withValues(alpha: .6)
      ..strokeWidth = 2;
    for (var i = 1; i < points.length; i++) {
      canvas.drawLine(points[i - 1], points[i], route);
    }
  }

  @override
  bool shouldRepaint(_RouteDrawing old) =>
      old.points.length != points.length ||
      old.points.firstOrNull != points.firstOrNull;
}
