import 'package:cached_network_image/cached_network_image.dart';
import 'package:casting/pages/apiservice/apiservices_org.dart';
import 'package:casting/pages/model/orgmodel/artist_details_data.dart';
import 'package:casting/pages/model/orgmodel/org_msg_to_artist_data.dart';
import 'package:casting/pages/organization/get_artist_videos.dart';
import 'package:casting/pages/organization/org_artist_album.dart';
import 'package:casting/utils/app_loadbar.dart';
import 'package:casting/utils/crtificateview.dart';
import 'package:casting/utils/snackbar.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:casting/utils/web_view.dart';
import 'package:flutter/material.dart';

// class ProfileScreenArtist extends StatefulWidget {
//   final int artistId;

//   const ProfileScreenArtist({Key? key, required this.artistId})
//       : super(key: key);

//   @override
//   State<ProfileScreenArtist> createState() => _ProfileScreenArtistState();
// }

// class _ProfileScreenArtistState extends State<ProfileScreenArtist> {
//   final TextEditingController _messageController = TextEditingController();
//   late Future<ArtistDetilsData> futureProfileData;
//   late Future<OrgMsgtoArtistData> futureOrgmsgtoAData;

//   List<Intrests> intrestList = [];
//   List<Language> languageList = [];

//   @override
//   void initState() {
//     super.initState();
//     futureProfileData = initializeProfileData();
//     futureOrgmsgtoAData = OrgMessage();
//   }

//   Future<ArtistDetilsData> initializeProfileData() async {
//     final orgToken = await StorageUtil.getToken('organization');
//     final apiServices = ApiServiceOrg();
//     return apiServices.getArtistProfile(
//         context, 'Token $orgToken', widget.artistId);
//   }

//   Future<OrgMsgtoArtistData> OrgMessage() async {
//     String messageText = _messageController.text.trim(); // Trim whitespace
//     if (messageText.isEmpty) {
//       showCustomSnackBar(context, "Please enter a message.");
//       return Future.error('Message is empty');
//     } else {
//       final orgToken = await StorageUtil.getToken('organization');
//       final apiServices = ApiServiceOrg();
//       return apiServices.orgMessagetoArtist(
//           context, 'Token $orgToken', widget.artistId, messageText);
//     }
//   }

