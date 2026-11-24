import 'package:material_ui/material_ui.dart';

import 'app_routes.dart';

abstract final class AppNavigation {
  static Future<Object?> push(BuildContext context, String routeName) {
    return Navigator.of(context).pushNamed<Object?>(routeName);
  }

  static Future<Object?> replace(BuildContext context, String routeName) {
    return Navigator.of(context)
        .pushReplacementNamed<Object?, Object?>(routeName);
  }

  static void back(BuildContext context) {
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  static void resetToIdle(BuildContext context) {
    Navigator.of(context)
        .pushNamedAndRemoveUntil(AppRoutes.idle, (route) => false);
  }
}
