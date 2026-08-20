import 'package:casting/service/apiservice/apiservices_artist.dart';
import 'package:casting/service/apiservice/apiservices_org.dart';
import 'package:casting/pages/screens/artistscreens/add_details_artist.dart';
import 'package:casting/pages/screens/artistscreens/home_screen.dart';
import 'package:casting/pages/screens/artistscreens/login_screen.dart';
import 'package:casting/pages/screens/organization/add_details_org.dart';
import 'package:casting/pages/screens/organization/home_screen_org.dart';
import 'package:casting/pages/screens/organization/login_org.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:casting/widgets/text_widget_styles.dart';
import 'package:casting/utils/safe_area_preference.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class UserSelctionScreen extends StatefulWidget with SafeAreaPreference {
  const UserSelctionScreen({Key? key}) : super(key: key);

  @override
  bool get safeAreaTop => false;

  @override
  bool get safeAreaBottom => false;

  @override
  State<UserSelctionScreen> createState() => _UserSelctionScreenState();
}

class _UserSelctionScreenState extends State<UserSelctionScreen> {
  _UserRole? _selectedRole;

  @override
  void initState() {
    super.initState();
    // checkToken();
  }

  // Future<void> checkToken() async {
  //   try {
  //     final artistToken = await StorageUtil.getToken('artist');
  //     final organizationToken = await StorageUtil.getToken('organization');
  //     if (!mounted) return;

  //     print('Artist Token: $artistToken');
  //     print('Organization Token: $organizationToken');
  //     if (artistToken == null || artistToken.isEmpty) {
  //       if (organizationToken == null || organizationToken.isEmpty) {
  //         // Both tokens are missing, handle appropriately
  //       } else {
  //         await checkRegistrationStatus(organizationToken, isArtist: false);
  //       }
  //     } else {
  //       await checkRegistrationStatus(artistToken, isArtist: true);
  //     }
  //   } catch (e) {
  //     print('Error checking token: $e');
  //     // Optionally show an error message to the user
  //   }
  // }

  // Future<void> checkRegistrationStatus(String token,
  //     {required bool isArtist}) async {
  //   try {
  //     if (isArtist == true) {
  //       final profileData =
  //           await ApiServicesArtist().getProfile("Token $token");
  //       if (!mounted) return;

  //       print('Artist registration status: ${profileData.isRegistered}');

  //       if (profileData.isRegistered == true) {
  //         // Navigate to home screen if registered
  //         Navigator.pushReplacement(
  //           context,
  //           MaterialPageRoute(builder: (context) => HomeScreen()),
  //         );
  //       } else {
  //         // Navigate to add details screen if not registered
  //         Navigator.pushReplacement(
  //           context,
  //           MaterialPageRoute(builder: (context) => const AddDetailsArtist()),
  //         );
  //       }
  //     } else {
  //       final profileOrgData =
  //           await ApiServiceOrg().getOrgProfile("Token $token");
  //       if (!mounted) return;
  //       print('Organization profile data: $profileOrgData');
  //       // if (profileOrgData.data != null) {
  //       print(
  //           'Organization registration status: ${profileOrgData.data.isRegistered}');

  //       if (profileOrgData.data.isRegistered == true) {
  //         // Navigate to home screen if registered
  //         Navigator.pushReplacement(
  //           context,
  //           MaterialPageRoute(builder: (context) => HomeScreenOrg()),
  //         );
  //       } else {
  //         // Navigate to add details screen if not registered
  //         Navigator.pushReplacement(
  //           context,
  //           MaterialPageRoute(builder: (context) => AddDetailsOrg()),
  //         );
  //       }
  //     }
  //   } catch (e) {
  //     print('Failed to fetch profile data: $e');
  //     // Optionally show an error message to the user
  //     if (!mounted) return;
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(
  //         content: Text('Failed to fetch profile data. Please try again.'),
  //         backgroundColor: Colors.red,
  //       ),
  //     );
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final cardWidth = ((screenWidth - 64) / 2).clamp(140.0, 220.0);

    return Scaffold(
      backgroundColor: const Color(0xFFF3F3F3),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'CONTINUE AS',
                style: TextWidgetStyles.boldTextFieldStyle().copyWith(
                  fontSize: 22,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 34),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _roleCard(
                    width: cardWidth,
                    assetPath: 'assets/images/artist.svg',
                    label: 'ARTIST',
                    selected: _selectedRole == _UserRole.artist,
                    onTap: () {
                      setState(() => _selectedRole = _UserRole.artist);
                    },
                  ),
                  const SizedBox(width: 14),
                  _roleCard(
                    width: cardWidth,
                    assetPath: 'assets/images/organization.svg',
                    label: 'ORGANISATION',
                    selected: _selectedRole == _UserRole.organization,
                    onTap: () {
                      setState(() => _selectedRole = _UserRole.organization);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 35),
              SizedBox(
                width: cardWidth * 2 + 14,
                child: ElevatedButton(
                  onPressed: _selectedRole == null
                      ? null
                      : () {
                          if (_selectedRole == _UserRole.artist) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  // builder: (context) => LoginScreen()),
                                  builder: (context) => HomeScreen()),
                            );
                          } else {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                  // builder: (context) => const LoginOrg()),
                                  builder: (context) => const HomeScreenOrg()),
                            );
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    disabledBackgroundColor: Colors.black26,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Continue',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _roleCard({
    required double width,
    required String assetPath,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: width,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
          decoration: BoxDecoration(
            color: selected ? Colors.white : const Color(0xFFE2E2E2),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              width: selected ? 4 : 0,
              color: Colors.black,
            ),
          ),
          child: Column(
            children: [
              SizedBox(
                height: 146,
                child: SvgPicture.asset(
                  assetPath,
                  fit: BoxFit.contain,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _UserRole { artist, organization }
