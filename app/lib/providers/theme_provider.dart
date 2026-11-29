import 'package:example_template/common/theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod/legacy.dart';

final themeProvider = StateProvider<ThemeData>((ref) => AppTheme.lightTheme);
