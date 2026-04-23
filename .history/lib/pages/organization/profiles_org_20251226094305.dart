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
