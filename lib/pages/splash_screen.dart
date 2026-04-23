import 'dart:async';

import 'package:casting/pages/apiservice/apiservices_artist.dart';
import 'package:casting/pages/apiservice/apiservices_org.dart';
import 'package:casting/pages/artistscreens/add_details_artist.dart';
import 'package:casting/pages/artistscreens/home_screen.dart';
import 'package:casting/pages/errorhanling/InternetService.dart';
import 'package:casting/pages/errorhanling/connectivity_baseWidget.dart';
import 'package:casting/pages/organization/add_details_org.dart';
import 'package:casting/pages/organization/home_screen_org.dart';
import 'package:casting/pages/user_selection_screen.dart';
import 'package:casting/utils/onboarding_page.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late VideoPlayerController _videoController;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();
    _initApp();

    _videoController = VideoPlayerController.asset(
      'assets/videos/splashs.mp4',
    );

    _videoController.initialize().then((_) {
      if (!mounted) return;

      setState(() {});
      _videoController.play();

      _videoController.addListener(_onVideoEnd);
    }).catchError((error) {
      if (!mounted || _hasNavigated) return;
      _hasNavigated = true;
      print("Video load error: $error");
      checkToken();
    });

    // Timeout fallback if video doesn’t load within 5 seconds
    Future.delayed(const Duration(seconds: 5), () {
      if (!mounted || _hasNavigated) return;
      _hasNavigated = true;
      checkToken();
    });
  }

  //   _videoController = VideoPlayerController.asset(
  //     'assets/videos/splashs.mp4',
  //   )
  //     ..initialize().then((_) {
  //       setState(() {});
  //       _videoController.play();
  //     });

  //   _videoController.addListener(_onVideoEnd);
  // }

  void _onVideoEnd() {
    if (!mounted || _hasNavigated) return;

    if (_videoController.value.isInitialized &&
        _videoController.value.position >= _videoController.value.duration) {
      _hasNavigated = true;

      _videoController.removeListener(_onVideoEnd);
      checkToken();
    }
  }

  @override
  void dispose() {
    _videoController.dispose();
    super.dispose();
  }

  Future<void> _initApp() async {
    // Orientation
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    InternetService().initialize();
  }

  Future<void> checkToken() async {
    try {
      final onboardingDone =
          await StorageUtil.getBool('onboarding_done') ?? false;
      if (!mounted) return;

      if (!onboardingDone) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const OnboardingPage()),
        );
        return;
      }

      final artistToken = await StorageUtil.getToken('artist');
      final organizationToken = await StorageUtil.getToken('organization');
      if (!mounted) return;

      if ((artistToken == null || artistToken.isEmpty) &&
          (organizationToken == null || organizationToken.isEmpty)) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ConnectivityBaseWidget(
              child: const UserSelctionScreen(),
            ),
          ),
        );
        return;
      }

      if (artistToken != null && artistToken.isNotEmpty) {
        await checkRegistrationStatus(artistToken, isArtist: true);
      } else if (organizationToken != null && organizationToken.isNotEmpty) {
        await checkRegistrationStatus(organizationToken, isArtist: false);
      }
    } catch (e) {
      print('Error checking token: $e');
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ConnectivityBaseWidget(
            child: const UserSelctionScreen(),
          ),
        ),
      );
    }
  }

  Future<void> checkRegistrationStatus(String token,
      {required bool isArtist}) async {
    try {
      if (isArtist) {
        final profileData =
            await ApiServicesArtist().getProfile("Token $token");
        if (!mounted) return;

        if (profileData.isRegistered == true) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => HomeScreen()),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const AddDetailsArtist()),
          );
        }
      } else {
        final profileOrgData =
            await ApiServiceOrg().getOrgProfile("Token $token");
        if (!mounted) return;

        if (profileOrgData.data.isRegistered == true) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => HomeScreenOrg()),
          );
        } else {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => AddDetailsOrg()),
          );
        }
      }
    } catch (e) {
      print('Failed to fetch profile data: $e');
      if (!mounted) return;

      // Fallback → always go to user selection
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ConnectivityBaseWidget(
            child: const UserSelctionScreen(),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _videoController.value.isInitialized
          ? SizedBox.expand(
              child: FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: _videoController.value.size.width,
                  height: _videoController.value.size.height,
                  child: VideoPlayer(_videoController),
                ),
              ),
            )
          : SizedBox.expand(
              child: Container(color: Colors.black),
            ),
    );
  }
}

