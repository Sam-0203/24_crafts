import 'dart:async';

import 'package:casting/pages/apiservice/apiservices_artist.dart';
import 'package:casting/pages/apiservice/apiservices_org.dart';
import 'package:casting/pages/artistscreens/add_details_artist.dart';
import 'package:casting/pages/artistscreens/home_screen.dart';
import 'package:casting/pages/errorhanling/InternetService.dart';
import 'package:casting/pages/organization/add_details_org.dart';
import 'package:casting/pages/organization/home_screen_org.dart';
import 'package:casting/pages/user_selection_screen.dart';
import 'package:casting/utils/onboarding_page.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';


// class SplashScreen extends StatefulWidget {
//   @override
//   _SplashScreenState createState() => _SplashScreenState();
// }

// class _SplashScreenState extends State<SplashScreen> {
//   @override
//   void initState() {
//     super.initState();
//     _initApp();
//     Timer(const Duration(seconds: 3), () {
//       checkToken();
//     });
//   }

//   Future<void> _initApp() async {
//   // Orientation
//   await SystemChrome.setPreferredOrientations([
//     DeviceOrientation.portraitUp,
//     DeviceOrientation.portraitDown,
//   ]);

//   // Edge-to-edge
//   SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

//   // Status bar
//   SystemChrome.setSystemUIOverlayStyle(
//     const SystemUiOverlayStyle(
//       statusBarColor: Colors.transparent,
//       statusBarIconBrightness: Brightness.light,
//       statusBarBrightness: Brightness.dark,
//     ),
//   );

//   // Internet service
//   InternetService().initialize();
// }

//   void checkToken() async {
//     try {
//       // 🔹 NEW: onboarding check (added on top)
//       final onboardingDone =
//           await StorageUtil.getBool('onboarding_done') ?? false;

//       if (!onboardingDone) {
//         Navigator.pushReplacement(
//           context,
//           MaterialPageRoute(builder: (_) => const OnboardingPage()),
//         );
//         return; 
//       }

//       // 🔹 EXISTING LOGIC (UNCHANGED)
//       final artistToken = await StorageUtil.getToken('artist');
//       final organizationToken = await StorageUtil.getToken('organization');

//       print('Artist Token: $artistToken');
//       print('Organization Token: $organizationToken');

//       if (artistToken == null || artistToken.isEmpty) {
//         if (organizationToken == null || organizationToken.isEmpty) {
//           // Both tokens missing → go to user selection
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(builder: (_) => const UserSelctionScreen()),
//           );
//         } else {
//           checkRegistrationStatus(organizationToken, isArtist: false);
//         }
//       } else {
//         checkRegistrationStatus(artistToken, isArtist: true);
//       }
//     } catch (e) {
//       print('Error checking token: $e');
//     }
//   }

//   Future<void> checkRegistrationStatus(String token,
//       {required bool isArtist}) async {
//     try {
//       if (isArtist == true) {
//         final profileData =
//             await ApiServicesArtist().getProfile("Token $token");

//         print('Artist registration status: ${profileData.isRegistered}');

//         if (profileData.isRegistered == true) {
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(builder: (_) => HomeScreen()),
//           );
//         } else {
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(builder: (_) => const AddDetailsArtist()),
//           );
//         }
//       } else {
//         final profileOrgData =
//             await ApiServiceOrg().getOrgProfile("Token $token");

//         print(
//             'Organization registration status: ${profileOrgData.data.isRegistered}');

//         if (profileOrgData.data.isRegistered == true) {
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(builder: (_) => HomeScreenOrg()),
//           );
//         } else {
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(builder: (_) => AddDetailsOrg()),
//           );
//         }
//       }
//     } catch (e) {
//       print('Failed to fetch profile data: $e');
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Failed to fetch profile data. Please try again.'),
//           backgroundColor: Colors.red,
//         ),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Center(
//         child: SvgPicture.asset('assets/images/artist.svg'),
//       ),
//     );
//   }
// }



// class SplashScreen extends StatefulWidget {
//   @override
//   _SplashScreenState createState() => _SplashScreenState();
// }

// class _SplashScreenState extends State<SplashScreen> {
//   @override
//   void initState() {
//     super.initState();
//     // Check token when splash screen is displayed
//     Timer(Duration(seconds: 3), () {
//       checkToken();
//     });
//   }

//   void checkToken() async {
//     try {
//       final artistToken = await StorageUtil.getToken('artist');
//       final organizationToken = await StorageUtil.getToken('organization');

//       print('Artist Token: $artistToken');
//       print('Organization Token: $organizationToken');

//       if ((artistToken == null || artistToken.isEmpty) &&
//           (organizationToken == null || organizationToken.isEmpty)) {
//         // Both tokens missing → navigate to OnboardingPage
//         navigateToOnboarding();
//         return;
//       }

