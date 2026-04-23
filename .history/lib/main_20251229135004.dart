import 'package:casting/pages/errorhanling/InternetService.dart';
import 'package:casting/pages/errorhanling/connectivity_baseWidget.dart';
import 'package:casting/pages/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// void main() {
// // Global status bar customization
// SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
//   SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
//     statusBarColor: Colors.black.withOpacity(0.5), // Semi-transparent black
//     statusBarIconBrightness: Brightness.light, // Light-colored icons
//     statusBarBrightness: Brightness.dark, // Dark text for status bar
//   ));

//   WidgetsFlutterBinding.ensureInitialized();
//   SystemChrome.setPreferredOrientations([
//     DeviceOrientation.portraitUp,
//     DeviceOrientation.portraitDown,
//   ]).then((_) {
//     runApp(MyApp());
//   });
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   Future<Widget> _getInitialScreen() async {
//     // Check if an artist or organization token exists
//     String? artistToken = await StorageUtil.getToken('artist');
//     String? orgToken = await StorageUtil.getToken('organization');

//     if (artistToken != null || orgToken != null) {
//       // If either token exists, navigate to UserSelectionScreen
//       return SplashScreen();
//     } else {
//       // Otherwise, navigate to OnboardingPage
//       return OnboardingPage();
//     }
//   }

//     @override
//   Widget build(BuildContext context) {
//     return FutureBuilder<Widget>(
//       future: _getInitialScreen(),
//       builder: (context, snapshot) {
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return MaterialApp(
//             debugShowCheckedModeBanner: false,
//             home: Scaffold(
//               body: Center(child: CircularProgressIndicator()),
//             ),
//           );
//         } else {
//           return MaterialApp(
//             debugShowCheckedModeBanner: false,
//             theme: ThemeData(
//               colorScheme: ColorScheme.fromSeed(
//                 seedColor: Colors.black.withOpacity(0.5),
//               ),
//               useMaterial3: true,
//               appBarTheme: const AppBarTheme(
//                 systemOverlayStyle: SystemUiOverlayStyle(
//                   statusBarIconBrightness: Brightness.light, // Light-colored icons
//                   statusBarBrightness: Brightness.dark, // Dark text for status bar
//                 ),
//               ),
//             ),
//             home: snapshot.data,
//           );
//         }
//       },
//     );
//   }
// }


// void main() async {
//   // Ensure Flutter binding is initialized first
//   WidgetsFlutterBinding.ensureInitialized();

//   // Lock orientation
//   await SystemChrome.setPreferredOrientations([
//     DeviceOrientation.portraitUp,
//     DeviceOrientation.portraitDown,
//   ]);

//   // Edge-to-edge system UI
//   SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

//   // Status bar style
//   SystemChrome.setSystemUIOverlayStyle(
//     SystemUiOverlayStyle(
//       statusBarColor: Colors.black.withOpacity(0.5),
//       statusBarIconBrightness: Brightness.light,
//       statusBarBrightness: Brightness.dark,
//     ),
//   );

//   // Run app
//   runApp(const MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'Casting App',
//       theme: ThemeData(
//         useMaterial3: true,
//         colorScheme: ColorScheme.fromSeed(
//           seedColor: Colors.black.withOpacity(0.5),
//         ),
//         appBarTheme: const AppBarTheme(
//           systemOverlayStyle: SystemUiOverlayStyle(
//             statusBarIconBrightness: Brightness.light,
//             statusBarBrightness: Brightness.dark,
//           ),
//         ),
//       ),
//       // SplashScreen will decide navigation based on token
//       home:  SplashScreen(),
//     );
//   }
// }

// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();

//   // Lock orientation
//   await SystemChrome.setPreferredOrientations([
//     DeviceOrientation.portraitUp,
//     DeviceOrientation.portraitDown,
//   ]);

//   // Edge-to-edge UI
//   SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

//   // Status bar style (do once)
//   SystemChrome.setSystemUIOverlayStyle(
//     const SystemUiOverlayStyle(
//       statusBarColor: Colors.transparent,
//       statusBarIconBrightness: Brightness.light,
//       statusBarBrightness: Brightness.dark,
//     ),
//   );

//   // 🔥 Initialize internet service ONCE
//   InternetService().initialize();

//   runApp(const MyApp());
// }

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
