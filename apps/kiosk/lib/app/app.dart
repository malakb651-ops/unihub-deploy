import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import 'navigation/app_router.dart';
import 'navigation/app_routes.dart';

class UniHubKioskApp extends StatelessWidget {
  const UniHubKioskApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UniHub Kiosk',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: AppRoutes.idle,
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}
