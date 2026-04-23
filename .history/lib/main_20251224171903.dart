import 'package:casting/pages/splash_screen.dart';
import 'package:casting/pages/user_selection_screen.dart';
import 'package:casting/utils/onboarding_page.dart';
import 'package:casting/utils/storageUtil.dart';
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