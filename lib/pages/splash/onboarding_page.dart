import 'package:casting/utils/app_strings.dart';
import 'package:casting/utils/safe_area_preference.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:casting/widgets/onboarding_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class OnboardingPage extends StatefulWidget with SafeAreaPreference {
  const OnboardingPage({super.key});

  @override
  bool get safeAreaTop => false;

  @override
  bool get safeAreaBottom => false;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _pageController = PageController(initialPage: 0);

  final List<Widget> _onBoardingPages = const [
    OnBoardingCard(
      image: "assets/images/onboarding_01.svg",
      title: AppStrings.welcomeTitle,
      description: AppStrings.welcomeDesc,
    ),
    OnBoardingCard(
      image: "assets/images/onboarding_02.svg",
      title: AppStrings.talentTitle,
      description: AppStrings.talentDesc,
    ),
    OnBoardingCard(
      image: "assets/images/onboarding_03.svg",
      title: AppStrings.careerTitle,
      description: AppStrings.careerDesc,
    ),
  ];



  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final height = media.size.height;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark, // Android
        statusBarBrightness: Brightness.light, // iOS
      ),
      child: Scaffold(
        body: MediaQuery.removePadding(
          context: context,
          removeTop: false, // ✅ KEY FIX
          child: Padding(
              padding: EdgeInsets.symmetric(
                vertical: height * 0.06, // unchanged
              ),
              child: Column(
                children: [
                  Expanded(
                    child: PageView(
                      controller: _pageController,
                      children: _onBoardingPages,
                    ),
                  ),
                  SizedBox(height: height * 0.02),
                  SmoothPageIndicator(
                    controller: _pageController,
                    count: _onBoardingPages.length,
                    effect: const ExpandingDotsEffect(
                      activeDotColor: Colors.black,
                      dotColor: Colors.grey,
                    ),
                  ),
                  SizedBox(height: height * 0.05),
                  CircleAvatar(
                    radius: height * 0.04,
                    backgroundColor: Colors.black,
                    child: IconButton(
                      icon: const Icon(
                        Icons.arrow_forward_ios,
                        color: Colors.white,
                      ),
                      onPressed: () async {
                        final nextPage =
                            (_pageController.page ?? 0).toInt() + 1;

                        if (nextPage < _onBoardingPages.length) {
                          _pageController.animateToPage(
                            nextPage,
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.ease,
                          );
                        } else {
                          await StorageUtil.setBool('onboarding_done', true);
                          Navigator.pushReplacementNamed(context, '/user_selection');
                        }
                      },
                    ),
                  ),
                  // SizedBox(height: height * 0.03),
                ],
              ),
          ),
        ),
      ),
    );
  }
}
