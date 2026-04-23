import 'package:casting/pages/errorhanling/InternetService.dart';
import 'package:casting/pages/errorhanling/connectivity_baseWidget.dart';
import 'package:casting/pages/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';


void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color.fromARGB(255, 253, 252, 253),
        ),
      ),
      home:  ConnectivityBaseWidget(
        child: SplashScreen(),
      ),
    );
  }
}
