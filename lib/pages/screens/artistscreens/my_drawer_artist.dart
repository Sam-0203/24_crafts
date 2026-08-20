import 'package:casting/pages/screens/artistscreens/login_screen.dart';
import 'package:casting/service/apiservice/apiservices_artist.dart';
import 'package:casting/service/apiservice/apiservices_categories.dart';
import 'package:casting/pages/screens/artistscreens/home_screen.dart';
import 'package:casting/pages/screens/artistscreens/notifications_artist.dart';
import 'package:casting/pages/screens/artistscreens/profile_screen.dart';
import 'package:casting/pages/screens/artistscreens/reels.dart';
import 'package:casting/pages/screens/artistscreens/settings.dart';
import 'package:casting/pages/screens/artistscreens/stats.dart';
import 'package:casting/pages/splash/user_selection_screen.dart';
import 'package:casting/repository/core_repo.dart';
import 'package:casting/utils/appclear.dart';
import 'package:casting/utils/appdialog.dart';
import 'package:casting/utils/drawerscreenbase.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:casting/viewmodel/core_viewmodel.dart';
import 'package:casting/widgets/artist_login_required_alert_box.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

class NavigationState {
  static String current = "home";
}

class MyDrawerArtist extends StatefulWidget {
  const MyDrawerArtist({Key? key}) : super(key: key);

  @override
  State<MyDrawerArtist> createState() => _MyDrawerArtistState();
}

class _MyDrawerArtistState extends State<MyDrawerArtist> {
  String? _profilePic;
  String? _fullName;