//       if (artistToken != null && artistToken.isNotEmpty) {
//         await checkRegistrationStatus(artistToken, isArtist: true);
//       } else if (organizationToken != null && organizationToken.isNotEmpty) {
//         await checkRegistrationStatus(organizationToken, isArtist: false);
//       }
//     } catch (e) {
//       print('Error checking token: $e');
//       // On error, fallback to OnboardingPage
//       // navigateToOnboarding();
//     }
//   }

//   Future<void> checkRegistrationStatus(String token,
//       {required bool isArtist}) async {
//     try {
//       if (isArtist) {
//         final profileData =
//             await ApiServicesArtist().getProfile("Token $token");

//         print('Artist registration status: ${profileData.isRegistered}');

//         if (profileData.isRegistered == true) {
//           // Navigate to home screen if registered
//           navigateToScreen(HomeScreen());
//         } else {
//           // Navigate to add details screen if not registered
//           navigateToScreen(const AddDetailsArtist());
//         }
//       } else {
//         final profileOrgData =
//             await ApiServiceOrg().getOrgProfile("Token $token");
//         print('Organization profile data: $profileOrgData');
//         print(
//             'Organization registration status: ${profileOrgData.data.isRegistered}');

//         if (profileOrgData.data.isRegistered == true) {
//           // Navigate to home screen if registered
//           navigateToScreen(HomeScreenOrg());
//         } else {
//           // Navigate to add details screen if not registered
//           navigateToScreen(AddDetailsOrg());
//         }
//       }
//     } catch (e) {
//       print('Failed to fetch profile data: $e');
//       // Fallback to OnboardingPage on API failure
//       navigateToOnboarding();
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Failed to fetch profile data. Please try again.'),
//           backgroundColor: Colors.red,
//         ),
//       );
//     }
//   }

//   void navigateToOnboarding() {
//     Navigator.pushReplacement(
//       context,
//       MaterialPageRoute(builder: (context) => const OnboardingPage()),
//     );
//   }

//   void navigateToScreen(Widget screen) {
//     Navigator.pushReplacement(
//       context,
//       MaterialPageRoute(builder: (context) => screen),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Center(
//         child: SvgPicture.asset('assets/images/artist.svg'),
//       ),
//     );
//   }
// }


// class SplashScreen extends StatefulWidget {
//   @override
//   _SplashScreenState createState() => _SplashScreenState();
// }

// class _SplashScreenState extends State<SplashScreen> {
//  @override
//   void initState() {
//     super.initState();
//     // Check token when splash screen is displayed
//     Timer(Duration(seconds: 3), () {
//       checkToken();
//     });
//   }

//   void checkToken() async {
//     try {
//       final artistToken = await StorageUtil.getToken('artist');
//       final organizationToken = await StorageUtil.getToken('organization');

//       print('Artist Token: $artistToken');
//       print('Organization Token: $organizationToken');
//       if (artistToken == null || artistToken.isEmpty) {
//         if (organizationToken == null || organizationToken.isEmpty) {
//           // Both tokens are missing, handle appropriately
//         } else {
//           checkRegistrationStatus(organizationToken, isArtist: false);
//         }
//       } else {
//         checkRegistrationStatus(artistToken, isArtist: true);
//       }
//     } catch (e) {
//       print('Error checking token: $e');
//       // Optionally show an error message to the user
//     }
//   }

//   Future<void> checkRegistrationStatus(String token,
//       {required bool isArtist}) async {
//     try {
//       if (isArtist == true) {
//         final profileData =
//             await ApiServicesArtist().getProfile("Token $token");

//         print('Artist registration status: ${profileData.isRegistered}');

//         if (profileData.isRegistered == true) {
//           // Navigate to home screen if registered
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(builder: (context) => HomeScreen()),
//           );
//         } else {
//           // Navigate to add details screen if not registered
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(builder: (context) => const AddDetailsArtist()),
//           );
//         }
//       } else {
//         final profileOrgData =
//             await ApiServiceOrg().getOrgProfile("Token $token");
//         print('Organization profile data: $profileOrgData');
//         // if (profileOrgData.data != null) {
//         print(
//             'Organization registration status: ${profileOrgData.data.isRegistered}');

//         if (profileOrgData.data.isRegistered == true) {
//           // Navigate to home screen if registered
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(builder: (context) => HomeScreenOrg()),
//           );
//         } else {
//           // Navigate to add details screen if not registered
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(builder: (context) => AddDetailsOrg()),
//           );
//         }
//       }
//     } catch (e) {
//       print('Failed to fetch profile data: $e');
//       // Optionally show an error message to the user
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Failed to fetch profile data. Please try again.'),
//           backgroundColor: Colors.red,
//         ),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Center(
//         child:
//             SvgPicture.asset('assets/images/artist.svg'), // Your splash image
//       ),
//     );
//   }
// }
