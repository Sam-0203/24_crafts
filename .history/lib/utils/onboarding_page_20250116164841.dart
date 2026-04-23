import 'package:casting/pages/user_selection_screen.dart';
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
      title: 'Welcome to Your Big Break',
      description:
          'Connect with production companies directly-- no agents, no delays. Discover roles that match your talent and bring your craft to the screen faster than ever!',
    ),
    OnBoardingCard(
      image: "assets/images/onboarding_02.svg",
      title: 'For Every Talent, A Stage',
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

// class OnboardingPage extends StatefulWidget {
//   const OnboardingPage({super.key});

//   @override
//   State<OnboardingPage> createState() => _OnboardingPageState();
// }

// class _OnboardingPageState extends State<OnboardingPage>
//     with SingleTickerProviderStateMixin {
//   late AnimationController _controller;
//   static PageController _pageController = PageController(initialPage: 0);
//   List<Widget> _onBoardingPages = [
//     OnBoardingCard(
//       image: "assets/images/onboarding_01.svg",
//       title: 'Welcome to Your Big Break',
//       description: 'Connect with production companies directly-- no agents, no delays. Discover roles that match your talent and bring your craft dto the screen faster than ever!' ,
//       onPressed: (){},
//     ),
//     OnBoardingCard(
//       image: "assets/images/onboarding_02.svg",
//       title: 'For Every Talent, A Stage',
//       description: 'From actors to sound wizards, cinematographers to set designers--find projectsn that value your uniqe talents. Apply directly to roles and let your skill shine.' ,
//       onPressed: (){},
//     ),
//     OnBoardingCard(
//        image: "assets/images/onboarding_03.svg",
//       title: 'Lights, Camera... Your Career!',
//       description: 'Connect with production companies directly-- no agents, no delays. Discover roles that match your talent and bring your craft dto the screen faster than ever!' ,
//       onPressed: (){
        
//       },
//     ),
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _controller = AnimationController(vsync: this);
//   }

//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }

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
//                 onPressed: () {
//                   int nextPage = _pageController.page!.toInt() + 1;
//                   if (nextPage < _onBoardingPages.length) {
//                     _pageController.animateToPage(
//                       nextPage,
//                       duration: Duration(milliseconds: 300),
//                       curve: Curves.ease,
//                     );
//                   } else {
//                     // Handle navigation to the next screen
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




// class _OnboardingPageState extends State<OnboardingPage>
//     with SingleTickerProviderStateMixin {
//   late AnimationController _controller;
//   static PageController _pageController = PageController(initialPage: 0);
//   List<Widget> _onBoardingPages = [
//     OnBoardingCard(
//       image: "assets/images/onboarding_01.svg",
//     )
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _controller = AnimationController(vsync: this);
//   }

//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Padding(
//         padding: const EdgeInsets.symmetric(vertical: 50.0),
//         child: Column(
//           mainAxisSize: MainAxisSize.max,
//           mainAxisAlignment: MainAxisAlignment.center,
//           crossAxisAlignment: CrossAxisAlignment.center,
//           children: [
//             Expanded(
//                 child: PageView(
//               controller: _pageController,
//               children: _onBoardingPages,
//             )),
//             SmoothPageIndicator(controller: _pageController, count: 3)
//           ],
//         ),
//       ),
//     );
//   }
// }
