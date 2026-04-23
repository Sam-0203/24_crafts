import 'package:cached_network_image/cached_network_image.dart';
import 'package:casting/pages/apiservice/apiservices_artist.dart';
import 'package:casting/pages/artistscreens/home_screen.dart';
import 'package:casting/pages/artistscreens/notifications_artist.dart';
import 'package:casting/pages/artistscreens/profile_screen.dart';
import 'package:casting/pages/artistscreens/reels.dart';
import 'package:casting/pages/artistscreens/settings.dart';
import 'package:casting/pages/artistscreens/stats.dart';
import 'package:casting/pages/user_selection_screen.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_sign_in/google_sign_in.dart';


class MyDrawerArtist extends StatefulWidget {
  const MyDrawerArtist({Key? key}) : super(key: key);

  @override
  State<MyDrawerArtist> createState() => _MyDrawerArtistState();
}

class _MyDrawerArtistState extends State<MyDrawerArtist> {
  static String? _profilePic;
  static String? _fullName;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    try {
      final name = await StorageUtil.getArtistName();
      final pic = await StorageUtil.getArtistProfile();

      if (!mounted) return;

      setState(() {
        _fullName = name ?? 'Artist Name';
        _profilePic = pic;
      });
    } catch (e) {
      debugPrint('Failed to load profile data: $e');
    }
  }

  Future<void> logout(BuildContext context) async {
    final googleSignIn = GoogleSignIn();

    try {
      final loginMethod = await StorageUtil.getLoginType();

      if (loginMethod == 'google') {
        await googleSignIn.signOut();
      } else {
        final artistToken = await StorageUtil.getToken('artist');
        await ApiServicesArtist().logout(context, 'Token $artistToken');
      }

      await StorageUtil.removeToken('artist');
      await StorageUtil.removeArtistName();
      await StorageUtil.removeArtistProfile();

      if (!mounted) return;

      setState(() {
        _profilePic = null;
        _fullName = null;
      });

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const UserSelctionScreen()),
        (_) => false,
      );
    } catch (e) {
      debugPrint('Logout failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final drawerWidth = MediaQuery.of(context).size.width * 0.70;

    return SizedBox(
      width: drawerWidth,
      child: Drawer(
        child: Column(
          children: [
            _buildHeader(context),

            _drawerItem(
              icon: Icons.home,
              title: 'Home',
              onTap: () => _navigate(context, const HomeScreen()),
            ),
            _drawerItem(
              iconWidget: SvgPicture.asset(
                'assets/icons/showreel.svg',
                width: 22,
              ),
              title: 'Showreel',
              onTap: () => _navigate(context, const Reels()),
            ),
            _drawerItem(
              icon: Icons.notifications,
              title: 'Notifications',
              onTap: () => _navigate(context, const NotificationsArtist()),
            ),
            _drawerItem(
              icon: Icons.bar_chart,
              title: 'My Stats',
              onTap: () => _navigate(context, Stats()),
            ),
            _drawerItem(
              icon: Icons.settings,
              title: 'Settings',
              onTap: () => _navigate(context, const Settings()),
            ),

            const Spacer(),
            const Divider(indent: 16, endIndent: 16),

            _drawerItem(
              icon: Icons.logout,
              title: 'Logout',
              onTap: () => logout(context),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- UI PARTS ----------------

  Widget _buildHeader(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => ProfileScreen()),
        );
      },
      child: DrawerHeader(
        decoration: const BoxDecoration(color: Colors.white),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
  radius: 35,
  backgroundColor: Colors.transparent, // no background
  child: (profilePic != null && profilePic!.isNotEmpty)
      ? ClipOval(
          child: CachedNetworkImage(
            imageUrl: profilePic!,
            width: 70,
            height: 70,
            fit: BoxFit.cover,
            placeholder: (_, __) => const Icon(
              Icons.person,
              size: 60,
              color: Colors.grey,
            ),
            errorWidget: (_, __, ___) => const Icon(
              Icons.person,
              size: 60,
              color: Colors.grey,
            ),
          ),
        )
      : const Icon(
          Icons.person,
          size: 60,
          color: Colors.grey,
        ),
),

            const SizedBox(height: 10),
            Text(
              _fullName ?? 'Loading...',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _drawerItem({
    IconData? icon,
    Widget? iconWidget,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: iconWidget ?? Icon(icon),
      title: Text(title),
      onTap: onTap,
    );
  }

  void _navigate(BuildContext context, Widget page) {
    Navigator.pop(context);
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }
}


class _ProfileAvatar extends StatelessWidget {
  final String? imageUrl;

  const _ProfileAvatar({this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.grey.shade200,
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: ClipOval(
        child: SizedBox(
          width: 80,
          height: 80,
          child: imageUrl != null && imageUrl!.isNotEmpty
              ? CachedNetworkImage(
                  imageUrl: imageUrl!,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => const Icon(
                    Icons.person,
                    size: 50,
                    color: Colors.grey,
                  ),
                  errorWidget: (_, __, ___) => const Icon(
                    Icons.person,
                    size: 50,
                    color: Colors.grey,
                  ),
                )
              : const Icon(
                  Icons.person,
                  size: 50,
                  color: Colors.grey,
                ),
        ),
      ),
    );
  }
}



// class MyDrawerArtist extends StatefulWidget {
//   const MyDrawerArtist({Key? key}) : super(key: key);

//   @override
//   _MyDrawerArtistState createState() => _MyDrawerArtistState();
// }

// class _MyDrawerArtistState extends State<MyDrawerArtist> {
//   static String? profilePic; // Static variable to store profilePic
//   static String? fullName; // Static variable to store fullName

//   @override
//   void initState() {
//     super.initState();
//     // Load the profile data only once
//     // if (fullName == null && profilePic == null) {
//       _loadProfileData();
//     // }
//   }

//   Future<void> _loadProfileData() async {
//     try {
//       final name = await StorageUtil.getArtistName();
//       final pic = await StorageUtil.getArtistProfile();
      
//       setState(() {
//         fullName = name ?? 'Artist Name'; // Default name if null
//         profilePic = pic; // Store the loaded profilePic
//       });
//       print('Profile Picture URL: $fullName'); 
//       print('Profile Picture URL: $profilePic'); 
//     } catch (e) {
//       print('Failed to load profile data: $e');
//     }
//   }

//   Future<void> logout(BuildContext context) async {
//     final GoogleSignIn _googleSignIn = GoogleSignIn();
//     try {
//       final String? loginMethod = await StorageUtil.getLoginType();

//       if (loginMethod == 'google') {
//         await _googleSignIn.signOut();
//         await StorageUtil.removeToken('artist');
//         Navigator.pushAndRemoveUntil(
//           context,
//           MaterialPageRoute(builder: (context) => const UserSelctionScreen()),
//           (route) => false,
//         );
//       } else if (loginMethod == 'mobile') {
//         final artistToken = await StorageUtil.getToken('artist');
//         await ApiServicesArtist().logout(context, 'Token $artistToken');
//         await StorageUtil.removeToken('artist');
//         await StorageUtil.removeArtistName();
//         await StorageUtil.removeArtistProfile();
//         // Clear the cached data
//         setState(() {
//           profilePic = null; // Clear cached profilePic
//           fullName = null; // Clear cached fullName
//         });
//       }
//     } catch (e) {
//       print('Failed to log out: $e');
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//        width: MediaQuery.of(context).size.width * 0.70,
//       child: Drawer(
//         child: Column(
//           children: <Widget>[
//             GestureDetector(
//               onTap: () {
//                 Navigator.pop(context); // Close the drawer
//                 Navigator.of(context).push(
//                     MaterialPageRoute(builder: (context) => ProfileScreen()));
//               },
//               child: DrawerHeader(
//                 decoration: const BoxDecoration(
//                   color: Colors.white10,
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.center,
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     CircleAvatar(
//                       radius: 35,
//                       backgroundColor:
//                           Colors.grey[200], // Placeholder background color
//                       child: (profilePic != null && profilePic!.isNotEmpty)
//                           ? ClipOval(
//                               child: CachedNetworkImage(
//                                 imageUrl: profilePic!,
//                                 fit: BoxFit.cover,
//                                 width: 80,
//                                 height: 80,
//                                 placeholder: (context, url) => const Icon(
//                                   Icons.person, // Show default icon while loading
//                                   size: 60,
//                                   color: Colors.grey,
//                                 ),
//                                 errorWidget: (context, url, error) => const Icon(
//                                   Icons.person, // Show default icon on error
//                                   size: 60,
//                                   color: Colors.grey,
//                                 ),
//                               ),
//                             )
//                           : const Icon(
//                               Icons
//                                   .person, // Use Flutter's person icon as default
//                               size: 60,
//                               color: Colors.grey,
//                             ),
//                     ),
//                     const SizedBox(height: 10),
//                     Text(
//                       fullName ?? 'Loading...',
//                       style: const TextStyle(
//                         color: Colors.black,
//                         fontSize: 18,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//             ListTile(
//               title: const Text('Home'),
//               onTap: () {
//                 Navigator.pop(context); // Close the drawer
//                 Navigator.of(context).push(
//                     MaterialPageRoute(builder: (context) => const HomeScreen()));
//               },
//               leading: const Icon(Icons.home),
//             ),
//             ListTile(
//               title: const Text('Showreel'),
//               onTap: () {
//                 Navigator.pop(context); // Close the drawer
//                 Navigator.of(context)
//                     .push(MaterialPageRoute(builder: (context) => const Reels()));
//               },
//               leading: SvgPicture.asset('assets/icons/showreel.svg'),
//             ),
//             ListTile(
//               title: const Text('Notifications'),
//               onTap: () {
//                 Navigator.pop(context); // Close the drawer
//                 Navigator.of(context).push(MaterialPageRoute(
//                     builder: (context) => const NotificationsArtist()));
//               },
//               leading: const Icon(Icons.notifications),
//             ),
//             ListTile(
//               title: const Text('My Stats'),
//               onTap: () {
//                 Navigator.pop(context); // Close the drawer
//                 Navigator.of(context)
//                     .push(MaterialPageRoute(builder: (context) => Stats()));
//               },
//               leading: const Icon(Icons.bar_chart),
//             ),
//             ListTile(
//               title: const Text('Settings'),
//               onTap: () {
//                 Navigator.pop(context); // Close the drawer
//                 Navigator.of(context).push(
//                     MaterialPageRoute(builder: (context) => const Settings()));
//               },
//               leading: const Icon(Icons.settings),
//             ),
//             const Spacer(),
//             const Divider(
//               color: Colors.grey,
//               thickness: 1,
//               indent: 16,
//               endIndent: 16,
//             ),
//             Center(
//               // Center the logout option
//               child: ListTile(
//                 title: const Text('Logout'),
//                 onTap: () async {
//                   await logout(context);
//                 },
//                 leading: const Icon(Icons.logout),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

