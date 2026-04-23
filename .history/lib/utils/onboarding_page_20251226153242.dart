import 'package:casting/pages/user_selection_screen.dart';
import 'package:casting/utils/app_strings.dart';
import 'package:casting/widgets/onboarding_card.dart';
import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';


class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  static final PageController _pageController = PageController(initialPage: 0);
  final List<Widget> _onBoardingPages = [
    OnBoardingCard(
      image: "assets/images/onboarding_01.svg",
      title: '${AppStrings.welcomeTitle}',
      description:
          'Connect with production companies directly-- no agents, no delays. Discover roles that match your talent and bring your craft to the screen faster than ever!',
    ),
    OnBoardingCard(
      image: "assets/images/onboarding_02.svg",
      title: '${AppStrings.welcomeTitle}',
      description:
          'From actors to sound wizards, cinematographers to set designers--find projects that value your unique talents. Apply directly to roles and let your skill shine.',
    ),
    OnBoardingCard(
      image: "assets/images/onboarding_03.svg",
      title: 'Lights, Camera... Your Career!',
      description:
          'Connect with production companies directly-- no agents, no delays. Discover roles that match your talent and bring your craft to the screen faster than ever!',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.symmetric(vertical: 50.0),
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pageController,
                children: _onBoardingPages,
              ),
            ),
            SizedBox(height: 20),
            SmoothPageIndicator(
              controller: _pageController,
              count: _onBoardingPages.length,
              effect: ExpandingDotsEffect(
                activeDotColor: Colors.black,
                dotColor: Colors.grey,
                dotHeight: 8,
                dotWidth: 8,
              ),
            ),
            SizedBox(height: 40),
            CircleAvatar(
              radius: 30,
              backgroundColor: Colors.black,
              child: IconButton(
                onPressed: () {
                  int nextPage = _pageController.page!.toInt() + 1;
                  if (nextPage < _onBoardingPages.length) {
                    _pageController.animateToPage(
                      nextPage,
                      duration: Duration(milliseconds: 300),
                      curve: Curves.ease,
                    );
                  } else {
                    // Navigate to UserSelectionScreen after the last page
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => UserSelctionScreen()),
                    );
                  }
                },
                icon: Icon(
                  Icons.arrow_forward_ios,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}