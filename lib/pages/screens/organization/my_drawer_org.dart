import 'package:cached_network_image/cached_network_image.dart';
import 'package:casting/service/apiservice/apiservices_categories.dart';
import 'package:casting/service/apiservice/apiservices_org.dart';
import 'package:casting/pages/screens/organization/home_screen_org.dart';
import 'package:casting/pages/screens/organization/liked_profile_page.dart';
import 'package:casting/pages/screens/organization/new_post.dart';
import 'package:casting/pages/screens/organization/notifications_org.dart';
import 'package:casting/pages/screens/organization/profiles_org.dart';
import 'package:casting/pages/screens/organization/settings_org.dart';
import 'package:casting/pages/splash/user_selection_screen.dart';
import 'package:casting/repository/core_repo.dart';
import 'package:casting/utils/appclear.dart';
import 'package:casting/utils/appdialog.dart';
import 'package:casting/utils/drawerscreenbase.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:casting/viewmodel/core_viewmodel.dart';
import 'package:casting/widgets/organization_login_required_alert_box.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class OrgNavigationState {
  static String current = "home";
}

class MyDrawerOrg extends StatefulWidget {
  final GlobalKey<ScaffoldState> scaffoldKey;

  const MyDrawerOrg({Key? key, required this.scaffoldKey}) : super(key: key);

  @override
  State<MyDrawerOrg> createState() => _MyDrawerOrgState();
}

class _MyDrawerOrgState extends State<MyDrawerOrg> {
  String _orgName = 'Organization Name';
  String _profilePicUrl = '';

  bool _isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    final token = await StorageUtil.getToken('organization');

    // ❌ NO TOKEN
    if (token == null || token.isEmpty) {
      if (!mounted) return;

      setState(() {
        _isLoggedIn = false;
        _orgName = '';
        _profilePicUrl = '';
      });

      return;
    }

    // ✅ TOKEN EXISTS
    _isLoggedIn = true;

    final name = await StorageUtil.getOrgName();
    final pic = await StorageUtil.getOrgProfile();

    if (!mounted) return;

    setState(() {
      _orgName = name ?? '';
      _profilePicUrl = pic ?? '';
    });
  }

  Future<void> logoutOrg(BuildContext context) async {
    try {
      final token = await StorageUtil.getToken('organization');
      if (token != null && token.isNotEmpty) {
        await ApiServiceOrg().orgLogout('Token $token');
      }
    } catch (e) {
      debugPrint('Remote logout failed: $e');
    } finally {
      await AppClear.clearSession();

      if (!context.mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const UserSelctionScreen()),
        (_) => false,
      );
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
                  screenName: 'home',
                ),
                _buildTile(
                  context,
                  title: 'Liked Profiles',
                  icon: Icons.favorite,
                  page: const LikedProfilePage(),
                  screenName: 'liked profiles',
                ),
                _buildTile(
                  context,
                  title: 'New Post',
                  icon: Icons.post_add,
                  page: const NewPost(),
                  screenName: 'new post',
                ),
                _buildTile(
                  context,
                  title: 'Notification',
                  icon: Icons.notifications,
                  page: const NotificationsOrg(),
                  screenName: 'notifications',
                ),
                ListTile(
                  leading: const Icon(Icons.settings),
                  title: const Text('Settings'),
                  onTap: () {
                    if (OrgNavigationState.current == "settings") {
                      Navigator.pop(context);
                      return;
                    }

                    OrgNavigationState.current = "settings";

                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChangeNotifierProvider(
                          create: (_) => CoreViewModel(
                            CoreRepository(ApiServicesCategories()),
                          ),
                          child: const SettingsOrg(),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          if (_isLoggedIn) Divider(),
          if (_isLoggedIn)
            Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewPadding.bottom,
              ),
              child: ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text(
                  'Logout',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.red),
                ),
                onTap: () async {
                  final confirmed = await AppDialog.confirm(
                      context: context,
                      title: 'Logout',
                      message: 'Are you sure you want to logout?',
                      cancelText: 'Cancel',
                      confirmText: 'Logout',
                      confirmColor: Colors.orange,
                      confirmTextColor: Colors.white,
                      cancelColor: Colors.black);

                  if (confirmed == true) {
                    logoutOrg(context);
                  }
                },
              ),
            ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final token = await StorageUtil.getToken('organization');

        // ❌ NO TOKEN
        if (token == null || token.isEmpty) {
          await LoginRequiredAlertBox.show(context);

          return;
        }

        // ✅ TOKEN EXISTS
        Navigator.pop(context);

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const ProfilesOrg(),
          ),
        );
      },
      child: DrawerHeader(
        margin: EdgeInsets.zero, // remove default bottom gap
        padding:
            const EdgeInsets.symmetric(horizontal: 20), // ✅ left & right space
        decoration: const BoxDecoration(color: Colors.white10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 40,
              backgroundColor: Colors.grey.shade200,
              child: ClipOval(
                child: Image.network(
                  _profilePicUrl.isNotEmpty ? _profilePicUrl : '',
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,

                  // loading
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return const Icon(Icons.person,
                        size: 30, color: Colors.grey);
                  },

                  // error
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(Icons.person,
                        size: 30, color: Colors.grey);
                  },
                ),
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
    required String screenName,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      onTap: () async {
        final token = await StorageUtil.getToken('organization');

        // ❌ BLOCK ALL EXCEPT HOME
        if ((token == null || token.isEmpty) && page is! HomeScreenOrg) {
          await LoginRequiredAlertBox.show(context);

          return;
        }

        // 🔥 Prevent re-navigation
        if (OrgNavigationState.current == screenName) {
          Navigator.pop(context);
          return;
        }

        OrgNavigationState.current = screenName;

        Navigator.pop(context);

        if (page is HomeScreenOrg) {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => page),
            (_) => false,
          );
        } else {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => DrawerScreenBase(
                home: const HomeScreenOrg(),
                child: page,
              ),
            ),
          );
        }
      },
    );
  }
}