//   void _openWebView(BuildContext context, String url) {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => WebViewScreen(url: url),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: FutureBuilder<ArtistDetilsData>(
//         future: futureProfileData,
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           } else if (snapshot.hasError) {
//             return Center(child: Text('Error: ${snapshot.error}'));
//           } else if (snapshot.hasData) {
//             final profile = snapshot.data!;

//             String parseAndRoundDouble(String? value) {
//               if (value == null || value.isEmpty) {
//                 return 'N/A';
//               }
//               try {
//                 double parsedValue = double.parse(value);
//                 return parsedValue.round().toString();
//               } catch (e) {
//                 return 'N/A';
//               }
//             }

//             return SingleChildScrollView(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.stretch,
//                 children: [
//                   Stack(
//                     children: [
//                       Container(
//                         width: MediaQuery.of(context).size.width,
//                         height: MediaQuery.of(context).size.height / 2.5,
//                         child: CachedNetworkImage(
//                           imageUrl: profile.data!.profilePic != null &&
//                                   profile.data!.profilePic!.isNotEmpty
//                               ? profile.data!.profilePic!
//                               : '', // Profile image URL
//                           fit: BoxFit.fill,
//                           placeholder: (context, url) => Container(
//                             color: Colors.grey[200],
//                             child: const Center(
//                               child: Icon(
//                                 Icons.person_outline,
//                                 size: 100,
//                                 color: Colors.grey, // Placeholder icon
//                               ),
//                             ),
//                           ),
//                           errorWidget: (context, url, error) => Image.asset(
//                             'assets/images/org.png',
//                             fit: BoxFit.fill,
//                           ),
//                         ),
//                       ),
//                       Positioned(
//                         top: 45,
//                         left: 20,
//                         child: GestureDetector(
//                           onTap: () {
//                             Navigator.pop(context);
//                           },
//                           child: const Icon(
//                             Icons.arrow_back_ios,
//                             size: 25,
//                             color: Colors.white,
//                           ),
//                         ),
//                       ),
//                       Padding(
//                         padding: EdgeInsets.only(
//                           top: MediaQuery.of(context).size.height / 3,
//                         ),
//                         child: Column(
//                           children: [
//                             Container(
//                               width: MediaQuery.of(context).size.width,
//                               decoration: const BoxDecoration(
//                                 color: Colors.white,
//                                 borderRadius: BorderRadius.only(
//                                   topLeft: Radius.circular(30),
//                                   topRight: Radius.circular(30),
//                                 ),
//                               ),
//                               child: Padding(
//                                 padding: const EdgeInsets.all(20),
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text(
//                                       profile.data.fullname ?? '',
//                                       style: const TextStyle(
//                                         fontSize: 20,
//                                         fontWeight: FontWeight.bold,
//                                       ),
//                                     ),
//                                     const SizedBox(height: 7),
//                                     Text('${profile.data.location}',
//                                         style: const TextStyle(fontSize: 16)),
//                                     const SizedBox(height: 10),
//                                     Text(profile.data.bio ?? ''),
//                                     const SizedBox(height: 20),
//                                     _buildDetailCard('Age',
//                                         parseAndRoundDouble(profile.data.age)),
//                                     const SizedBox(height: 20),
//                                     _buildDetailCard(
//                                         'Height',
//                                         parseAndRoundDouble(
//                                             profile.data.height)),
//                                     const SizedBox(height: 20),
//                                     _buildDetailCard(
//                                         'Weight',
//                                         parseAndRoundDouble(
//                                             profile.data.weight)),
//                                     const SizedBox(height: 20),
//                                     const Row(
//                                       children: [
//                                         Icon(Icons.star,
//                                             color: Colors.amberAccent),
//                                         SizedBox(width: 6),
//                                         Text(
//                                           'Interests',
//                                           style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               fontSize: 16),
//                                         ),
//                                       ],
//                                     ),
//                                     const SizedBox(height: 10),
//                                     _buildInterestsSection(profile),
//                                     const SizedBox(height: 20),
//                                     const Row(
//                                       children: [
//                                         Icon(Icons.language,
//                                             color: Colors.amberAccent),
//                                         SizedBox(width: 6),
//                                         Text(
//                                           'Languages',
//                                           style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               fontSize: 16),
//                                         ),
//                                       ],
//                                     ),
//                                     const SizedBox(height: 10),
//                                     _buildLanguagesSection(profile),
//                                     const SizedBox(height: 20),
//                                     const Row(
//                                       children: [
//                                         Icon(Icons.link_sharp,
//                                             color: Colors.amberAccent),
//                                         SizedBox(width: 6),
//                                         Text(
//                                           'References',
//                                           style: TextStyle(
//                                               fontWeight: FontWeight.bold,
//                                               fontSize: 16),
//                                         ),
//                                       ],
//                                     ),

//                                     Padding(
//                                       padding: const EdgeInsets.symmetric(
//                                           horizontal: 20, vertical: 8.0),
//                                       child: profile.data.references.isNotEmpty
//                                           ? Column(
//                                               crossAxisAlignment:
//                                                   CrossAxisAlignment.start,
//                                               children: [
//                                                 ...profile.data.references
//                                                     .split(',')
//                                                     .map((referenceLink) {
//                                                   return GestureDetector(
//                                                     onTap: () {
//                                                       _openWebView(context,
//                                                           referenceLink.trim());
//                                                     },
//                                                     child: Text(
//                                                       referenceLink.trim(),
//                                                       style: const TextStyle(
//                                                         fontSize: 12,
//                                                         color: Colors.blue,
//                                                         decoration:
//                                                             TextDecoration
//                                                                 .underline,
//                                                       ),
//                                                     ),
//                                                   );
//                                                 }).toList(),
//                                               ],
//                                             )
//                                           : const Center(
//                                               child: Text(
//                                                 'No references available',
//                                                 style: TextStyle(
//                                                     fontSize: 12,
//                                                     color: Colors.grey),
//                                               ),
//                                             ),

//                                     ),

//                                       // Reels Section
//                                     _buildSectionTitle('Reels', Icons.camera_rear_rounded),
//                                     const SizedBox(height: 10),
//                                     _buildReelButtons(context),
//                                     const SizedBox(height: 20),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                             const SizedBox(height: 40),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                 ],
//               ),
//             );
//           } else {
//             return const Center(child: Text('No data available'));
//           }
//         },
//       ),
//     );
//   }

//   Widget _buildDetailCard(String title, String value) {
//     return Container(
//       decoration: BoxDecoration(
//         border: Border.all(color: Colors.grey, width: 1.0),
//         borderRadius: BorderRadius.circular(5.0),
//       ),
//       padding: const EdgeInsets.all(8.0),
//       child: Row(
//         children: [
//           Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
//           const Spacer(),
//           Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
//         ],
//       ),
//     );
//   }

//   Widget _buildInterestsSection(ArtistDetilsData profile) {
//     return Container(
//       height: 35,
//       child: profile.data.intersts.isNotEmpty
//           ? ListView.builder(
//               scrollDirection: Axis.horizontal,
//               itemCount: profile.data.intersts.length,
//               itemBuilder: (context, index) {
//                 return Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 4.0),
//                   child: Chip(
//                     backgroundColor: Colors.black,
//                     label: Text(profile.data.intersts[index].name,
//                         style: const TextStyle(color: Colors.white)),
//                   ),
//                 );
//               },
//             )
//           : const Center(
//               child: Text(
//                 'No interests available',
//                 style: TextStyle(fontSize: 12, color: Colors.grey),
//               ),
//             ),
//     );
//   }

//   Widget _buildReelButtons(BuildContext context) {
//     return Row(
//       children: [
//         Expanded(
//           child: ElevatedButton.icon(
//             icon: const Icon(Icons.movie),
//             label: const Text('My Album'),
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.black,
//               textStyle: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
//               padding: const EdgeInsets.symmetric(vertical: 10),
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//               foregroundColor: Colors.white,
//             ),
//             onPressed: () {
//               Navigator.push(context, MaterialPageRoute(builder: (context) => const OrgArtistAlbum()));
//             },
//           ),
//         ),
//         const SizedBox(width: 10),
//         Expanded(
//           child: ElevatedButton.icon(
//             icon: const Icon(Icons.browse_gallery),
//             label: const Text('My Videos'),
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.black,
//               textStyle: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
//               padding: const EdgeInsets.symmetric(vertical: 10),
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//               foregroundColor: Colors.white,
//             ),
//             onPressed: () {
//               Navigator.push(context, MaterialPageRoute(builder: (context) => const GetAristVideos()));
//             },
//           ),
//         ),
//       ],
//     );
//   }

//     Widget _buildSectionTitle(String title, IconData icon) {
//     return Row(
//       children: [
//         Icon(icon, color: Colors.amberAccent),
//         const SizedBox(width: 6),
//         Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
//       ],
//     );
//   }

//   Widget _buildLanguagesSection(ArtistDetilsData profile) {
//     return Container(
//       height: 35,
//       child: profile.data.languages.isNotEmpty
//           ? ListView.builder(
//               scrollDirection: Axis.horizontal,
//               itemCount: profile.data.languages.length,
//               itemBuilder: (context, index) {
//                 return Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 4.0),
//                   child: Chip(
//                     backgroundColor: Colors.black,
//                     label: Text(profile.data.languages[index].name,
//                         style: const TextStyle(color: Colors.white)),
//                   ),
//                 );
//               },
//             )
//           : const Center(
//               child: Text(
//                 'No languages available',
//                 style: TextStyle(fontSize: 12, color: Colors.grey),
//               ),
//             ),
//     );
//   }
// }

// class ProfileScreenArtist extends StatefulWidget {
//   final int artistId;

//   const ProfileScreenArtist({Key? key, required this.artistId})
//       : super(key: key);

//   @override
//   State<ProfileScreenArtist> createState() => _ProfileScreenArtistState();
// }

// class _ProfileScreenArtistState extends State<ProfileScreenArtist> {
//   final TextEditingController _messageController = TextEditingController();
//   late Future<ArtistDetilsData> futureProfileData;
//   late Future<OrgMsgtoArtistData> futureOrgmsgtoAData;

//   @override
//   void initState() {
//     super.initState();
//     futureProfileData = _initializeProfileData();
//     futureOrgmsgtoAData = OrgMessage();
//   }

//   Future<ArtistDetilsData> _initializeProfileData() async {
//     final orgToken = await StorageUtil.getToken('organization');
//     return ApiServiceOrg().getArtistProfile(
//       context,
//       'Token $orgToken',
//       widget.artistId,
//     );
//   }

//   Future<OrgMsgtoArtistData> OrgMessage() async {
//     String messageText = _messageController.text.trim(); // Trim whitespace
//     if (messageText.isEmpty) {
//       showCustomSnackBar(context, "Please enter a message.");
//       return Future.error('Message is empty');
//     } else {
//       final orgToken = await StorageUtil.getToken('organization');
//       final apiServices = ApiServiceOrg();
//       return apiServices.orgMessagetoArtist(
//           context, 'Token $orgToken', widget.artistId, messageText);
//     }
//   }

//   void _showSendMessageDialog(BuildContext context) {
//     showDialog(
//       context: context,
//       builder: (BuildContext dialogContext) {
//         // Use local dialog context
//         return AlertDialog(
//           title: const Text("Send Message"),
//           content: TextField(
//             controller: _messageController,
//             maxLines: 3,
//             decoration: const InputDecoration(
//               hintText: "Enter your message here",
//               border: OutlineInputBorder(),
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () {
//                 Navigator.of(dialogContext).pop(); // Close only the dialog
//               },
//               child: const Text("Cancel"),
//             ),
//             ElevatedButton(
//               onPressed: () async {
//                 String messageText = _messageController.text.trim();
//                 if (messageText.isEmpty) {
//                   showCustomSnackBar(context, "Please enter a message.");
//                   return;
//                 }

//                 try {
//                   // Wait for OrgMessage to complete
//                   await OrgMessage();
//                   // Navigator.of(dialogContext).pop(); // Close the dialog after success
//                   // showCustomSnackBar(
//                   //   context,
//                   //   "Message sent successfully!",
//                   // );
//                   _messageController.clear(); // Clear the text field
//                 } catch (e) {
//                   showCustomSnackBar(
//                     context,
//                     "Failed to send message: $e",
//                   );
//                 }
//               },
//               child: const Text("Send"),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   String _parseAndRoundDouble(String? value) {
//     if (value == null || value.isEmpty) return 'N/A';
//     try {
//       return double.parse(value).round().toString();
//     } catch (_) {
//       return 'N/A';
//     }
//   }

//   Widget _buildSectionTitle(String title, IconData icon) {
//     return Row(
//       children: [
//         Icon(icon, color: Colors.amberAccent),
//         const SizedBox(width: 6),
//         Text(
//           title,
//           style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
//         ),
//       ],
//     );
//   }

//   Widget _buildDetailCard(String label, String value) {
//     return Container(
//       padding: const EdgeInsets.all(8.0),
//       decoration: BoxDecoration(
//         border: Border.all(color: Colors.grey, width: 1.0),
//         borderRadius: BorderRadius.circular(5.0),
//       ),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
//           Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
//         ],
//       ),
//     );
//   }

//   Widget _buildReelButtons(BuildContext context) {
//     return Row(
//       children: [
//         Expanded(
//           child: ElevatedButton.icon(
//             icon: const Icon(Icons.movie),
//             label: const Text('My Album'),
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.black,
//               textStyle: const TextStyle(
//                   color: Colors.white,
//                   fontSize: 16,
//                   fontWeight: FontWeight.bold),
//               padding: const EdgeInsets.symmetric(vertical: 10),
//               shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(10)),
//               foregroundColor: Colors.white,
//             ),
//             onPressed: () {
//               Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                       builder: (context) =>
//                           OrgArtistAlbum(artistId: widget.artistId)));
//             },
//           ),
//         ),
//         const SizedBox(width: 10),
//         Expanded(
//           child: ElevatedButton.icon(
//             icon: const Icon(Icons.browse_gallery),
//             label: const Text('My Videos'),
//             style: ElevatedButton.styleFrom(
//               backgroundColor: Colors.black,
//               textStyle: const TextStyle(
//                   color: Colors.white,
//                   fontSize: 16,
//                   fontWeight: FontWeight.bold),
//               padding: const EdgeInsets.symmetric(vertical: 10),
//               shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(10)),
//               foregroundColor: Colors.white,
//             ),
//             onPressed: () {
//               Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                       builder: (context) =>
//                           GetAristVideos(artistId: widget.artistId)));
//             },
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildChipList(List<String> items, String emptyMessage) {
//     return items.isNotEmpty
//         ? Wrap(
//             spacing: 8.0,
//             children: items
//                 .map((item) => Chip(
//                       backgroundColor: Colors.black,
//                       label: Text(item,
//                           style: const TextStyle(color: Colors.white)),
//                     ))
//                 .toList(),
//           )
//         : Center(
//             child:
//                 Text(emptyMessage, style: const TextStyle(color: Colors.grey)),
//           );
//   }

//   void _openWebView(BuildContext context, String url) {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => WebViewScreen(url: url),
//       ),
//     );
//   }

//   Widget _buildReferenceSection(String? references) {
//     if (references == null || references.trim().isEmpty) {
//       return const Center(
//         child: Text(
//           'No references available',
//           style: TextStyle(fontSize: 14, color: Colors.grey),
//         ),
//       );
//     }

//     return GestureDetector(
//       onTap: () => _openWebView(context, references.trim()),
//       child: Text(
//         references.trim(),
//         style: const TextStyle(
//           fontSize: 12,
//           color: Colors.blue,
//           decoration: TextDecoration.underline,
//         ),
//       ),
//     );
//   }

//   Widget _buildCertificationSection(String? certifications) {
//     return certifications == null || certifications.isEmpty
//         ? const Center(
//             child: Text('No certifications available',
//                 style: TextStyle(fontSize: 14, color: Colors.grey)))
//         : GestureDetector(
//             onTap: () {
//               Navigator.push(
//                   context,
//                   MaterialPageRoute(
//                       builder: (context) =>
//                           CertificateView(filePath: certifications)));
//             },
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.center,
//               children: [
//                 Text(certifications,
//                     style: const TextStyle(
//                         fontSize: 12,
//                         color: Colors.blue,
//                         decoration: TextDecoration.underline)),
//               ],
//             ),
//           );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: FutureBuilder<ArtistDetilsData>(
//         future: futureProfileData,
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           } else if (snapshot.hasError) {
//             return Center(child: Text('Error: ${snapshot.error}'));
//           } else if (snapshot.hasData) {
//             final profile = snapshot.data!;
//             return SingleChildScrollView(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.stretch,
//                 children: [
//                   _buildProfileHeader(profile),
//                   _buildProfileDetails(profile),
//                 ],
//               ),
//             );
//           }
//           return const Center(child: Text('No data found.'));
//         },
//       ),
//     );
//   }

//   Widget _buildProfileHeader(ArtistDetilsData profile) {
//     return Stack(
//       children: [
//         CachedNetworkImage(
//           imageUrl: profile.data.profilePic ?? '',
//           fit: BoxFit.cover,
//           width: double.infinity,
//           height: MediaQuery.of(context).size.height / 2.5,
//           placeholder: (context, url) => const Center(
//             child: Icon(Icons.person_outline, size: 100, color: Colors.grey),
//           ),
//           errorWidget: (context, url, error) =>
//               const Icon(Icons.error, size: 100),
//         ),
//         // Positioned(
//         //   top: 50,
//         //   left: 25,
//         //   child: GestureDetector(
//         //     onTap: () => Navigator.pop(context),
//         //     child:
//         //         const Icon(Icons.arrow_back_ios, size: 30, color: Colors.white),
//         //   ),
//         // ),

//         Positioned(
//           top: 45,
//           left: 5,
//           child: GestureDetector(
//             onTap: () => Navigator.pop(context),
//             child: Container(
//               width: 60, // Increase the width of the tappable area
//               height: 50, // Increase the height of the tappable area
//               alignment:
//                   Alignment.center, // Center the icon inside the container
//               decoration: BoxDecoration(
//                 color: Colors.transparent, // Ensure the container is tappable
//               ),
//               child: const Icon(
//                 Icons.arrow_back_ios,
//                 size: 25,
//                 color: Colors.white,
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildProfileDetails(ArtistDetilsData profile) {
//     return Padding(
//       padding: const EdgeInsets.all(20),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(profile.data.fullname ?? '',
//               style:
//                   const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
//           const SizedBox(height: 7),
//           Text(profile.data.location ?? '',
//               style: const TextStyle(fontSize: 16)),
//           const SizedBox(height: 10),
//           Text(profile.data.bio ?? ''),
//           const SizedBox(height: 20),
//          _buildDetailCard('Email', profile.data.email ?? 'No email available'),
//           const SizedBox(height: 20),
//           _buildDetailCard('Age', _parseAndRoundDouble(profile.data.age)),
//           const SizedBox(height: 20),
//           _buildDetailCard('Height', _parseAndRoundDouble(profile.data.height)),
//           const SizedBox(height: 20),
//           _buildDetailCard('Weight', _parseAndRoundDouble(profile.data.weight)),
//           const SizedBox(height: 20),
//          _buildDetailCard('Gender', profile.data.gender ?? 'No email available'),

//           const SizedBox(height: 20),
//           // Interests
//           _buildSectionTitle('Interests', Icons.star),
//           const SizedBox(height: 10),
//           _buildChipList(profile.data.intersts.map((e) => e.name).toList(),
//               'No interests available'),
//           const SizedBox(height: 20),

//           // Languages
//           _buildSectionTitle('Languages', Icons.language),
//           const SizedBox(height: 10),
//           _buildChipList(profile.data.languages.map((e) => e.name).toList(),
//               'No languages available'),
//           const SizedBox(height: 20),
//           // Reels Section
//           _buildSectionTitle('Reels', Icons.camera_rear_rounded),
//           const SizedBox(height: 10),
//           _buildReelButtons(context),
//           const SizedBox(height: 20),
//           // Certifications
//           _buildSectionTitle(
//               'Certifications', Icons.circle_notifications_rounded),
//           const SizedBox(height: 10),
//           _buildCertificationSection(profile.data.certifications),
//           const SizedBox(height: 20),

//           // References
//           _buildSectionTitle('References', Icons.link_sharp),
//           const SizedBox(height: 10),
//           _buildReferenceSection(profile.data.references),
//           const SizedBox(height: 20),

//           Row(children: [
//             _buildSectionTitle('MAA Association Member', Icons.card_membership),
//             Spacer(),
//             Theme(
//               data: Theme.of(context).copyWith(
//                 switchTheme: SwitchThemeData(
//                   thumbColor: MaterialStateProperty.resolveWith((states) {
//                     if (states.contains(MaterialState.disabled)) {
//                       return profile.data.membership
//                           ? const Color.fromRGBO(208, 170, 43, 1)
//                           : Colors.grey; // Thumb color
//                     }
//                     return Colors.grey;
//                   }),
//                   trackColor: MaterialStateProperty.resolveWith((states) {
//                     if (states.contains(MaterialState.disabled)) {
//                       return profile.data.membership
//                           ? const Color.fromRGBO(208, 170, 43, 1)
//                               .withOpacity(0.5)
//                           : Colors.grey.withOpacity(0.5); // Track color
//                     }
//                     return Colors.grey.withOpacity(0.5);
//                   }),
//                 ),
//               ),
//               child: Switch(
//                 value: profile.data.membership,
//                 onChanged: null, // Keeps it non-editable
//               ),
//             ),
//           ]),

//           const SizedBox(height: 20),

//           Container(
//             width: double
//                 .infinity, // Makes the button take the full width of its parent
//             child: ElevatedButton.icon(
//               icon: const Icon(Icons.chat_outlined),
//               label: const Text('Send Message'),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.black,
//                 textStyle: const TextStyle(
//                   color: Colors.white,
//                   fontSize: 16,
//                   fontWeight: FontWeight.bold,
//                 ),
//                 padding: const EdgeInsets.symmetric(vertical: 10),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(50),
//                 ),
//                 foregroundColor: Colors.white,
//               ),
//               onPressed: () {
//                 _showSendMessageDialog(context);
//               },
//             ),
//           )
//         ],
//       ),
//     );
//   }
// }

// Widget _buildChipList(List<String> items, String emptyMessage) {
//   return Container(
//     height: 35,
//     child: items.isNotEmpty
//         ? ListView.builder(
//             scrollDirection: Axis.horizontal,
//             itemCount: items.length,
//             itemBuilder: (context, index) {
//               return Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 4.0),
//                 child: Chip(
//                   backgroundColor: Colors.black,
//                   label: Text(items[index],
//                       style: const TextStyle(color: Colors.white)),
//                 ),
//               );
//             },
//           )
//         : Center(
//             child:
//                 Text(emptyMessage, style: const TextStyle(color: Colors.grey)),
//           ),
//   );
// }

class ProfileScreenArtist extends StatefulWidget {
  final int artistId;

  const ProfileScreenArtist({
    super.key,
    required this.artistId,
  });

  @override
  State<ProfileScreenArtist> createState() => _ProfileScreenArtistState();
}

class _ProfileScreenArtistState extends State<ProfileScreenArtist> {
  final TextEditingController _messageController = TextEditingController();
  Future<ArtistDetilsData>? _profileFuture;

  @override
  void initState() {
    super.initState();
    _profileFuture = _fetchProfile();
  }

  Future<ArtistDetilsData> _fetchProfile() async {
    final token = await StorageUtil.getToken('organization');
    return ApiServiceOrg().getArtistProfile(
      context,
      'Token $token',
      widget.artistId,
    );
  }

  Future<void> _sendMessage() async {
    final message = _messageController.text.trim();
    if (message.isEmpty) {
      showCustomSnackBar(context, "Please enter a message.");
      return;
    }

    final token = await StorageUtil.getToken('organization');
    await ApiServiceOrg().orgMessagetoArtist(
      context,
      'Token $token',
      widget.artistId,
      message,
    );

    _messageController.clear();
    Navigator.pop(context);
    showCustomSnackBar(context, "Message sent successfully!");
  }

  // ---------------- UI HELPERS ----------------

  String _safeValue(String? value) =>
      (value == null || value.isEmpty) ? 'N/A' : value;

  Widget _sectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Colors.amberAccent),
        const SizedBox(width: 6),
        Text(title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _detailRow(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(value),
        ],
      ),
    );
  }

  Widget _chipList(List<String> items, String emptyText) {
    if (items.isEmpty) {
      return Text(emptyText, style: const TextStyle(color: Colors.grey));
    }
    return Wrap(
      spacing: 8,
      children: items
          .map((e) => Chip(
                backgroundColor: Colors.black,
                label: Text(e, style: const TextStyle(color: Colors.white)),
              ))
          .toList(),
    );
  }

  // ---------------- MAIN BUILD ----------------

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;

    return Scaffold(
      body: FutureBuilder<ArtistDetilsData>(
        future: _profileFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: const AppLoadbar());
          }

          if (snapshot.hasError) {
            return Center(child: Text(snapshot.error.toString()));
          }

          final response = snapshot.data;
          if (response == null || response.data == null) {
            return const Center(child: Text('No profile data found'));
          }
          final profile = response.data;

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // -------- HEADER IMAGE --------
                Stack(
                  children: [
                    CachedNetworkImage(
                      imageUrl: profile.profilePic,
                      height: height / 2.5,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      memCacheHeight: 600, // battery friendly
                      placeholder: (_, __) => Container(
                        color: Colors.grey.shade300,
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.person_outline,
                          size: 100,
                          color: Colors.grey,
                        ),
                      ),
                      errorWidget: (_, __, ___) => Container(
                        color: Colors.grey.shade300,
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.person_outline,
                          size: 100,
                          color: Colors.grey,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 45,
                      left: 10,
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        icon: const Icon(
                          Icons.arrow_back_ios,
                          size: 25,
                          color: Colors.white,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ],
                ),

                // -------- DETAILS --------
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(profile.fullname,
                          style: const TextStyle(
                              fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 5),
                      Text(profile.location),
                      const SizedBox(height: 10),
                      Text(profile.bio),
                      const SizedBox(height: 20),
                      _detailRow('Email', _safeValue(profile.email)),
                      const SizedBox(height: 10),
                      _detailRow('Age', _safeValue(profile.age)),
                      const SizedBox(height: 10),
                      _detailRow('Height', _safeValue(profile.height)),
                      const SizedBox(height: 10),
                      _detailRow('Weight', _safeValue(profile.weight)),
                      const SizedBox(height: 10),
                      _detailRow('Gender', _safeValue(profile.gender)),
                      const SizedBox(height: 20),
                      _sectionTitle('Interests', Icons.star),
                      const SizedBox(height: 10),
                      _chipList(
                        profile.intersts.map((e) => e.name).toList(),
                        'No interests available',
                      ),
                      const SizedBox(height: 20),
                      _sectionTitle('Languages', Icons.language),
                      const SizedBox(height: 10),
                      _chipList(
                        profile.languages.map((e) => e.name).toList(),
                        'No languages available',
                      ),
                      const SizedBox(height: 20),
                      _sectionTitle('Reels', Icons.camera_alt),
                      const SizedBox(height: 10),
                      _buildReelButtons(),
                      const SizedBox(height: 20),
                      _sectionTitle(
                          'Certifications', Icons.circle_notifications),
                      const SizedBox(height: 10),
                      _buildCertificate(profile.certifications),
                      const SizedBox(height: 20),
                      _sectionTitle('References', Icons.link),
                      const SizedBox(height: 10),
                      _buildReference(profile.references),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          _sectionTitle(
                              'MAA Association Member', Icons.card_membership),
                          const Spacer(),
                          Switch(
                            value: profile.membership,
                            onChanged: (value) {
                              // handle change
                            },
                            activeColor: Colors.green, // thumb ON
                            activeTrackColor: Colors.greenAccent, // track ON
                            inactiveThumbColor: const Color.fromARGB(255, 136, 119, 12), // thumb OFF
                            inactiveTrackColor:
                                Colors.grey.shade400, // track OFF
                          )

                          // Switch(
                          //   value: profile.membership,
                          //   onChanged: null,
                          // )
                        ],
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.chat),
                          label: const Text(
                            'Send Message',
                            style: TextStyle(color: Colors.white),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(50),
                            ),
                          ),
                          onPressed: _openMessageDialog,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ---------------- EXTRA UI ----------------

  Widget _buildReelButtons() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            icon: const Icon(Icons.movie),
            label: const Text('My Album'),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => OrgArtistAlbum(artistId: widget.artistId),
                ),
              );
            },
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: ElevatedButton.icon(
            icon: const Icon(Icons.video_library),
            label: const Text('My Videos'),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => GetAristVideos(artistId: widget.artistId),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCertificate(String value) {
    if (value.isEmpty) {
      return const Text('No certifications available',
          style: TextStyle(color: Colors.grey));
    }
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => CertificateView(filePath: value),
        ),
      ),
      child: Text(value,
          style: const TextStyle(
              color: Colors.blue, decoration: TextDecoration.underline)),
    );
  }

  Widget _buildReference(String value) {
    if (value.isEmpty) {
      return const Text('No references available',
          style: TextStyle(color: Colors.grey));
    }
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => WebViewScreen(url: value),
        ),
      ),
      child: Text(value,
          style: const TextStyle(
              color: Colors.blue, decoration: TextDecoration.underline)),
    );
  }

  void _openMessageDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Send Message'),
        content: TextField(
          controller: _messageController,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText: 'Enter message',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(onPressed: _sendMessage, child: const Text('Send')),
        ],
      ),
    );
  }
}
