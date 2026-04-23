import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';


class OnBoardingCard extends StatelessWidget {
  final String image, title, description;

  const OnBoardingCard({
    super.key,
    required this.image,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center, // Center content vertically
        children: [
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: SvgPicture.asset(
              image,
              height: MediaQuery.of(context).size.height * 0.35,
            ),
          ),
          SizedBox(height: 30),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.black,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25.0, vertical: 10.0),
            child: Text(
              description,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.black,
                fontSize: 15,
                fontWeight: FontWeight.w300,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// class OnBoardingCard extends StatelessWidget {
//   final String image, title, description;
//   final Function onPressed;
//   const OnBoardingCard(
//       {super.key,
//       required this.image,
//       required this.title,
//       required this.description,
//       required this.onPressed});

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       height: MediaQuery.sizeOf(context).height * 0.80,
//       width: MediaQuery.sizeOf(context).width,
//       child: Center(
//         child: Column(
//           children: [
//             Padding(
//               padding: const EdgeInsets.all(50.0),
//               child: SvgPicture.asset(image),
//             ),
//             Column(
//               children: [
//                 Text(
//                   title,
//                   textAlign: TextAlign.center,
//                   style: TextStyle(
//                       color: Colors.black,
//                       fontSize: 22,
//                       fontWeight: FontWeight.bold),
//                 ),
//                 Padding(
//                   padding: const EdgeInsets.symmetric(
//                       horizontal: 25.0, vertical: 10.0),
//                   child: Text(
//                     description,
//                     textAlign: TextAlign.center,
//                     style: TextStyle(
//                         color: Colors.black,
//                         fontSize: 15,
//                         fontWeight: FontWeight.w300),
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
