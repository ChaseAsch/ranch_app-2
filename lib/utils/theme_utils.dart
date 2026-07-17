import 'package:flutter/material.dart';
import '../theme.dart';

/// Legacy-safe theme utilities.
/// These forward to RanchTheme to ensure consistent styling.
class ThemeUtils {
  static Color get primary => RanchTheme.saddleBrown;
  static Color get secondary => RanchTheme.saddleBrownLight;
  static Color get light => RanchTheme.saddleBrownDark;
  static Color get background => RanchTheme.background;
}