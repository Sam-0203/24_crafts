import 'package:cached_network_image/cached_network_image.dart';
import 'package:casting/pages/apiservice/apiservices_org.dart';
import 'package:casting/pages/organization/home_screen_org.dart';
import 'package:casting/pages/organization/liked_profile_page.dart';
import 'package:casting/pages/organization/new_post.dart';
import 'package:casting/pages/organization/notifications_org.dart';
import 'package:casting/pages/organization/profiles_org.dart';
import 'package:casting/pages/organization/settings_org.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:flutter/material.dart';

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
          Divider(),
          Padding(
            padding: EdgeInsets.only( bottom: MediaQuery.of(context).viewPadding.bottom,),
            child: ListTile(
              leading: const Icon(Icons.logout),
              title: const Text(
                'Logout',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              onTap: () => _logout(context),
            ),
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
