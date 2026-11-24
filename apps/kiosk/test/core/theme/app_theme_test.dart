import 'package:flutter_test/flutter_test.dart';

import 'package:unihub_kiosk/core/theme/app_theme.dart';
import 'package:unihub_kiosk/core/theme/app_colors.dart';

void main() {
  group('AppTheme', () {
    test('uses Material 3 design', () {
      final theme = AppTheme.light;

      expect(theme.useMaterial3, isTrue);
    });

    test('uses centralized typography', () {
      final theme = AppTheme.light;

      expect(theme.textTheme.displayLarge?.fontSize, 36);
      expect(theme.textTheme.headlineLarge?.fontSize, 24);
      expect(theme.textTheme.titleLarge?.fontSize, 18);
      expect(theme.textTheme.bodyMedium?.fontSize, 14);
    });

    test('uses centralized application colors', () {
      final theme = AppTheme.light;

      expect(theme.colorScheme.primary, AppColors.primary);
      expect(theme.colorScheme.secondary, AppColors.secondary);
      expect(theme.colorScheme.tertiary, AppColors.accent);
    });
  });
}