  bool _isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    try {
      final token = await StorageUtil.getToken('artist');
      // if (token == null || token.isEmpty) {
      //   ArtistCache.clear();
      //   if (!mounted) return;
      //   setState(() {
      //     _fullName = null;
      //     _profilePic = null;
      //   });
      //   return;
      // }

      if (token == null || token.isEmpty) {
        ArtistCache.clear();

        if (!mounted) return;

        setState(() {
          _isLoggedIn = false;
          _fullName = null;
          _profilePic = null;
        });

        return;
      }
      _isLoggedIn = true;

      // Use in-memory cache first when available.
      if (ArtistCache.token == token &&
          ArtistCache.name != null &&
          ArtistCache.profilePic != null) {
        setState(() {
          _fullName = ArtistCache.name;
          _profilePic = ArtistCache.profilePic;
        });
        return;
      }

      final profileData = await ApiServicesArtist().getProfile('Token $token');
      if (!mounted) return;

      final name = profileData.fullname.isNotEmpty
          ? profileData.fullname
          : 'Artist Name';
      final pic = profileData.profilePic;

      ArtistCache.token = token;
      ArtistCache.name = name;
      ArtistCache.profilePic = pic;

      setState(() {
        _fullName = name;
        _profilePic = pic;
      });
    } catch (e) {
      debugPrint('Profile load failed: $e');
    }
  }

  Future<void> logoutArtist(BuildContext context) async {
    try {
      final token = await StorageUtil.getToken('artist');
      if (token != null && token.isNotEmpty) {
        await ApiServicesArtist().logout(context, 'Token $token');
      }
    } catch (e) {
      debugPrint('Remote logout failed: $e');
    } finally {
      await AppClear.clearSession();
      ArtistCache.clear();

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
    final drawerWidth = MediaQuery.of(context).size.width * 0.70;

    return SizedBox(
      width: drawerWidth,
      child: Drawer(
        child: Column(
          children: [
            GestureDetector(
              onTap: () async {
                final token = await StorageUtil.getToken('artist');

                // ❌ NO TOKEN
                if (token == null || token.isEmpty) {
                  if (!mounted) return;

                  await LoginRequiredAlertBox.show(context);

                  return;
                }

                // ✅ TOKEN EXISTS
                Navigator.pop(context);

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProfileScreen(),
                  ),
                );
              },
              child: DrawerHeader(
                decoration: const BoxDecoration(color: Colors.white10),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    /// Avatar with proper image display
                    CircleAvatar(
                      radius: 40,
                      backgroundColor: Colors.grey[200],
                      child: ClipOval(
                        child: Image.network(
                          _profilePic ?? '',
                          width: 80,
                          height: 80,
                          fit: BoxFit.cover,

                          // loading indicator
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return const Icon(
                              Icons.person,
                              size: 50,
                              color: Colors.grey,
                            );
                          },

                          // error handling
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(
                              Icons.person,
                              size: 50,
                              color: Colors.grey,
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _fullName ?? '',
                      style: const TextStyle(
                        fontSize: 18,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _drawerItem(
              icon: Icons.home,
              title: 'Home',
              onTap: () => _navigate(context, const HomeScreen(), 'home'),
            ),
            _drawerItem(
              iconWidget: SvgPicture.asset(
                'assets/icons/showreel.svg',
                width: 22,
                height: 22,
              ),
              title: 'Showreel',
              onTap: () => _navigate(context, const Reels(), 'reels'),
            ),
            _drawerItem(
              icon: Icons.notifications,
              title: 'Notifications',
              onTap: () => _navigate(
                  context, const NotificationsArtist(), 'notifications'),
            ),
            _drawerItem(
              icon: Icons.bar_chart,
              title: 'My Stats',
              onTap: () => _navigate(context, Stats(), 'stats'),
            ),
            _drawerItem(
              icon: Icons.settings,
              title: 'Settings',
              onTap: () => _navigate(
                context,
                ChangeNotifierProvider(
                  create: (_) => CoreViewModel(
                    CoreRepository(ApiServicesCategories()),
                  ),
                  child: const Settings(),
                ),
                'settings',
              ),
            ),
            const Spacer(),
            if (_isLoggedIn) const Divider(indent: 16, endIndent: 16),
            if (_isLoggedIn)
              Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewPadding.bottom, // 🔥
                ),
                child: ListTile(
                  leading: const Icon(Icons.logout, color: Colors.red),
                  title: const Text('Logout',
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Colors.red)),
                  onTap: () async {
                    final confirmed = await AppDialog.confirm(
                        context: context,
                        title: 'Logout',
                        message: 'Are you sure you want to logout?',
                        confirmText: 'Logout',
                        confirmColor: Colors.orange,
                        confirmTextColor: Colors.white,
                        cancelText: 'Cancel');

                    if (confirmed == true) {
                      // Clear artist cache
                      // ArtistCache.name = null;
                      // ArtistCache.profilePic = null;

                      logoutArtist(context);
                    }
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  // void _navigate(BuildContext context, Widget page, String screenName) {
  //   // 🔥 Prevent re-navigation
  //   if (NavigationState.current == screenName) {
  //     Navigator.pop(context); // just close drawer
  //     return;
  //   }

  //   NavigationState.current = screenName;
  //   Navigator.pop(context);

  //   if (page is HomeScreen) {
  //     Navigator.pushAndRemoveUntil(
  //       context,
  //       MaterialPageRoute(builder: (_) => page),
  //       (_) => false,
  //     );
  //   } else {
  //     Navigator.push(
  //       context,
  //       MaterialPageRoute(
  //         builder: (_) => DrawerScreenBase(
  //           home: const HomeScreen(),
  //           child: page,
  //         ),
  //       ),
  //     );
  //   }
  // }

  void _navigate(
    BuildContext context,
    Widget page,
    String screenName,
  ) async {
    // ✅ CHECK TOKEN
    final token = await StorageUtil.getToken('artist');

    // ❌ IF TOKEN NOT EXISTS
    if ((token == null || token.isEmpty) &&
        screenName != 'home' &&
        screenName != 'settings') {
      await LoginRequiredAlertBox.show(context);

      return;
    }

    // 🔥 Prevent re-navigation
    if (NavigationState.current == screenName) {
      Navigator.pop(context);
      return;
    }

    NavigationState.current = screenName;

    Navigator.pop(context);

    // ✅ HOME SCREEN
    if (page is HomeScreen) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => page),
        (_) => false,
      );
    }

    // ✅ OTHER SCREENS
    else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => DrawerScreenBase(
            home: const HomeScreen(),
            child: page,
          ),
        ),
      );
    }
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
}

class ArtistCache {
  static String? token;
  static String? name;
  static String? profilePic;

  static void clear() {
    token = null;
    name = null;
    profilePic = null;
  }
}
