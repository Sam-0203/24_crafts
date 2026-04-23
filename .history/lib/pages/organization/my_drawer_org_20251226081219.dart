import 'package:cached_network_image/cached_network_image.dart';
import 'package:casting/pages/apiservice/apiservices_org.dart';
import 'package:casting/pages/model/orgmodel/get_org_profile_data.dart';
import 'package:casting/pages/organization/home_screen_org.dart';
import 'package:casting/pages/organization/liked_profile_page.dart';
import 'package:casting/pages/organization/new_post.dart';
import 'package:casting/pages/organization/notifications_org.dart';
import 'package:casting/pages/organization/profiles_org.dart';
import 'package:casting/pages/organization/settings_org.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

// class MyDrawerOrg extends StatefulWidget {
//   final GlobalKey<ScaffoldState> scaffoldKey;

//   const MyDrawerOrg({required this.scaffoldKey});

//   @override
//   _MyDrawerOrgState createState() => _MyDrawerOrgState();
// }

// class _MyDrawerOrgState extends State<MyDrawerOrg> {
//   late Future<GetOrgProfileData> futureProfileData;

//   @override
//   void initState() {
//     super.initState();
//     futureProfileData = _fetchProfileData();
//   }

//   Future<void> logout(BuildContext context) async {
//     try {
//       final orgToken = await StorageUtil.getToken('organization');
//       await ApiServiceOrg().orgLogout(context, 'Token $orgToken');
//     } catch (e) {
//       throw Exception('Failed to logout: $e');
//     }
//   }

//   Future<GetOrgProfileData> _fetchProfileData() async {
//     try {
//       final orgToken = await StorageUtil.getToken('organization');
//       final profileData =
//           await ApiServiceOrg().getOrgProfile("Token $orgToken");

