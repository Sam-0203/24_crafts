import 'package:casting/pages/user_selection_screen.dart';
import 'package:casting/utils/app_strings.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:casting/widgets/onboarding_card.dart';
import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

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

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: height * 0.06, // responsive vertical padding
          ),
          child: Column(
            children: [
              /// Pages
              Expanded(
                child: PageView(
                  controller: _pageController,
                  children: _onBoardingPages,
                ),
              ),

              SizedBox(height: height * 0.02),

              /// Indicator
              SmoothPageIndicator(
                controller: _pageController,
                count: _onBoardingPages.length,
                effect: const ExpandingDotsEffect(
                  activeDotColor: Colors.black,
                  dotColor: Colors.grey,
                  dotHeight: 8,
                  dotWidth: 8,
                ),
              ),

              SizedBox(height: height * 0.05),

              /// Next Button
              CircleAvatar(
                radius: height * 0.04, // responsive radius
                backgroundColor: Colors.black,
                child: IconButton(
                  icon: const Icon(
                    Icons.arrow_forward_ios,
                    color: Colors.white,
                    size: 24,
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
                      /// ✅ Save onboarding completion
                      await StorageUtil.setBool(
                        'onboarding_done',
                        true,
                      );

                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => UserSelctionScreen(),
                        ),
                      );
                    }
                  },
                ),
              ),

              SizedBox(height: height * 0.03),
            ],
          ),
        ),
      ),
    );
  }
}



// class OnboardingPage extends StatefulWidget {
//   const OnboardingPage({super.key});

//   @override
//   State<OnboardingPage> createState() => _OnboardingPageState();
// }

// class _OnboardingPageState extends State<OnboardingPage> {
//   static final PageController _pageController = PageController(initialPage: 0);
//   final List<Widget> _onBoardingPages = [
//     OnBoardingCard(
//       image: "assets/images/onboarding_01.svg",
//       title: '${AppStrings.welcomeTitle}',
//       description:
//           '${AppStrings.welcomeDesc}',
//     ),
//     OnBoardingCard(
//       image: "assets/images/onboarding_02.svg",
//       title: '${AppStrings.talentTitle}',
//       description:
//           '${AppStrings.talentDesc}',
//     ),
//     OnBoardingCard(
//       image: "assets/images/onboarding_03.svg",
//       title: '${AppStrings.careerTitle}',
//       description:
//           '${AppStrings.careerDesc}',
//     ),
//   ];

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Padding(
//         padding: const EdgeInsets.symmetric(vertical: 50.0),
//         child: Column(
//           children: [
//             Expanded(
//               child: PageView(
//                 controller: _pageController,
//                 children: _onBoardingPages,
//               ),
//             ),
//             SizedBox(height: 20),
//             SmoothPageIndicator(
//               controller: _pageController,
//               count: _onBoardingPages.length,
//               effect: ExpandingDotsEffect(
//                 activeDotColor: Colors.black,
//                 dotColor: Colors.grey,
//                 dotHeight: 8,
//                 dotWidth: 8,
//               ),
//             ),
//             SizedBox(height: 40),
//             CircleAvatar(
//               radius: 30,
//               backgroundColor: Colors.black,
//               child: IconButton(
//                 onPressed: () async {
//                   int nextPage = _pageController.page!.toInt() + 1;
//                   if (nextPage < _onBoardingPages.length) {
//                     _pageController.animateToPage(
//                       nextPage,
//                       duration: Duration(milliseconds: 300),
//                       curve: Curves.ease,
//                     );
//                   } else {
//                      await StorageUtil.setBool('onboarding_done', true);
//                     // Navigate to UserSelectionScreen after the last page
//                     Navigator.pushReplacement(
//                       context,
//                       MaterialPageRoute(builder: (context) => UserSelctionScreen()),
//                     );
//                   }
//                 },
//                 icon: Icon(
//                   Icons.arrow_forward_ios,
//                   color: Colors.white,
//                   size: 24,
//                 ),
//               ),
//             ),
//             SizedBox(height: 20),
//           ],
//         ),
//       ),
//     );
//   }
// }