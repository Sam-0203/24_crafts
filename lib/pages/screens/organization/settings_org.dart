import 'package:casting/model/coremodel/delete_model.dart';
import 'package:casting/pages/screens/organization/home_screen_org.dart';
import 'package:casting/pages/screens/organization/my_drawer_org.dart';
import 'package:casting/pages/splash/user_selection_screen.dart';
import 'package:casting/utils/appclear.dart';
import 'package:casting/utils/appdialog.dart';
import 'package:casting/utils/drawerscreenbase.dart';
import 'package:casting/utils/sealed_class.dart';
import 'package:casting/utils/snackbar.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:casting/viewmodel/core_viewmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';

class SettingsOrg extends StatefulWidget {
  const SettingsOrg({super.key});

  @override
  State<SettingsOrg> createState() => _SettingsOrgState();
}

class _SettingsOrgState extends State<SettingsOrg> {
  bool _isLoggedIn = false;

  @override
  void initState() {
    super.initState();
    _checkLogin();
  }

  Future<void> _checkLogin() async {
    final token = await StorageUtil.getToken('organization');

    if (!mounted) return;

    setState(() {
      _isLoggedIn = token != null && token.isNotEmpty;
    });
  }

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

    return DrawerScreenBase(
      home: const HomeScreenOrg(),
      child: Scaffold(
        key: _scaffoldKey,
        drawer: MyDrawerOrg(scaffoldKey: _scaffoldKey),
        body: SafeArea(
          child: Stack(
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
                          _buildTextWithLine(
                              'Privacy & Policies', Colors.black),
                          const SizedBox(height: 20),
                          _buildTextWithLine(
                              'Terms & Conditions', Colors.black),
                          const SizedBox(height: 20),
                          if (_isLoggedIn)
                            InkWell(
                              onTap: () async {
                                final confirmed = await AppDialog.confirm(
                                  context: context,
                                  title: 'Delete Account',
                                  message:
                                      'Are you sure you want to delete your account permanently?\n\n'
                                      'This action will remove your account and all associated data.',
                                  cancelText: 'Cancel',
                                  confirmText: 'Delete',
                                  confirmColor: Colors.red,
                                );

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
      ),
    );
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final vm = Provider.of<CoreViewModel>(context, listen: false);

    try {
      // Call deleteOrg() and wait for the API response
      await vm.deleteOrg();

      final state = vm.deleteState;

      if (state is ApiSuccess<DeleteModel>) {
        final response = state.data;
        debugPrint('Delete account response: $response');

        // Clear all local data
        await AppClear.clearAll();

        if (!context.mounted) return;

        // Navigate to login / selection screen
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const UserSelctionScreen()),
          (_) => false,
        );

        // Show success message
        showCustomSnackBar(context, 'Account deleted successfully');

        // Optional: clear delete state in view model
        vm.clearDeleteState();
      } else if (state is ApiError<DeleteModel>) {
        if (!context.mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(state.message),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Something went wrong: $e'),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Widget _buildTextWithLine(String text, Color? color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          text,
          style: TextStyle(
            fontSize: 14,
            color: color,
          ),
        ),
        const Divider(height: 12),
      ],
    );
  }
}
