import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:casting/pages/splash/splash_screen.dart';
import 'package:casting/pages/splash/user_selection_screen.dart';
import 'package:casting/pages/splash/onboarding_page.dart';
import 'package:casting/service/errorhanling/connectivity_baseWidget.dart';
import 'package:casting/utils/global_keyboard_done_overlay.dart';
import 'package:casting/utils/safe_area_preference.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ NORMAL system UI (NO edge-to-edge anywhere)
  SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.manual,
    overlays: SystemUiOverlay.values,
  );

  // ✅ Global translucent status bar
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.black54, // opacity background
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  Widget _wrapWithSafeArea(Widget child) {
    if (child is SafeAreaPreference) {
      return SafeArea(
        top: child.safeAreaTop,
        bottom: child.safeAreaBottom,
        child: child,
      );
    }
    return child;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        pageTransitionsTheme: const PageTransitionsTheme(
          builders: <TargetPlatform, PageTransitionsBuilder>{
            TargetPlatform.iOS: FadeUpwardsPageTransitionsBuilder(),
            TargetPlatform.macOS: FadeUpwardsPageTransitionsBuilder(),
          },
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => _wrapWithSafeArea(const SplashScreen()),
        '/onboarding': (context) => _wrapWithSafeArea(const OnboardingPage()),
        '/user_selection': (context) => _wrapWithSafeArea(
            ConnectivityBaseWidget(child: const UserSelctionScreen())),
      },
      builder: (context, child) {
        return GlobalKeyboardDoneOverlay(
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
