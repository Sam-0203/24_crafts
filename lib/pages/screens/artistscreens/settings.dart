import 'package:casting/pages/screens/artistscreens/home_screen.dart';
import 'package:casting/pages/screens/artistscreens/my_drawer_artist.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:casting/model/coremodel/delete_model.dart';
import 'package:casting/pages/splash/user_selection_screen.dart';
import 'package:casting/utils/appclear.dart';
import 'package:casting/utils/appdialog.dart';
import 'package:casting/utils/drawerscreenbase.dart';
import 'package:casting/utils/sealed_class.dart';
import 'package:casting/utils/snackbar.dart';
import 'package:casting/viewmodel/core_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';

class Settings extends StatefulWidget {
  const Settings({super.key});

  @override
  State<Settings> createState() => _SettingsState();
}

class _SettingsState extends State<Settings> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();
  bool _hasToken = false;

  @override
  void initState() {
    super.initState();
    _checkToken();
  }

  Future<void> _checkToken() async {
    final token = await StorageUtil.getToken('artist');

    if (!mounted) return;

    setState(() {
      _hasToken = token != null && token.isNotEmpty;
    });
  }

  @override
  Widget build(BuildContext context) {
    return DrawerScreenBase(
      home: const HomeScreen(),
      child: Scaffold(
        key: _scaffoldKey,
        drawer: MyDrawerArtist(),
        body: Stack(
          children: [
            Positioned(
              bottom: 0,
              right: 0,
              left: 0,
              child: SvgPicture.asset(
                'assets/images/setting_bg.svg',
                fit: BoxFit.fitWidth,
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 12, top: 8),
                    child: Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.menu),
                          onPressed: () =>
                              _scaffoldKey.currentState?.openDrawer(),
                        ),
                        const SizedBox(width: 4),
                        const Text(
                          'Settings',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 24, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildTextWithLine('Privacy & Policies', Colors.black),
                        const SizedBox(height: 20),
                        _buildTextWithLine('Terms & Conditions', Colors.black),
                        const SizedBox(height: 20),
                        if (_hasToken)
                          InkWell(
                            onTap: () async {
                              final confirmed = await AppDialog.confirm(
                                  context: context,
                                  title: 'Delete Account',
                                  message:
                                      'Are you sure you want to delete your account permanently?\n\n'
                                      'This action will remove your account and all associated data.',
                                  confirmText: 'Delete',
                                  confirmTextColor: Colors.white,
                                  confirmColor: Colors.red,
                                  cancelText: 'Cancel');

                              if (confirmed == true) {
                                _deleteAccount(context); // ✅ now works
                              }
                            },
                            child: _buildTextWithLine(
                                'Delete Account', Colors.red),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final vm = Provider.of<CoreViewModel>(context, listen: false);

    try {
      // Call delete API
      await vm.deleteArtist(); // or deleteArtist()

      final state = vm.deleteState;

      if (state is ApiSuccess<DeleteModel>) {
        final response = state.data;
        debugPrint('Delete account response: $response');

        // Clear local storage
        await AppClear.clearAll();

        if (!context.mounted) return;

        // Navigate to login screen
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const UserSelctionScreen()),
          (_) => false,
        );

        // Show success message
        showCustomSnackBar(context, 'Account deleted successfully');

        // Reset delete state
        vm.clearDeleteState();
      } else if (state is ApiError<DeleteModel>) {
        if (!context.mounted) return;
        showCustomSnackBar(context, '${state.message}');
      }
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong: $e')),
      );
    }
  }

  /// Clear delete state (reset to initial)

  Widget _buildTextWithLine(String text, Color? color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(text, style: TextStyle(fontSize: 14, color: color)),
        const Divider(height: 12),
      ],
    );
  }
}
