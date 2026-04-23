import 'package:casting/pages/apiservice/apiservices_artist.dart';
import 'package:casting/pages/apiservice/apiservices_org.dart';
import 'package:casting/pages/artistscreens/add_details_artist.dart';
import 'package:casting/pages/artistscreens/home_screen.dart';
import 'package:casting/pages/artistscreens/login_screen.dart';
import 'package:casting/pages/organization/add_details_org.dart';
import 'package:casting/pages/organization/home_screen_org.dart';
import 'package:casting/pages/organization/login_org.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:casting/widgets/text_widget_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class UserSelctionScreen extends StatefulWidget {
  const UserSelctionScreen({Key? key}) : super(key: key);

  @override
  State<UserSelctionScreen> createState() => _UserSelctionScreenState();
}

class _UserSelctionScreenState extends State<UserSelctionScreen> {
  @override
  void initState() {
    super.initState();
    // checkToken();
  }

  Future<void> checkToken() async {
    try {
      final artistToken = await StorageUtil.getToken('artist');
      final organizationToken = await StorageUtil.getToken('organization');
      if (!mounted) return;

      print('Artist Token: $artistToken');
      print('Organization Token: $organizationToken');
      if (artistToken == null || artistToken.isEmpty) {
        if (organizationToken == null || organizationToken.isEmpty) {
          // Both tokens are missing, handle appropriately
        } else {
          await checkRegistrationStatus(organizationToken, isArtist: false);
        }
      } else {
        await checkRegistrationStatus(artistToken, isArtist: true);
      }
    } catch (e) {
      print('Error checking token: $e');
      // Optionally show an error message to the user
    }
  }

  Future<void> checkRegistrationStatus(String token,
      {required bool isArtist}) async {
    try {
      if (isArtist == true) {
        final profileData =
            await ApiServicesArtist().getProfile("Token $token");
        if (!mounted) return;

        print('Artist registration status: ${profileData.isRegistered}');

        if (profileData.isRegistered == true) {
          // Navigate to home screen if registered
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => HomeScreen()),
          );
        } else {
          // Navigate to add details screen if not registered
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const AddDetailsArtist()),
          );
        }
      } else {
        final profileOrgData =
            await ApiServiceOrg().getOrgProfile("Token $token");
        if (!mounted) return;
        print('Organization profile data: $profileOrgData');
        // if (profileOrgData.data != null) {
        print(
            'Organization registration status: ${profileOrgData.data.isRegistered}');

        if (profileOrgData.data.isRegistered == true) {
          // Navigate to home screen if registered
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => HomeScreenOrg()),
          );
        } else {
          // Navigate to add details screen if not registered
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => AddDetailsOrg()),
          );
        }
      }
    } catch (e) {
      print('Failed to fetch profile data: $e');
      // Optionally show an error message to the user
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to fetch profile data. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Continue As', style: TextWidgetStyles.boldTextFieldStyle()),
            const SizedBox(height: 30),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // First image with text
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => LoginScreen()),
                    );
                  },
                  child: Container(
                    width: 150,
                    child: Column(
                      children: [
                        Container(
                          width: 170,
                          height: 140,
                          decoration: BoxDecoration(
                            border: Border.all(
                              width: 4,
                              color: Colors.black,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: SvgPicture.asset(
                            'assets/images/artist.svg',
                            fit: BoxFit.scaleDown,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          width: 170,
                          decoration: const BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.only(
                              bottomLeft: Radius.circular(10),
                              bottomRight: Radius.circular(10),
                            ),
                          ),
                          child: const Center(
                            child: Padding(
                              padding: EdgeInsets.all(6.0),
                              child: Text(
                                'Artist',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Second image with text
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const LoginOrg()),
                    );
                  },
                  child: Container(
                    width: 150,
                    child: Column(
                      children: [
                        Container(
                          width: 170,
                          height: 140,
                          decoration: BoxDecoration(
                            border: Border.all(
                              width: 4,
                              color: Colors.black,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: SvgPicture.asset(
                            'assets/images/organization.svg',
                            fit: BoxFit.scaleDown,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Container(
                          width: 170,
                          decoration: const BoxDecoration(
                            color: Colors.black,
                            borderRadius: BorderRadius.only(
                              bottomLeft: Radius.circular(10),
                              bottomRight: Radius.circular(10),
                            ),
                          ),
                          child: const Center(
                            child: Padding(
                              padding: EdgeInsets.all(6.0),
                              child: Text(
                                'Organization',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