//       return profileData;
//     } catch (e) {
//       throw Exception('Failed to fetch profile: $e');
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Drawer(
//       child: Column(
//         children: <Widget>[
//           Expanded(
//             child: ListView(
//               padding: EdgeInsets.zero,
//               children: <Widget>[
//                 FutureBuilder<GetOrgProfileData>(
//                   future: futureProfileData,
//                   builder: (BuildContext context,
//                       AsyncSnapshot<GetOrgProfileData> snapshot) {
//                     if (snapshot.connectionState == ConnectionState.waiting) {
//                       return DrawerHeader(
//                           decoration: const BoxDecoration(
//                             color: Colors.white10,
//                           ),
//                           child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.center,
//                               mainAxisAlignment: MainAxisAlignment.center,
//                               children: [
//                                 CircleAvatar(
//                                   radius: 40,
//                                   backgroundColor: Colors
//                                       .grey, // Placeholder background color
//                                   child: SvgPicture.asset(
//                                     'assets/icons/user_icon.svg', // Placeholder user icon
//                                     fit: BoxFit.cover,
//                                   ),
//                                 ),
//                               ]));
//                     } else if (snapshot.hasError) {
//                       return DrawerHeader(
//                         decoration: const BoxDecoration(
//                           color: Colors.white10,
//                         ),
//                         child: Center(
//                             child: Text('Error: ${snapshot.error.toString()}')),
//                       );
//                     } else if (snapshot.hasData) {
//                       final profile = snapshot.data!;
//                       final orgName =
//                           profile.data.fullname ?? 'Organization Name';
//                       final profilePicUrl = profile.data.profilePic;

//                       return GestureDetector(
//                         onTap: () {
//                           Navigator.pop(context); // Close the drawer
//                           Navigator.of(context).push(MaterialPageRoute(
//                               builder: (context) => const ProfilesOrg()));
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
//                                 imageUrl: profilePicUrl.isNotEmpty
//                                     ? profile.data.profilePic
//                                     : '', // Provide the URL if available
//                                 imageBuilder: (context, imageProvider) =>
//                                     CircleAvatar(
//                                   radius: 40,
//                                   backgroundImage:
//                                       imageProvider, // The actual image once loaded
//                                 ),
//                                 placeholder: (context, url) => CircleAvatar(
//                                   radius: 40,
//                                   backgroundColor: Colors.grey[
//                                       200], // Placeholder background color
//                                   child: SvgPicture.asset(
//                                     'assets/icons/user_icon.svg', // Placeholder icon or asset
//                                     fit: BoxFit.cover,
//                                   ),
//                                 ),
//                                 errorWidget: (context, url, error) =>
//                                     CircleAvatar(
//                                   radius: 40,
//                                   backgroundColor: Colors.grey[200],
//                                   child: const Icon(
//                                     Icons.error,
//                                     color: Colors.red,
//                                   ), // Fallback icon in case of error
//                                 ),
//                               ),
//                               const SizedBox(height: 10),
//                               Text(
//                                 orgName,
//                                 style: const TextStyle(
//                                   color: Colors.black,
//                                   fontSize: 18,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       );
//                     } else {
//                       return const DrawerHeader(
//                         decoration: BoxDecoration(
//                           color: Colors.white10,
//                         ),
//                         child: Center(child: Text('No organization data')),
//                       );
//                     }
//                   },
//                 ),


// class MyDrawerOrg extends StatefulWidget {
//   final GlobalKey<ScaffoldState> scaffoldKey;

//   const MyDrawerOrg({required this.scaffoldKey});

//   @override
//   _MyDrawerOrgState createState() => _MyDrawerOrgState();
// }

// class _MyDrawerOrgState extends State<MyDrawerOrg> {
//   String? orgName;
//   String? profilePicUrl;
//   bool isDataFetched = false; 

//   @override
//   void initState() {
//     super.initState();
//     fetchProfileData();
//   }

//   Future<void> logout(BuildContext context) async {
//     try {
//       final orgToken = await StorageUtil.getToken('organization');
//       await ApiServiceOrg().orgLogout(context, 'Token $orgToken');
//     } catch (e) {
//       throw Exception('Failed to logout: $e');
//     }
//   }

//    Future<void> fetchProfileData() async {
//     if (!isDataFetched) { // Only fetch if data has not been fetched yet
//       orgName = await StorageUtil.getOrgName() ?? 'Organization Name';
//       profilePicUrl = await StorageUtil.getOrgProfile() ?? '';
//       setState(() {
//         isDataFetched = true; // Mark data as fetched
//       });
//     }
//   }

//   // Future<void> fetchProfileData() async {
//   //   // Fetch the organization name and profile picture URL from storage
//   //   orgName = await StorageUtil.getOrgName() ?? 'Organization Name';
//   //   profilePicUrl = await StorageUtil.getOrgProfile() ??
//   //       ''; // Assuming you have a method to get profile pic URL from storage
//   //   setState(() {}); // Update the UI
//   // }

//   @override
//   Widget build(BuildContext context) {
//     return Drawer(
//       child: Column(
//         children: <Widget>[
//           Expanded(
//             child: ListView(
//               padding: EdgeInsets.zero,
//               children: <Widget>[
//                 GestureDetector(
//                   onTap: () {
//                     Navigator.pop(context); // Close the drawer
//                     Navigator.of(context).push(MaterialPageRoute(
//                         builder: (context) => const ProfilesOrg()));
//                   },
//                   child: DrawerHeader(
//                     decoration: const BoxDecoration(
//                       color: Colors.white10,
//                     ),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.center,
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         CachedNetworkImage(
//                           imageUrl: profilePicUrl != null &&
//                                   profilePicUrl!.isNotEmpty
//                               ? profilePicUrl!
//                               : 'https://example.com/default_profile_pic.png',

//                           // Provide the URL if available
//                           imageBuilder: (context, imageProvider) =>
//                               CircleAvatar(
//                             radius: 40,
//                             backgroundImage:
//                                 imageProvider, // The actual image once loaded
//                           ),
//                           placeholder: (context, url) => CircleAvatar(
//                             radius: 40,
//                             backgroundColor: Colors
//                                 .grey[200], // Placeholder background color
//                             child: SvgPicture.asset(
//                               'assets/icons/user_icon.svg', // Placeholder icon or asset
//                               fit: BoxFit.cover,
//                             ),
//                           ),
//                           errorWidget: (context, url, error) => CircleAvatar(
//                             radius: 40,
//                             backgroundColor: Colors.grey[200],
//                             child: const Icon(
//                               Icons.error,
//                               color: Colors.red,
//                             ), // Fallback icon in case of error
//                           ),
//                         ),
//                         const SizedBox(height: 10),
//                         Text(
//                           orgName ?? 'Organization Name',
//                           style: const TextStyle(
//                             color: Colors.black,
//                             fontSize: 18,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//                 ListTile(
//                   title: const Text('Home'),
//                   onTap: () {
//                     Navigator.pop(context); // Close the drawer
//                     Navigator.of(context).push(MaterialPageRoute(
//                         builder: (context) => HomeScreenOrg()));
//                   },
//                   leading: const Icon(Icons.home),
//                 ),
//                 ListTile(
//                   title: const Text('Liked Profiles'),
//                   onTap: () {
//                     Navigator.pop(context); // Close the drawer
//                     Navigator.of(context).push(MaterialPageRoute(
//                         builder: (context) => const LikedProfilePage()));
//                   },
//                   leading: const Icon(Icons.favorite),
//                 ),
//                 ListTile(
//                   title: const Text('New Post'),
//                   onTap: () {
//                     Navigator.pop(context); // Close the drawer
//                     Navigator.of(context).push(MaterialPageRoute(
//                         builder: (context) => const NewPost()));
//                   },
//                   leading: const Icon(Icons.post_add),
//                 ),
//                 ListTile(
//                   title: const Text('Notification'),
//                   onTap: () {
//                     Navigator.pop(context); // Close the drawer
//                     Navigator.of(context).push(MaterialPageRoute(
//                         builder: (context) => const NotificationsOrg()));
//                   },
//                   leading: const Icon(Icons.notifications),
//                 ),
//                 ListTile(
//                   title: const Text('Settings'),
//                   onTap: () {
//                     Navigator.pop(context); // Close the drawer
//                     Navigator.of(context).push(MaterialPageRoute(
//                         builder: (context) => const SettingsOrg()));
//                   },
//                   leading: const Icon(Icons.settings),
//                 ),
//               ],
//             ),
//           ),
//           ListTile(
//             title: const Text(
//               'Logout',
//               style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
//             ),
//             onTap: () {
//               logout(context);
//             },
//             leading: const Icon(Icons.logout),
//           ),
//           const SizedBox(height: 20),
//         ],
//       ),
//     );
//   }
// }

class MyDrawerOrg extends StatefulWidget {
  final GlobalKey<ScaffoldState> scaffoldKey;

  const MyDrawerOrg({Key? key, required this.scaffoldKey}) : super(key: key);

  @override
  State<MyDrawerOrg> createState() => _MyDrawerOrgState();
}

class _MyDrawerOrgState extends State<MyDrawerOrg> {
  String _orgName = 'Organization Name';
  String _profilePicUrl = '';

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    final name = await StorageUtil.getOrgName();
    final pic = await StorageUtil.getOrgProfile();

    if (!mounted) return;

    setState(() {
      _orgName = name ?? 'Organization Name';
      _profilePicUrl = pic ?? '';
    });
  }

  Future<void> _logout(BuildContext context) async {
    try {
      final orgToken = await StorageUtil.getToken('organization');
      await ApiServiceOrg().orgLogout(context, 'Token $orgToken');
    } catch (_) {
      // Silent fail – UX unchanged as requested
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildHeader(context),
                _buildTile(
                  context,
                  title: 'Home',
                  icon: Icons.home,
                  page: HomeScreenOrg(),
                ),
                _buildTile(
                  context,
                  title: 'Liked Profiles',
                  icon: Icons.favorite,
                  page: const LikedProfilePage(),
                ),
                _buildTile(
                  context,
                  title: 'New Post',
                  icon: Icons.post_add,
                  page: const NewPost(),
                ),
                _buildTile(
                  context,
                  title: 'Notification',
                  icon: Icons.notifications,
                  page: const NotificationsOrg(),
                ),
                _buildTile(
                  context,
                  title: 'Settings',
                  icon: Icons.settings,
                  page: const SettingsOrg(),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text(
              'Logout',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            onTap: () => _logout(context),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ProfilesOrg()),
        );
      },
      child: DrawerHeader(
        decoration: const BoxDecoration(color: Colors.white10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CachedNetworkImage(
              imageUrl: _profilePicUrl.isNotEmpty ? _profilePicUrl : '',
              imageBuilder: (_, imageProvider) => CircleAvatar(
                radius: 40,
                backgroundImage: imageProvider,
              ),
              placeholder: (_, __) => CircleAvatar(
                radius: 40,
                backgroundColor: Colors.grey.shade200,
                child: const Icon(Icons.person, size: 30, color: Colors.grey),
              ),
              errorWidget: (_, __, ___) => CircleAvatar(
                radius: 40,
                backgroundColor: Colors.grey.shade200,
                child: const Icon(Icons.person, size: 30, color: Colors.grey),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _orgName,
              style: const TextStyle(fontSize: 18, color: Colors.black),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTile(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Widget page,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      onTap: () {
        Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => page),
        );
      },
    );
  }
}

