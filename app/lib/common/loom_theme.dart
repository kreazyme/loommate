part of 'screen.dart';

const purple = Color(0xff7151bf),
    ink = Color(0xff171719),
    muted = Color(0xff595053),
    line = Color(0x19272047),
    glass = Color(0xb0ffffff),
    gain = Color(0xff21815a),
    loss = Color(0xffb34248);

ThemeData loomTheme() {
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(8),
    borderSide: const BorderSide(color: line),
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(seedColor: purple).copyWith(
      primary: purple,
      surface: Colors.white,
      onSurface: ink,
      error: loss,
    ),
    scaffoldBackgroundColor: const Color(0xfff3f8f7),
    focusColor: const Color(0x33432f85),
    textTheme: const TextTheme(
      bodyMedium: TextStyle(fontSize: 14, height: 1.45, color: ink),
      titleMedium: TextStyle(
        fontWeight: FontWeight.w600,
        fontSize: 17,
        color: ink,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: border,
      enabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: const BorderSide(color: purple, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(44, 48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(44, 48),
        backgroundColor: glass,
        side: const BorderSide(color: line),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
  );
}
