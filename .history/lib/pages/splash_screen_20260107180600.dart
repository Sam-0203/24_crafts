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

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initApp();
    // Timer(const Duration(seconds: 10), () {
    //   checkToken();
    // });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      checkToken();
    });
  }

  Future<void> _initApp() async {
    // Orientation
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    // Edge-to-edge
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

    // Status bar
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
    );

    // Internet service
    InternetService().initialize();
  }

  void checkToken() async {
    try {
      // 🔹 NEW: onboarding check (added on top)
      final onboardingDone =
          await StorageUtil.getBool('onboarding_done') ?? false;

      if (!onboardingDone) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const OnboardingPage()),
        );
        return;
      }

      // 🔹 EXISTING LOGIC (UNCHANGED)
      final artistToken = await StorageUtil.getToken('artist');
      final organizationToken = await StorageUtil.getToken('organization');

      print('Artist Token: $artistToken');
      print('Organization Token: $organizationToken');

      if (artistToken == null || artistToken.isEmpty) {
        if (organizationToken == null || organizationToken.isEmpty) {
          // Both tokens missing → go to user selection
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const UserSelctionScreen()),
          );
        } else {
          checkRegistrationStatus(organizationToken, isArtist: false);
        }
      } else {
        checkRegistrationStatus(artistToken, isArtist: true);
      }
    } catch (e) {
      print('Error checking token: $e');
    }
  }

  Future<void> checkRegistrationStatus(String token,
      {required bool isArtist}) async {
    try {
      if (isArtist == true) {
        final profileData =
            await ApiServicesArtist().getProfile("Token $token");

        print('Artist registration status: ${profileData.isRegistered}');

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

        print(
            'Organization registration status: ${profileOrgData.data.isRegistered}');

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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to fetch profile data. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Image.asset(
          'assets/images/splash.png',
        ),
      ),
    );
  }
}
