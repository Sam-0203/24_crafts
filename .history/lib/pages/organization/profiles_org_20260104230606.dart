import 'package:cached_network_image/cached_network_image.dart';
import 'package:casting/pages/apiservice/apiservices_org.dart';
import 'package:casting/pages/model/orgmodel/get_org_profile_data.dart';
import 'package:casting/pages/model/orgmodel/platforms_org_data.dart';
import 'package:casting/pages/organization/edit_atributes_org.dart';
import 'package:casting/pages/organization/home_screen_org.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:casting/utils/web_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:share_plus/share_plus.dart';
// import 'package:share/share.dart';

class ProfilesOrg extends StatefulWidget {
  const ProfilesOrg({super.key});

  @override
  State<ProfilesOrg> createState() => _ProfilesOrgState();
}

class _ProfilesOrgState extends State<ProfilesOrg> {
  Future<GetOrgProfileData>? _profileFuture;

  @override
  void initState() {
    super.initState();
    _profileFuture = _loadProfile();
  }

  Future<GetOrgProfileData> _loadProfile() async {
    final token = await StorageUtil.getToken('organization');
    if (token == null) {
      throw Exception('Organization token not found');
    }
    return ApiServiceOrg().getOrgProfile('Token $token');
  }

  void _openWebView(BuildContext context, String url) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => WebViewScreen(url: url)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: FutureBuilder<GetOrgProfileData>(
        future: _profileFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator.adaptive());
          }

          if (snapshot.hasError) {
            return Center(child: Text(snapshot.error.toString()));
          }

          if (!snapshot.hasData) {
            return const Center(child: Text('No profile data available'));
          }

          final profile = snapshot.data!.data;

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Stack(
              children: [
                /// PROFILE IMAGE
                SizedBox(
                  width: size.width,
                  height: size.height / 2.5,
                  child: CachedNetworkImage(
                      imageUrl: profile.profilePic,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => Container(
                            color: Colors.grey.shade200,
                            child: const Center(
                              child: Icon(Icons.person_outline,
                                  size: 100, color: Colors.grey),
                            ),
                          ),
                      errorWidget: (_, __, ___) => Container(
                            color: Colors.grey.shade200,
                            alignment: Alignment.center,
                            child: const Icon(
                              Icons.person_outline,
                              size: 100,
                              color: Colors.grey,
                            ),
                          )),
                ),

                /// BACK BUTTON
                Positioned(
                  top: 45,
                  left: 5,
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_ios,
                        size: 22, color: Colors.white),
                    onPressed: () {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_) => HomeScreenOrg()),
                        (_) => false,
                      );
                    },
                  ),
                ),

                /// EDIT BUTTON
                Positioned(
                  top: 45,
                  right: 10,
                  child: IconButton(
                    icon: const Icon(Icons.edit, size: 22, color: Colors.white),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const EditAtributesOrg()),
                      );
                    },
                  ),
                ),

                /// CONTENT CARD
                Padding(
                  padding: EdgeInsets.only(top: size.height / 3),
                  child: Container(
                    width: size.width,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(30)),
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(profile.fullname,
                            style: const TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        Text(profile.location,
                            style: const TextStyle(fontSize: 16)),
                        const SizedBox(height: 10),
                        Text(profile.bio),
                        const SizedBox(height: 20),

                        /// EMAIL
                        _infoTile(Icons.email, profile.email),

                        const SizedBox(height: 15),

                        /// MOBILE
                        _infoTileSvg(
                            'assets/icons/contact.svg', profile.mobile),

                        const SizedBox(height: 20),

                        /// LANGUAGES
                        _sectionTitle(Icons.language, 'Languages'),
                        SizedBox(
                          height: 8.0,
                        ),
                        _chipList(
                            profile.languages.map((e) => e.name).toList(),'No languages available'),

                        const SizedBox(height: 20),

                        /// PLATFORMS
                        _sectionTitle(Icons.star, 'Platforms',),
                        SizedBox(
                          height: 8.0,
                        ),
                        _chipList(
                            profile.platforms.map((e) => e.name).toList(),'No platforms available'),

                        const SizedBox(height: 20),

                        /// REFERENCES
                        Row(
                          children: [
                            SvgPicture.asset('assets/icons/references.svg'),
                            const SizedBox(width: 6),
                            const Text('References',
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        profile.references.isNotEmpty
                            ? GestureDetector(
                                onTap: () =>
                                    _openWebView(context, profile.references),
                                child: Text(
                                  profile.references,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.blue,
                                    decoration: TextDecoration.underline,
                                  ),
                                ),
                              )
                            : Center(
                                child: const Text('Add a link',
                                    style: TextStyle(color: Colors.grey)),
                              ),

                        const SizedBox(height: 30),

                        /// SHARE
                        Center(
                          child: GestureDetector(
                            onTap: () => Share.share('from studio'),
                            child: const Column(
                              children: [
                                Icon(Icons.share_rounded, size: 40),
                                Text('Share', style: TextStyle(fontSize: 18)),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  /// ----------- REUSABLE WIDGETS -------------

  Widget _infoTile(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(6)),
      child: Row(
        children: [
          Icon(icon),
          const SizedBox(width: 10),
          Expanded(
              child: Text(text,
                  style: const TextStyle(fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }

  Widget _infoTileSvg(String asset, String text) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
          border: Border.all(color: Colors.grey),
          borderRadius: BorderRadius.circular(6)),
      child: Row(
        children: [
          SvgPicture.asset(asset),
          const SizedBox(width: 10),
          Expanded(
              child: Text(text,
                  style: const TextStyle(fontWeight: FontWeight.bold))),
        ],
      ),
    );
  }

  Widget _sectionTitle(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: Colors.amberAccent),
        const SizedBox(width: 6),
        Text(title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _chipList(List<String> items, String emptyMessage) {
  if (items.isEmpty) {
    return Center(
      child: Text(
        emptyMessage,
        style: const TextStyle(color: Colors.grey),
      ),
    );
  }

  return Wrap(
    spacing: 8,      // horizontal gap
    runSpacing: 8,  // vertical gap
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
}


//   Widget _chipList(List<String> items) {
//     if (items.isEmpty) {
//       return Center(
//         child: const Text('No data available',
//             style: TextStyle(color: Colors.grey)),
//       );
//     }

//     return SizedBox(
//       height: 35,
//       child: ListView.separated(
//         scrollDirection: Axis.horizontal,
//         itemCount: items.length,
//         separatorBuilder: (_, __) => const SizedBox(width: 6),
//         itemBuilder: (_, i) => Chip(
//           backgroundColor: Colors.black,
//           label: Text(items[i], style: const TextStyle(color: Colors.white)),
//         ),
//       ),
//     );
//   }
// }

// class ProfilesOrg extends StatefulWidget {
//   const ProfilesOrg({super.key});

//   @override
//   State<ProfilesOrg> createState() => _ProfilesOrgState();
// }

// class _ProfilesOrgState extends State<ProfilesOrg> {
//   late Future<GetOrgProfileData> futureOrgProfileData;

//   List<PlatformData> platformList = [];

//   @override
//   void initState() {
//     super.initState();
//     profileView();
//   }

//   void profileView() async {
//     try {
//       final orgToken = await StorageUtil.getToken('organization');

//       if (orgToken != null) {
//         final apiService = ApiServiceOrg();
//         setState(() {
//           futureOrgProfileData = apiService.getOrgProfile('Token $orgToken');
//         });
//       } else {
//         print('Org token is null');
//       }
//     } catch (e) {
//       print('Error initializing futureOrgProfileData: $e');
//     }
//   }

//   // Function to open the web view for references
//   void _openWebView(BuildContext context, String url) {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) =>
//             WebViewScreen(url: url), // Use your WebViewScreen here
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: FutureBuilder<GetOrgProfileData>(
//           future: futureOrgProfileData,
//           builder: (context, snapshot) {
//             if (snapshot.connectionState == ConnectionState.waiting) {
//               return const Center(child: CircularProgressIndicator());
//             } else if (snapshot.hasError) {
//               return Center(
//                 child: Text('Error: ${snapshot.error}'),
//               );
//             } else if (!snapshot.hasData) {
//               return const Center(
//                 child: Text('No profile data available'),
//               );
//             } else {
//               final profile = snapshot.data!;

//               return SingleChildScrollView(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.stretch,
//                   children: [
//                     Stack(
//                       children: [
//                         const Icon(Icons.edit, size: 100),
//                         Container(
//                           width: MediaQuery.of(context).size.width,
//                           height: MediaQuery.of(context).size.height / 2.5,
//                           child: CachedNetworkImage(
//                             imageUrl: profile.data.profilePic.isNotEmpty
//                                 ? profile.data.profilePic
//                                 : '', // Profile image URL
//                             fit: BoxFit.fill,
//                             placeholder: (context, url) => Container(
//                               color: Colors.grey[200],
//                               child: const Center(
//                                 child: Icon(
//                                   Icons.person_outline,
//                                   size: 100,
//                                   color: Colors.grey, // Placeholder icon
//                                 ),
//                               ),
//                             ),
//                             errorWidget: (context, url, error) => Image.asset(
//                               'assets/images/org.png',
//                               fit: BoxFit.fill,
//                             ), // Fallback to default image on error
//                           ),
//                         ),
//                         // Positioned(
//                         //   top: 50,
//                         //   left: 20,
//                         //   child: GestureDetector(
//                         //     onTap: () {
//                         //       Navigator.of(context).push(MaterialPageRoute(
//                         //           builder: (context) => HomeScreenOrg()));
//                         //     },
//                         //     child: const Icon(
//                         //       Icons.arrow_back_ios,
//                         //       size: 35,
//                         //       color: Colors.white,
//                         //     ),
//                         //   ),
//                         // ),

//                         Positioned(
//                           top: 50,
//                           left: 5,
//                           child: GestureDetector(
//                             onTap: () {
//                               Navigator.of(context).pushAndRemoveUntil(
//                                 MaterialPageRoute(
//                                     builder: (context) => HomeScreenOrg()),
//                                 (route) =>
//                                     false, // This removes all previous screens
//                               );
//                             },
//                             child: Container(
//                               width: 60, // Increase the tappable width
//                               height: 50, // Increase the tappable height
//                               alignment: Alignment
//                                   .center, // Center the icon within the container
//                               decoration: BoxDecoration(
//                                 color: Colors
//                                     .transparent, // Ensure the container is tappable
//                               ),
//                               child: const Icon(
//                                 Icons.arrow_back_ios,
//                                 size: 25,
//                                 color: Colors.white,
//                               ),
//                             ),
//                           ),
//                         ),

//                         Positioned(
//                           top: 45,
//                           right: 10,
//                           child: GestureDetector(
//                             onTap: () {
//                               Navigator.of(context).pushAndRemoveUntil(
//                                 MaterialPageRoute(
//                                   builder: (context) =>
//                                       const EditAtributesOrg(),
//                                 ),
//                                 (route) => route
//                                     .isFirst, // Remove all previous routes from the stack
//                               );
//                             },
//                             child: Container(
//                               width: 60, // Increase the tappable width
//                               height: 50, // Increase the tappable height
//                               alignment: Alignment
//                                   .center, // Center the icon within the container
//                               decoration: BoxDecoration(
//                                 color: Colors
//                                     .transparent, // Ensure the container is tappable
//                               ),
//                               child: const Icon(
//                                 Icons.edit,
//                                 size: 25,
//                                 color: Colors.white,
//                               ),
//                             ),
//                           ),
//                         ),

//                         // Positioned(
//                         //   top: 45,
//                         //   right: 30,
//                         //   child: GestureDetector(
//                         //     onTap: () {
//                         //       Navigator.of(context).push(MaterialPageRoute(
//                         //           builder: (context) =>
//                         //               const EditAtributesOrg()));
//                         //     },
//                         //     child: const Icon(
//                         //       Icons.edit,
//                         //       size: 25,
//                         //       color: Colors.white,
//                         //     ),
//                         //   ),
//                         // ),
//                         Padding(
//                           padding: EdgeInsets.only(
//                             top: MediaQuery.of(context).size.height / 3,
//                           ),
//                           child: Column(
//                             children: [
//                               Container(
//                                 width: MediaQuery.of(context).size.width,
//                                 decoration: const BoxDecoration(
//                                   color: Colors.white,
//                                   borderRadius: BorderRadius.only(
//                                     topLeft: Radius.circular(30),
//                                     topRight: Radius.circular(30),
//                                   ),
//                                 ),
//                                 child: Padding(
//                                   padding: const EdgeInsets.all(20),
//                                   child: Column(
//                                     crossAxisAlignment:
//                                         CrossAxisAlignment.start,
//                                     children: [
//                                       Text(
//                                         '${profile.data.fullname}',
//                                         style: const TextStyle(
//                                           fontSize: 20,
//                                           fontWeight: FontWeight.bold,
//                                         ),
//                                       ),
//                                       const SizedBox(
//                                         height: 7,
//                                       ),
//                                       Text(
//                                         '${profile.data.location}',
//                                         style: const TextStyle(fontSize: 16),
//                                       ),
//                                       const SizedBox(
//                                         height: 10,
//                                       ),
//                                       Text('${profile.data.bio}'),
//                                       const SizedBox(height: 20),
//                                       Container(
//                                         decoration: BoxDecoration(
//                                           border: Border.all(
//                                             color: Colors.grey,
//                                             width: 1.0,
//                                           ),
//                                           borderRadius:
//                                               BorderRadius.circular(5.0),
//                                         ),
//                                         padding: const EdgeInsets.all(8.0),
//                                         child: Row(
//                                           children: [
//                                             const Icon(Icons.email),
//                                             const SizedBox(
//                                               width: 10,
//                                             ),
//                                             Text('${profile.data.email}',
//                                                 style: const TextStyle(
//                                                     fontWeight:
//                                                         FontWeight.bold)),
//                                           ],
//                                         ),
//                                       ),
//                                       const SizedBox(height: 15),
//                                       Container(
//                                         decoration: BoxDecoration(
//                                           border: Border.all(
//                                             color: Colors.grey,
//                                             width: 1.0,
//                                           ),
//                                           borderRadius:
//                                               BorderRadius.circular(5.0),
//                                         ),
//                                         padding: const EdgeInsets.all(8.0),
//                                         child: Row(
//                                           children: [
//                                             SvgPicture.asset(
//                                                 'assets/icons/contact.svg'),
//                                             const SizedBox(
//                                               width: 10,
//                                             ),
//                                             Text('${profile.data.mobile}',
//                                                 style: const TextStyle(
//                                                     fontWeight:
//                                                         FontWeight.bold)),
//                                           ],
//                                         ),
//                                       ),
//                                       const SizedBox(height: 20),
//                                       const Row(
//                                         children: [
//                                           Icon(
//                                             Icons.language,
//                                             color: Colors.amberAccent,
//                                           ),
//                                           SizedBox(width: 6),
//                                           Text(
//                                             'Languages',
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               fontSize: 16,
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                       const SizedBox(height: 10),
//                                       Container(
//                                         height: 35,
//                                         child: profile.data.languages.isEmpty
//                                             ? const Center(
//                                                 child: Text(
//                                                   'No languages available',
//                                                   style: TextStyle(
//                                                     color: Colors.grey,
//                                                     fontSize: 14,
//                                                   ),
//                                                 ),
//                                               )
//                                             : ListView.builder(
//                                                 scrollDirection:
//                                                     Axis.horizontal,
//                                                 itemCount: profile
//                                                     .data.languages.length,
//                                                 itemBuilder: (context, index) {
//                                                   return Padding(
//                                                     padding: const EdgeInsets
//                                                         .symmetric(
//                                                       horizontal: 4.0,
//                                                     ),
//                                                     child: Chip(
//                                                       backgroundColor:
//                                                           Colors.black,
//                                                       label: Text(
//                                                         profile
//                                                             .data
//                                                             .languages[index]
//                                                             .name,
//                                                         style: const TextStyle(
//                                                             color:
//                                                                 Colors.white),
//                                                       ),
//                                                     ),
//                                                   );
//                                                 },
//                                               ),
//                                       ),
//                                       const SizedBox(height: 20),
//                                       const Row(
//                                         children: [
//                                           Icon(
//                                             Icons.star,
//                                             color: Colors.amberAccent,
//                                           ),
//                                           SizedBox(width: 6),
//                                           Text(
//                                             'Platforms',
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               fontSize: 16,
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                       const SizedBox(height: 10),
//                                       Container(
//                                         height: 35,
//                                         child: profile.data.platforms.isEmpty
//                                             ? const Center(
//                                                 child: Text(
//                                                   'No platforms available',
//                                                   style: TextStyle(
//                                                     color: Colors.grey,
//                                                     fontSize: 14,
//                                                   ),
//                                                 ),
//                                               )
//                                             : ListView.builder(
//                                                 scrollDirection:
//                                                     Axis.horizontal,
//                                                 itemCount: profile
//                                                     .data.platforms.length,
//                                                 itemBuilder: (context, index) {
//                                                   return Padding(
//                                                     padding: const EdgeInsets
//                                                         .symmetric(
//                                                       horizontal: 4.0,
//                                                     ),
//                                                     child: Chip(
//                                                       backgroundColor:
//                                                           Colors.black,
//                                                       label: Text(
//                                                         profile
//                                                             .data
//                                                             .platforms[index]
//                                                             .name,
//                                                         style: const TextStyle(
//                                                             color:
//                                                                 Colors.white),
//                                                       ),
//                                                     ),
//                                                   );
//                                                 },
//                                               ),
//                                       ),
//                                       const SizedBox(height: 20),
//                                       Row(
//                                         crossAxisAlignment:
//                                             CrossAxisAlignment.center,
//                                         children: [
//                                           SvgPicture.asset(
//                                               'assets/icons/references.svg'),
//                                           const SizedBox(width: 6),
//                                           const Text(
//                                             'References',
//                                             style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               fontSize: 16,
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                       Padding(
//                                         padding: const EdgeInsets.symmetric(
//                                             horizontal: 20, vertical: 8.0),
//                                         child: Column(
//                                           crossAxisAlignment:
//                                               CrossAxisAlignment.start,
//                                           children: [
//                                             profile.data.references.isNotEmpty
//                                                 ? GestureDetector(
//                                                     onTap: () {
//                                                       _openWebView(
//                                                         context,
//                                                         profile.data.references,
//                                                       ); // Open in WebView
//                                                     },
//                                                     child: Text(
//                                                       profile.data.references,
//                                                       style: const TextStyle(
//                                                         fontSize: 12,
//                                                         color: Colors.blue,
//                                                         decoration:
//                                                             TextDecoration
//                                                                 .underline,
//                                                       ),
//                                                     ),
//                                                   )
//                                                 : const Center(
//                                                     child: Text(
//                                                       'Add a link',
//                                                       style: TextStyle(
//                                                         fontSize: 12,
//                                                         color: Colors.grey,
//                                                       ),
//                                                     ),
//                                                   ),
//                                           ],
//                                         ),
//                                       ),
//                                       const SizedBox(height: 25),
//                                     ],
//                                   ),
//                                 ),
//                               ),
//                               GestureDetector(
//                                 onTap: () {
//                                   Share.share('from studio');
//                                 },
//                                 child: const Column(
//                                   children: [
//                                     Icon(
//                                       Icons.share_rounded,
//                                       size: 40,
//                                     ),
//                                     Text(
//                                       'Share',
//                                       style: TextStyle(fontSize: 20),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                               const SizedBox(height: 40),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               );
//             }
//           }),
//     );
//   }
// }
