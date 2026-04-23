import 'package:cached_network_image/cached_network_image.dart';
import 'package:casting/pages/apiservice/apiservices_artist.dart';
import 'package:casting/pages/apiservice/apiservices_categories.dart';
import 'package:casting/pages/artistscreens/home_screen.dart';
import 'package:casting/pages/artistscreens/notifications_artist.dart';
import 'package:casting/pages/artistscreens/profile_screen.dart';
import 'package:casting/pages/artistscreens/reels.dart';
import 'package:casting/pages/artistscreens/settings.dart';
import 'package:casting/pages/artistscreens/stats.dart';
import 'package:casting/pages/user_selection_screen.dart';
import 'package:casting/repository/core_repo.dart';
import 'package:casting/utils/appclear.dart';
import 'package:casting/utils/appdialog.dart';
import 'package:casting/utils/drawerscreenbase.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:casting/viewmodel/core_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_sign_in/google_sign_in.dart';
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

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    try {
      // Use cache first
      if (ArtistCache.name != null || ArtistCache.profilePic != null) {
        setState(() {
          _fullName = ArtistCache.name;
          _profilePic = ArtistCache.profilePic;
        });
        return;
      }

      // Load from storage only once
      final name = await StorageUtil.getArtistName();
      final pic = await StorageUtil.getArtistProfile();

      ArtistCache.name = name;
      ArtistCache.profilePic = pic;

      if (!mounted) return;

      setState(() {
        _fullName = name ?? 'Artist Name';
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
      ArtistCache.name = null;
      ArtistCache.profilePic = null;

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
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => ProfileScreen()),
                );
              },
              child: DrawerHeader(
                decoration: const BoxDecoration(color: Colors.white10),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    /// Avatar (NO background)
                    CircleAvatar(
                      radius: 35,
                      backgroundColor: Colors.transparent,
                      child: (_profilePic != null && _profilePic!.isNotEmpty)
                          ? ClipOval(
                              child: CachedNetworkImage(
                                imageUrl: _profilePic!,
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
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChangeNotifierProvider(
                      create: (_) => CoreViewModel(
                          CoreRepository(ApiServicesCategories())),
                      child: const Settings(),
                    ),
                  ),
                );
              },
            ),
            const Spacer(),
            const Divider(indent: 16, endIndent: 16),
            Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewPadding.bottom, // 🔥
              ),
              child: ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Logout'),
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

  void _navigate(BuildContext context, Widget page, String screenName) {
    // 🔥 Prevent re-navigation
    if (NavigationState.current == screenName) {
      Navigator.pop(context); // just close drawer
      return;
    }

    NavigationState.current = screenName;
    Navigator.pop(context);

    if (page is HomeScreen) {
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
  static String? name;
  static String? profilePic;
}
