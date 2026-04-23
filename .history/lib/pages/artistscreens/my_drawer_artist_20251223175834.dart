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
  _MyDrawerArtistState createState() => _MyDrawerArtistState();
}

class _MyDrawerArtistState extends State<MyDrawerArtist> {
  static String? profilePic; // Static variable to store profilePic
  static String? fullName; // Static variable to store fullName

  @override
  void initState() {
    super.initState();
    // Load the profile data only once
    // if (fullName == null && profilePic == null) {
      _loadProfileData();
    // }
  }

  Future<void> _loadProfileData() async {
    try {
      final name = await StorageUtil.getArtistName();
      final pic = await StorageUtil.getArtistProfile();
      
      setState(() {
        fullName = name ?? 'Artist Name'; // Default name if null
        profilePic = pic; // Store the loaded profilePic
      });
      print('Profile Picture URL: $fullName'); 
      print('Profile Picture URL: $profilePic'); 
    } catch (e) {
      print('Failed to load profile data: $e');
    }
  }

  Future<void> logout(BuildContext context) async {
    final GoogleSignIn _googleSignIn = GoogleSignIn();
    try {
      final String? loginMethod = await StorageUtil.getLoginType();

      if (loginMethod == 'google') {
        await _googleSignIn.signOut();
        await StorageUtil.removeToken('artist');
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const UserSelctionScreen()),
          (route) => false,
        );
      } else if (loginMethod == 'mobile') {
        final artistToken = await StorageUtil.getToken('artist');
        await ApiServicesArtist().logout(context, 'Token $artistToken');
        await StorageUtil.removeToken('artist');
        await StorageUtil.removeArtistName();
        await StorageUtil.removeArtistProfile();
        // Clear the cached data
        setState(() {
          profilePic = null; // Clear cached profilePic
          fullName = null; // Clear cached fullName
        });
      }
    } catch (e) {
      print('Failed to log out: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
       width: MediaQuery.of(context).size.width * 0.70,
      child: Drawer(
        child: Column(
          children: <Widget>[
            GestureDetector(
              onTap: () {
                Navigator.pop(context); // Close the drawer
                Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => ProfileScreen()));
              },
              child: DrawerHeader(
                decoration: const BoxDecoration(
                  color: Colors.white10,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 35,
                      backgroundColor:
                          Colors.grey[200], // Placeholder background color
                      child: (profilePic != null && profilePic!.isNotEmpty)
                          ? ClipOval(
                              child: CachedNetworkImage(
                                imageUrl: profilePic!,
                                fit: BoxFit.cover,
                                width: 80,
                                height: 80,
                                placeholder: (context, url) => const Icon(
                                  Icons.person, // Show default icon while loading
                                  size: 60,
                                  color: Colors.grey,
                                ),
                                errorWidget: (context, url, error) => const Icon(
                                  Icons.person, // Show default icon on error
                                  size: 60,
                                  color: Colors.grey,
                                ),
                              ),
                            )
                          : const Icon(
                              Icons
                                  .person, // Use Flutter's person icon as default
                              size: 60,
                              color: Colors.grey,
                            ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      fullName ?? 'Loading...',
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 18,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            ListTile(
              title: const Text('Home'),
              onTap: () {
                Navigator.pop(context); // Close the drawer
                Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => const HomeScreen()));
              },
              leading: const Icon(Icons.home),
            ),
            ListTile(
              title: const Text('Showreel'),
              onTap: () {
                Navigator.pop(context); // Close the drawer
                Navigator.of(context)
                    .push(MaterialPageRoute(builder: (context) => const Reels()));
              },
              leading: SvgPicture.asset('assets/icons/showreel.svg'),
            ),
            ListTile(
              title: const Text('Notifications'),
              onTap: () {
                Navigator.pop(context); // Close the drawer
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) => const NotificationsArtist()));
              },
              leading: const Icon(Icons.notifications),
            ),
            ListTile(
              title: const Text('My Stats'),
              onTap: () {
                Navigator.pop(context); // Close the drawer
                Navigator.of(context)
                    .push(MaterialPageRoute(builder: (context) => Stats()));
              },
              leading: const Icon(Icons.bar_chart),
            ),
            ListTile(
              title: const Text('Settings'),
              onTap: () {
                Navigator.pop(context); // Close the drawer
                Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => const Settings()));
              },
              leading: const Icon(Icons.settings),
            ),
            const Spacer(),
            const Divider(
              color: Colors.grey,
              thickness: 1,
              indent: 16,
              endIndent: 16,
            ),
            Center(
              // Center the logout option
              child: ListTile(
                title: const Text('Logout'),
                onTap: () async {
                  await logout(context);
                },
                leading: const Icon(Icons.logout),
              ),
            ),
          ],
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
//     if (fullName == null && profilePic == null) {
//       _loadProfileData();
//     }
//   }

