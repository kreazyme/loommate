import 'package:example_template/common/screen.dart';

extension FinanceSummary on ScreenState {
  Widget summary(String label, String value, String sub) => card(
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: muted)),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w600,
            letterSpacing: -1,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
        Text(sub, style: const TextStyle(fontSize: 12, color: muted)),
      ],
    ),
    color: const Color(0xffe6def6),
  );
}
