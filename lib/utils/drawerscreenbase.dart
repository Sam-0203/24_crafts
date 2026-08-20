import 'package:casting/pages/screens/organization/home_screen_org.dart';
import 'package:flutter/material.dart';

// class DrawerScreenBase extends StatelessWidget {
//   final Widget child;

//   const DrawerScreenBase({super.key, required this.child});

//   @override
//   Widget build(BuildContext context) {
//     return WillPopScope(
//       onWillPop: () async {
//         // Navigate to HomeScreenOrg instead of exiting
//         Navigator.pushAndRemoveUntil(
//           context,
//           MaterialPageRoute(builder: (_) => const HomeScreenOrg()),
//           (route) => false,
//         );
//         return false; // prevent default back
//       },
//       child: child,
//     );
//   }
// }

class DrawerScreenBase extends StatelessWidget {
  final Widget child;
  final Widget home;

  const DrawerScreenBase({
    super.key,
    required this.child,
    required this.home,
  });

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => home),
          (_) => false,
        );
        return false; // block default back
      },
      child: child,
    );
  }
}