//   Future<void> _loadProfileData() async {
//     try {
//       final name = await StorageUtil.getArtistName();
//       final pic = await StorageUtil.getArtistProfile();
//       setState(() {
//         fullName = name ?? 'Artist Name'; // Default name if null
//         profilePic = pic; // Store the loaded profilePic
//       });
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
//     return Drawer(
//       child: Column(
//         children: <Widget>[
//           GestureDetector(
//             onTap: () {
//               Navigator.pop(context); // Close the drawer
//               Navigator.of(context).push(MaterialPageRoute(
//                   builder: (context) => ProfileScreen()));
//             },
//             child: DrawerHeader(
//               decoration: const BoxDecoration(
//                 color: Colors.white10,
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.center,
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   CircleAvatar(
//                     radius: 40,
//                     backgroundColor: Colors.grey[200], // Placeholder background color
//                     child: (profilePic != null && profilePic!.isNotEmpty)
//                         ? ClipOval(
//                             child: Image.network(
//                               profilePic!,
//                               fit: BoxFit.cover,
//                               width: 80,
//                               height: 80,
//                               errorBuilder: (BuildContext context, Object error, StackTrace? stackTrace) {
//                                 return SvgPicture.asset(
//                                   'assets/icons/user_icon.svg', // Your default SVG icon
//                                   width: 80,
//                                   height: 80,
//                                 );
//                               },
//                             ),
//                           )
//                         : SvgPicture.asset(
//                             'assets/icons/user_icon.svg', // Default SVG icon
//                             width: 80,
//                             height: 80,
//                           ),
//                   ),
//                   const SizedBox(height: 10),
//                   Text(
//                     fullName ?? 'Loading...',
//                     style: const TextStyle(
//                       color: Colors.black,
//                       fontSize: 18,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           ListTile(
//             title: const Text('Home'),
//             onTap: () {
//               Navigator.pop(context); // Close the drawer
//               Navigator.of(context).push(MaterialPageRoute(
//                   builder: (context) => const HomeScreen()));
//             },
//             leading: const Icon(Icons.home),
//           ),
//           ListTile(
//             title: const Text('Showreel'),
//             onTap: () {
//               Navigator.pop(context); // Close the drawer
//               Navigator.of(context).push(MaterialPageRoute(
//                   builder: (context) => const Reels()));
//             },
//             leading: SvgPicture.asset('assets/icons/showreel.svg'),
//           ),
//           ListTile(
//             title: const Text('Notifications'),
//             onTap: () {
//               Navigator.pop(context); // Close the drawer
//               Navigator.of(context).push(MaterialPageRoute(
//                   builder: (context) => const NotificationsArtist()));
//             },
//             leading: const Icon(Icons.chat),
//           ),
//           ListTile(
//             title: const Text('My Stats'),
//             onTap: () {
//               Navigator.pop(context); // Close the drawer
//               Navigator.of(context).push(MaterialPageRoute(
//                   builder: (context) => Stats()));
//             },
//             leading: const Icon(Icons.bar_chart),
//           ),
//           ListTile(
//             title: const Text('Logout'),
//             onTap: () async {
//               await logout(context);
//             },
//             leading: const Icon(Icons.logout),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class MyDrawerArtist extends StatefulWidget {
//   const MyDrawerArtist({Key? key}) : super(key: key);

//   @override
//   _MyDrawerArtistState createState() => _MyDrawerArtistState();
// }

// class _MyDrawerArtistState extends State<MyDrawerArtist> {
//   late Future<GetArtistData> _profileFuture;
//   final GoogleSignIn _googleSignIn = GoogleSignIn();

//   @override
//   void initState() {
//     super.initState();
//     _profileFuture = _fetchProfileData();
//   }

//   Future<void> logout(BuildContext context) async {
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
//         await StorageUtil.getArtistName();
//         await StorageUtil.removeArtistName();
//       }
//     } catch (e) {
//       throw Exception('Failed to fetch profile: $e');
//     }
//   }

//   Future<GetArtistData> _fetchProfileData() async {
//     try {
//       final artistToken = await StorageUtil.getToken('artist');
//       final profileData =
//           await ApiServicesArtist().getProfile("Token $artistToken");

//       return profileData;
//     } catch (e) {
//       throw Exception('Failed to fetch profile: $e');
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Drawer(
//       child: FutureBuilder<GetArtistData>(
//         future: _profileFuture,
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           } else if (snapshot.hasError) {
//             return Center(child: Text('Error: ${snapshot.error}'));
//           } else if (!snapshot.hasData) {
//             return const Center(child: Text('No profile data available'));
//           } else {
//             GetArtistData profileData = snapshot.data!;
//             return Column(
//               children: <Widget>[
//                 Expanded(
//                   child: ListView(
//                     padding: EdgeInsets.zero,
//                     children: <Widget>[
//                       GestureDetector(
//                         onTap: () {
//                           Navigator.pop(context); // Close the drawer
//                           Navigator.of(context).push(MaterialPageRoute(
//                               builder: (context) => ProfileScreen()));
//                         },
//                         child: DrawerHeader(
//                           decoration: const BoxDecoration(
//                             color: Colors.white10,
//                           ),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.center,
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: [
//                               CachedNetworkImage(
//                                 imageUrl: profileData.profilePic.isNotEmpty
//                                     ? profileData.profilePic
//                                     : '',
//                                 imageBuilder: (context, imageProvider) =>
//                                     CircleAvatar(
//                                   radius: 40,
//                                   backgroundImage: imageProvider,
//                                 ),
//                                 placeholder: (context, url) =>
//                                     const CircleAvatar(
//                                   radius: 40,
//                                   backgroundColor:
//                                       Colors.grey, // Placeholder color
//                                   child: Icon(Icons.person,
//                                       color: Colors
//                                           .white), // Default placeholder icon
//                                 ),
//                                 errorWidget: (context, url, error) =>
//                                     CircleAvatar(
//                                   radius: 40,
//                                   backgroundColor: Colors.grey, // Error color
//                                   child: SvgPicture.asset(
//                                       'assets/icons/user_icon.svg'), // Default error icon
//                                 ),
//                               ),
//                               const SizedBox(height: 10),
//                               Text(
//                                 profileData.fullname,
//                                 style: const TextStyle(
//                                   color: Colors.black,
//                                   fontSize: 18,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                       ListTile(
//                         title: const Text('Home'),
//                         onTap: () {
//                           Navigator.pop(context); // Close the drawer
//                           Navigator.of(context).push(MaterialPageRoute(
//                               builder: (context) => const HomeScreen()));
//                         },
//                         leading: const Icon(Icons.home),
//                       ),
//                       ListTile(
//                         title: const Text('Showreel'),
//                         onTap: () {
//                           Navigator.pop(context); // Close the drawer
//                           Navigator.of(context).push(MaterialPageRoute(
//                               builder: (context) => const Reels()));
//                         },
//                         leading: SvgPicture.asset('assets/icons/showreel.svg'),
//                       ),
//                       ListTile(
//                         title: const Text('Notifications'),
//                         onTap: () {
//                           Navigator.pop(context); // Close the drawer
//                           Navigator.of(context).push(MaterialPageRoute(
//                               builder: (context) =>
//                                   const NotificationsArtist()));
//                         },
//                         leading: const Icon(Icons.chat),
//                       ),
//                       ListTile(
//                         title: const Text('My Stats'),
//                         onTap: () {
//                           Navigator.pop(context); // Close the drawer
//                           Navigator.of(context).push(MaterialPageRoute(
//                               builder: (context) => const Stats()));
//                         },
//                         leading: const Icon(Icons.analytics),
//                       ),
//                       ListTile(
//                         title: const Text('Settings'),
//                         onTap: () {
//                           Navigator.pop(context); // Close the drawer
//                           Navigator.of(context).push(MaterialPageRoute(
//                               builder: (context) => const Settings()));
//                         },
//                         leading: const Icon(Icons.settings),
//                       ),
//                     ],
//                   ),
//                 ),
//                 ListTile(
//                   title: const Text(
//                     'Logout',
//                     style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
//                   ),
//                   onTap: () {
//                     logout(context);
//                   },
//                   leading: const Icon(Icons.logout),
//                 ),
//                 const SizedBox(height: 20),
//               ],
//             );
//           }
//         },
//       ),
//     );
//   }
// }