// class SplashScreen extends StatefulWidget {
//   @override
//   _SplashScreenState createState() => _SplashScreenState();
// }

// class _SplashScreenState extends State<SplashScreen> {
//   late VideoPlayerController _videoController;
//   bool _hasNavigated = false;

// //   @override
// // void initState() {
// //   super.initState();
// //   _initApp();

// //   _videoController = VideoPlayerController.asset(
// //     'assets/videos/splashs.mp4',
// //   )..initialize().then((_) {
// //       setState(() {});
// //       _videoController.play();
// //     });

// //   _videoController.addListener(() {
// //     if (_videoController.value.isInitialized &&
// //         _videoController.value.position >=
// //             _videoController.value.duration) {
// //       checkToken();
// //     }
// //   });
// // }

//   // @override
//   // void initState() {
//   //   super.initState();
//   //   _initApp();
//   //   // Timer(const Duration(seconds: 10), () {
//   //   //   checkToken();
//   //   // });

//   //   _videoController = VideoPlayerController.asset(
//   //     'assets/videos/splashs.mp4',
//   //   )..initialize().then((_) {
//   //       _videoController.play();
//   //       _videoController.setLooping(false);
//   //       setState(() {});
//   //     });

//   //   WidgetsBinding.instance.addPostFrameCallback((_) {
//   //     checkToken();
//   //   });
//   // }

//   @override
//   void initState() {
//     super.initState();
//     _initApp();

//     _videoController = VideoPlayerController.asset(
//       'assets/videos/splashs.mp4',
//     )..initialize().then((_) {
//         setState(() {});
//         _videoController.play();
//       });

//     _videoController.addListener(_onVideoEnd);
//   }

//   void _onVideoEnd() {
//     if (_hasNavigated) return;

//     if (_videoController.value.isInitialized &&
//         _videoController.value.position >= _videoController.value.duration) {
//       _hasNavigated = true;

//       _videoController.removeListener(_onVideoEnd);
//       checkToken();
//     }
//   }

//   @override
//   void dispose() {
//     _videoController.dispose();
//     super.dispose();
//   }

//   Future<void> _initApp() async {
//     // Orientation
//     await SystemChrome.setPreferredOrientations([
//       DeviceOrientation.portraitUp,
//       DeviceOrientation.portraitDown,
//     ]);

//     // Edge-to-edge
//     SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

//     // Status bar
//     SystemChrome.setSystemUIOverlayStyle(
//       const SystemUiOverlayStyle(
//         statusBarColor: Colors.transparent,
//         statusBarIconBrightness: Brightness.dark,
//         statusBarBrightness: Brightness.dark,
//       ),
//     );

//     // Internet service
//     InternetService().initialize();
//   }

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
//           // Navigator.pushReplacement(
//           //   context,
//           //   MaterialPageRoute(builder: (_) => const UserSelctionScreen()),
//           // );
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(
//               builder: (_) => ConnectivityBaseWidget(
//                 child: UserSelctionScreen(),
//               ),
//             ),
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
// Widget build(BuildContext context) {
//   return Scaffold(
//     body: _videoController.value.isInitialized
//         ? SizedBox.expand(
//             child: FittedBox(
//               fit: BoxFit.cover, // ✅ makes video fill the screen
//               child: SizedBox(
//                 width: _videoController.value.size.width,
//                 height: _videoController.value.size.height,
//                 child: VideoPlayer(_videoController),
//               ),
//             ),
//           )
//         : SizedBox.expand(
//             child: Container(color: Colors.black), // optional, just while loading
//           ),
//   );
// }

// @override
// Widget build(BuildContext context) {
//   return Scaffold(
//     backgroundColor: Colors.black,
//     body: Center(
//       child: _videoController.value.isInitialized
//           ? AspectRatio(
//               aspectRatio: _videoController.value.aspectRatio,
//               child: VideoPlayer(_videoController),
//             )
//           : Container(color: Colors.black),
//     ),
//   );
// }
// }
