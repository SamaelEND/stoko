import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toastification/toastification.dart';

import 'core/di/injection.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'core/utils/extensions/notification_utils.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _configureMobileOrientation();
  final preferences = await SharedPreferences.getInstance();
  await configureDependencies(preferences: preferences);
  runApp(const StokoApp());
}

/// Fija orientación vertical solo en teléfonos (`shortestSide < 600 dp`)
/// para evitar layouts horizontales incómodos en POS, dejando rotación libre en tablets.
Future<void> _configureMobileOrientation() async {
  final isMobilePlatform =
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;
  if (!isMobilePlatform) return;

  final shortestSide = _readLogicalShortestSide();
  if (shortestSide == null) {
    // En Android, `physicalSize` puede ser 0 antes del primer frame; reintentar tras layout.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final resolved = _readLogicalShortestSide();
      if (resolved != null) {
        _applyOrientationPolicy(resolved);
      }
    });
    return;
  }
  await _applyOrientationPolicy(shortestSide);
}

double? _readLogicalShortestSide() {
  final views = PlatformDispatcher.instance.views;
  if (views.isEmpty) return null;
  final view = views.first;
  final display = view.display;
  if (display.size.shortestSide > 0 && display.devicePixelRatio > 0) {
    return display.size.shortestSide / display.devicePixelRatio;
  }
  if (view.physicalSize.shortestSide > 0 && view.devicePixelRatio > 0) {
    return view.physicalSize.shortestSide / view.devicePixelRatio;
  }
  return null;
}

Future<void> _applyOrientationPolicy(double shortestSide) {
  if (shortestSide < 600) {
    return SystemChrome.setPreferredOrientations(const [
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }
  return SystemChrome.setPreferredOrientations(const []);
}

/// Raíz de la aplicación Stoko con Material 3, `go_router` y escalado hasta 200%.
class StokoApp extends StatefulWidget {
  const StokoApp({super.key, this.router});

  /// Permite inyectar un [GoRouter] en pruebas de widgets.
  final GoRouter? router;

  @override
  State<StokoApp> createState() => _StokoAppState();
}

class _StokoAppState extends State<StokoApp> {
  late final GoRouter _router = widget.router ?? buildAppRouter();

  @override
  void dispose() {
    if (widget.router == null) {
      _router.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: appThemeMode,
      builder: (context, themeMode, _) {
        return ToastificationWrapper(
          config: stokoToastificationConfig,
          child: MaterialApp.router(
            title: 'Stoko',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeMode,
            routerConfig: _router,
            builder: (context, child) => MediaQuery.withClampedTextScaling(
              maxScaleFactor: 2.0,
              child: child ?? const SizedBox.shrink(),
            ),
          ),
        );
      },
    );
  }
}
