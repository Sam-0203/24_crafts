import 'package:cached_network_image/cached_network_image.dart';
import 'package:casting/pages/apiservice/apiservices_artist.dart';
import 'package:casting/pages/artistscreens/Edit_attributes.dart';
import 'package:casting/pages/artistscreens/home_screen.dart';
import 'package:casting/pages/artistscreens/my_album.dart';
import 'package:casting/pages/artistscreens/my_videos.dart';
import 'package:casting/pages/model/artistmodel/get_artist_data.dart';
import 'package:casting/pages/model/intrest_category_data.dart';
import 'package:casting/pages/model/languages_data.dart';
import 'package:casting/utils/app_loadbar.dart';
import 'package:casting/utils/crtificateview.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:casting/utils/web_view.dart';
import 'package:flutter/material.dart';
// import 'package:share/share.dart';
import 'package:share_plus/share_plus.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late Future<GetArtistData> futureProfileData;
  List<Intrests> intrestList = [];
  List<Language> languageList = [];

  @override
  void initState() {
    super.initState();
    futureProfileData = Future.error('Profile data not loaded yet.');
    initializeProfileData();
  }

  void initializeProfileData() async {
    try {
      final artistToken = await StorageUtil.getToken('artist');
      if (artistToken != null) {
        final apiService = ApiServicesArtist();
        setState(() {
          futureProfileData = apiService.getProfile('Token $artistToken');
        });
      } else {
        print('Artist token is null');
      }
    } catch (error) {
      print('Error initializing futureProfileData: $error');
    }
  }

  // Method to safely parse a double value from a string
  double safeParseDouble(String? value) {
    if (value == null || value.isEmpty) return 0.0;
    try {
      return double.parse(value);
    } catch (e) {
      print('Error parsing double: $e');
      return 0.0;
    }
  }

  // Method to launch URL
  void _openWebView(BuildContext context, String url) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => WebViewScreen(url: url),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<GetArtistData>(
        future: futureProfileData,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: const AppLoadbar());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (snapshot.hasData) {
            final profile = snapshot.data!;
            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Stack(
                    children: [
                      CachedNetworkImage(
                        imageUrl: profile.profilePic.isNotEmpty
                            ? profile.profilePic
                            : '',
                        width: MediaQuery.of(context).size.width,
                        height: MediaQuery.of(context).size.height / 2.0,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: Colors.grey[200],
                          child: const Center(
                            child: Icon(
                              Icons.person, // Default Flutter icon
                              size: 100,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          width: MediaQuery.of(context).size.width,
                          height: MediaQuery.of(context).size.height / 2.0,
                          color: Colors.grey[200],
                          child: const Center(
                            child: Icon(
                              Icons.person, // Default Flutter icon for error
                              size: 100,
                              color: Colors.grey,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 60,
                        left: 15,
                        child: GestureDetector(
                          onTap: () => Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                                builder: (context) => const HomeScreen()),
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color:
                                  Colors.white.withOpacity(0.75), // light glass
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.12),
                                  blurRadius: 6,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.arrow_back_ios_new,
                              size: 20,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 60,
                        right: 15,
                        child: GestureDetector(
                          onTap: () {
                            Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(
                                builder: (context) => const EditAtributes(),
                              ),
                              (route) => route
                                  .isFirst, // Remove all previous routes from the stack
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.75),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.12),
                                  blurRadius: 6,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.edit,
                              size: 20,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(
                            top: MediaQuery.of(context).size.height / 3),
                        child: Column(
                          children: [
                            Container(
                              width: MediaQuery.of(context).size.width,
                              decoration: const BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(30),
                                  topRight: Radius.circular(30),
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(profile.fullname,
                                        style: const TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 7),
                                    Text(profile.location.toString(),
                                        style: const TextStyle(fontSize: 16)),
                                    const SizedBox(height: 10),
                                    Text(profile.bio),
                                    const SizedBox(height: 20),

                                    // Profile Details
                                    _buildProfileDetailRow(
                                        'Age',
                                        safeParseDouble(profile.age)
                                            .round()
                                            .toString()),
                                    const SizedBox(height: 20),
                                    _buildProfileDetailRow(
                                        'Height',
                                        safeParseDouble(profile.height)
                                            .round()
                                            .toString()),
                                    const SizedBox(height: 20),
                                    _buildProfileDetailRow(
                                        'Weight',
                                        safeParseDouble(profile.weight)
                                            .round()
                                            .toString()),
                                    const SizedBox(height: 20),

                                    // Interests
                                    _buildSectionTitle('Interests', Icons.star),
                                    const SizedBox(height: 10),
                                    _buildChipList(
                                        profile.interests
                                            .map((e) => e.name)
                                            .toList(),
                                        'No interests available'),
                                    const SizedBox(height: 20),

                                    // Languages
                                    _buildSectionTitle(
                                        'Languages', Icons.language),
                                    const SizedBox(height: 10),
                                    _buildChipList(
                                        profile.languages
                                            .map((e) => e.name)
                                            .toList(),
                                        'No languages available'),
                                    const SizedBox(height: 20),

                                    // Reels Section
                                    _buildSectionTitle('Show Reels',
                                        Icons.camera_rear_rounded),
                                    const SizedBox(height: 10),
                                    _buildReelButtons(context),
                                    const SizedBox(height: 20),

                                    // Certifications
                                    _buildSectionTitle('Certification',
                                        Icons.circle_notifications_rounded),
                                    const SizedBox(height: 10),
                                    _buildCertificationSection(
                                        profile.certifications),
                                    const SizedBox(height: 20),

                                    // References
                                    _buildSectionTitle(
                                        'References', Icons.link_sharp),
                                    const SizedBox(height: 10),
                                    _buildReferenceSection(profile.references),
                                    const SizedBox(
                                      height: 20,
                                    ),

                                    Row(children: [
                                      _buildSectionTitle(
                                          'MAA Association Member',
                                          Icons.card_membership),
                                      Spacer(),
                                      Theme(
                                        data: Theme.of(context).copyWith(
                                          switchTheme: SwitchThemeData(
                                            thumbColor:
                                                WidgetStateProperty.resolveWith(
                                                    (states) {
                                              if (states.contains(
                                                  WidgetState.disabled)) {
                                                return profile.membership
                                                    ? const Color.fromRGBO(
                                                        208, 170, 43, 1)
                                                    : Colors
                                                        .grey; // Thumb color
                                              }
                                              return Colors.grey;
                                            }),
                                            trackColor:
                                                WidgetStateProperty.resolveWith(
                                                    (states) {
                                              if (states.contains(
                                                  WidgetState.disabled)) {
                                                return profile.membership
                                                    ? const Color.fromRGBO(
                                                            208, 170, 43, 1)
                                                        .withOpacity(0.5)
                                                    : Colors.grey.withOpacity(
                                                        0.5); // Track color
                                              }
                                              return Colors.grey
                                                  .withOpacity(0.5);
                                            }),
                                          ),
                                        ),
                                        child: Switch(
                                          value: profile.membership,
                                          onChanged:
                                              null, // Keeps it non-editable
                                        ),
                                      ),
                                    ]),
                                     Center(
                                       child: GestureDetector(
                                         onTap: () => Share.share('Action Spot'),
                                         child: Container(
                                           padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 16), // 🔥 wider
                                           decoration: BoxDecoration(
                                             color: Colors.black.withOpacity(0.05),
                                             borderRadius: BorderRadius.circular(16),
                                           ),
                                           child: const Column(
                                             mainAxisSize: MainAxisSize.min,
                                             children: [
                                               Icon(Icons.share_rounded, size: 25, color: Colors.black),
                                               SizedBox(height: 8),
                                               Text(
                                                 'Share',
                                                 style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                                               ),
                                             ],
                                           ),
                                         ),
                                       ),
                                     ),

                                  ],
                                  
                                ),
                                
                              ),
                            ),
                            const SizedBox(height: 40),
                           GestureDetector(
  onTap: () => Share.share('Action Spot'),
  child: Container(
    padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 16), // 🔥 wider
    decoration: BoxDecoration(
      color: Colors.black.withOpacity(0.05),
      borderRadius: BorderRadius.circular(16),
    ),
    child: const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.share_rounded, size: 40, color: Colors.black),
        SizedBox(height: 8),
        Text(
          'Share',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
        ),
      ],
    ),
  ),
),

                            const SizedBox(height: 20),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          } else {
            return const Center(child: Text('No data available'));
          }
        },
      ),
    );
  }

  Widget _buildProfileDetailRow(String label, String value) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey, width: 1.0),
        borderRadius: BorderRadius.circular(5.0),
      ),
      padding: const EdgeInsets.all(8.0),
      child: Row(
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          const Spacer(),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Colors.amberAccent),
        const SizedBox(width: 6),
        Text(title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ],
    );
  }

  Widget _buildChipList(List<String> items, String emptyMessage) {
    if (items.isEmpty) {
      return Center(
        child: Text(
          emptyMessage,
          style: const TextStyle(color: Colors.grey),
        ),
      );
    }

    return Wrap(
      spacing: 8, // horizontal space
      runSpacing: 8, // vertical space
      children: items.map((item) {
        return Chip(
          backgroundColor: Colors.black,
          label: Text(
            item,
            style: const TextStyle(color: Colors.white),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildReelButtons(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            icon: const Icon(Icons.movie),
            label: const Text('My Album'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              textStyle: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold),
              padding: const EdgeInsets.symmetric(vertical: 10),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (context) => const MyAlbum()));
            },
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ElevatedButton.icon(
            icon: const Icon(Icons.browse_gallery),
            label: const Text('My Videos'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.black,
              textStyle: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold),
              padding: const EdgeInsets.symmetric(vertical: 10),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (context) => const MyVideos()));
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCertificationSection(String? certifications) {
    return certifications == null || certifications.isEmpty
        ? const Center(
            child: Text('No certifications available',
                style: TextStyle(fontSize: 14, color: Colors.grey)))
        : GestureDetector(
            onTap: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) =>
                          CertificateView(filePath: certifications)));
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(certifications,
                    style: const TextStyle(
                        fontSize: 12,
                        color: Colors.blue,
                        decoration: TextDecoration.underline)),
              ],
            ),
          );
  }

  Widget _buildReferenceSection(String references) {
    if (references.trim().isEmpty) {
      // Show a message in the center when there is no reference
      return Center(
        child: const Text(
          'No reference available.',
          style: TextStyle(
              fontSize: 14,
              color: Colors.grey), // Customize the style as needed
        ),
      );
    } else {
      // Show the reference as a clickable link
      return GestureDetector(
        onTap: () => _openWebView(context, references.trim()),
        child: Text(
          references.trim(),
          style: const TextStyle(
            fontSize: 12,
            color: Colors.blue,
            decoration: TextDecoration.underline,
          ),
        ),
      );
    }
  }
}
