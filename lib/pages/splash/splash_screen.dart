import 'dart:async';

import 'package:casting/service/apiservice/apiservices_artist.dart';
import 'package:casting/service/apiservice/apiservices_org.dart';
import 'package:casting/pages/screens/artistscreens/add_details_artist.dart';
import 'package:casting/pages/screens/artistscreens/home_screen.dart';
import 'package:casting/service/errorhanling/InternetService.dart';
import 'package:casting/pages/screens/organization/add_details_org.dart';
import 'package:casting/pages/screens/organization/home_screen_org.dart';
import 'package:casting/utils/safe_area_preference.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

class SplashScreen extends StatefulWidget with SafeAreaPreference {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  bool get safeAreaTop => false;

  @override
  bool get safeAreaBottom => false;

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late VideoPlayerController _videoController;
  bool _hasNavigated = false;
  Timer? _fallbackTimer;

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
      _proceedAfterSplash();
    });

    // Timeout fallback if video doesn’t load within 5 seconds
    _fallbackTimer = Timer(const Duration(seconds: 5), () {
      if (!mounted || _hasNavigated) return;
      _hasNavigated = true;
      _proceedAfterSplash();
    });
  }

  void _onVideoEnd() {
    if (!mounted || _hasNavigated) return;

    if (_videoController.value.isInitialized &&
        _videoController.value.position >= _videoController.value.duration) {
      _hasNavigated = true;
      _proceedAfterSplash();
    }
  }

  Future<void> _proceedAfterSplash() async {
    _fallbackTimer?.cancel();
    _videoController.removeListener(_onVideoEnd);
    try {
      if (_videoController.value.isInitialized) {
        await _videoController.pause();
      }
    } catch (_) {}
    if (!mounted) return;
    await checkToken();
  }

  @override
  void dispose() {
    _fallbackTimer?.cancel();
    _videoController.removeListener(_onVideoEnd);
    try {
      _videoController.pause();
    } catch (_) {}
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
        Navigator.pushReplacementNamed(context, '/onboarding');
        return;
      }

      final artistToken = await StorageUtil.getToken('artist');
      final organizationToken = await StorageUtil.getToken('organization');
      if (!mounted) return;

      if ((artistToken == null || artistToken.isEmpty) &&
          (organizationToken == null || organizationToken.isEmpty)) {
        Navigator.pushReplacementNamed(context, '/user_selection');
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
      Navigator.pushReplacementNamed(context, '/user_selection');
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
      Navigator.pushReplacementNamed(context, '/user_selection');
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
