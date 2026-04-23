import 'package:casting/pages/apiservice/apiservices_artist.dart';
import 'package:casting/pages/artistscreens/my_drawer_artist.dart';
import 'package:casting/pages/model/orgmodel/org_notification_data.dart';
import 'package:casting/utils/app_loadbar.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

// class NotificationsArtist extends StatefulWidget {
//   const NotificationsArtist({Key? key}) : super(key: key);

//   @override
//   State<NotificationsArtist> createState() => _NotificationsArtistState();
// }

// class _NotificationsArtistState extends State<NotificationsArtist> {
//   final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
//   Future<OrgNotificationData>? futureNotifications;

//   @override
//   void initState() {
//     super.initState();
//     // Initialize the future
//     futureNotifications = fetchNotifications();
//   }

//   Future<OrgNotificationData> fetchNotifications() async {
//     try {
//       final orgToken = await StorageUtil.getToken('artist');
//       final apiServices = ApiServicesArtist();
//       // Fetch the notifications
//       return await apiServices.artistNotification(context, 'Token $orgToken');
//     } catch (e) {
//       print("Error fetching notifications: $e");
//       // Return a default or empty OrgNotificationData object if an error occurs
//       return OrgNotificationData(
//         status: false,
//         statusCode: 0,
//         code: 0,
//         message: 'Failed to fetch notifications',
//         data: [],
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       key: _scaffoldKey, // Set key to control drawer state
//       drawer: MyDrawerArtist(), // Your custom drawer widget

//       body: FutureBuilder<OrgNotificationData>(
//         future: futureNotifications,
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: const AppLoadbar());
//           } else if (snapshot.hasError) {
//             return Center(child: Text('Error: ${snapshot.error}'));
//           } else if (snapshot.hasData && snapshot.data != null) {
//             final notificationsData = snapshot.data!;
//             final notifications = notificationsData.data;

//             return SafeArea(
//               child: Stack(
//                 children: [
//                   Positioned(
//                     bottom: 0,
//                     child: SvgPicture.asset(
//                       'assets/images/notification.svg',
//                       fit: BoxFit.cover,
//                       height: MediaQuery.of(context).size.height / 1.8,
//                     ),
//                   ),
//                   Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Padding(
//                         padding: EdgeInsets.only(
//                             top: 10, left: 10, right: 10, bottom: 20),
//                         child: Row(
//                           children: [
//                             IconButton(
//                               icon: const Icon(Icons.menu, color: Colors.black),
//                               onPressed: () {
//                                 _scaffoldKey.currentState
//                                     ?.openDrawer(); // Open drawer when button is pressed
//                               },
//                             ),
//                             const SizedBox(width: 4),
//                             const Text(
//                               'Notifications',
//                               style: TextStyle(
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.bold,
//                                 color: Colors.black,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                       Expanded(
//                         child: notifications.isNotEmpty
//                             ? ListView.builder(
//                                 itemCount: notifications.length,
//                                 itemBuilder: (context, index) {
//                                   final notification = notifications[index];
//                                   return GestureDetector(
//                                     onTap: () {
//                                       // Handle tap on notification (if needed)
//                                     },
//                                     child: Padding(
//                                       padding: const EdgeInsets.symmetric(
//                                           horizontal: 15, vertical: 8),
//                                       child: Card(
//                                         elevation: 4,
//                                         color: Colors.black,
//                                         child: Padding(
//                                           padding: const EdgeInsets.all(8.0),
//                                           child: Row(
//                                             crossAxisAlignment:
//                                                 CrossAxisAlignment.start,
//                                             children: [
//                                               CircleAvatar(
//   radius: 20,
//   backgroundColor: Colors.transparent,
//   child: ClipOval(
//     child: Image.network(
//       notification.organization.profilePic.isNotEmpty
//           ? notification.organization.profilePic
//           : '', // fallback if empty
//       fit: BoxFit.cover,
//       height: 40,
//       width: 40,
//       errorBuilder: (context, error, stackTrace) {
//         // Default Flutter icon placeholder
//         return Container(
//           height: 40,
//           width: 40,
//           color: Colors.grey[300],
//           child: const Icon(
//             Icons.person,
//             color: Colors.grey,
//             size: 24,
//           ),
//         );
//       },
//       loadingBuilder: (context, child, loadingProgress) {
//         if (loadingProgress == null) return child;
//         return Container(
//           height: 40,
//           width: 40,
//           color: Colors.grey[300],
//           child: const Center(
//             child: CircularProgressIndicator(
//               strokeWidth: 2,
//               color: Colors.grey,
//             ),
//           ),
//         );
//       },
//     ),
//   ),
// ),
//                                               const SizedBox(width: 10),
//                                               Expanded(
//                                                 child: Column(
//                                                   crossAxisAlignment:
//                                                       CrossAxisAlignment.start,
//                                                   children: [
//                                                     Text(
//                                                       '${notification.organization.fullname}',
//                                                       style: TextStyle(
//                                                         fontSize: 14,
//                                                         fontWeight:
//                                                             FontWeight.bold,
//                                                         color: Colors.white,
//                                                       ),
//                                                     ),
//                                                     const SizedBox(height: 3),
//                                                     Text(
//                                                       '${notification.message ?? 'No Message'}',
//                                                       style: TextStyle(
//                                                           color: Colors.white),
//                                                       overflow:
//                                                           TextOverflow.ellipsis,
//                                                     ),
//                                                     const SizedBox(height: 5),
//                                                     Align(
//                                                       alignment:
//                                                           Alignment.bottomLeft,
//                                                       child: SizedBox(
//                                                         width:
//                                                             80, // Set the width of the button
//                                                         height:
//                                                             30, // Set the height of the button
//                                                         child: TextButton(
//                                                           onPressed: () {
//                                                             _showMessageDialog(
//                                                               context,
//                                                               '${notification.message}',
//                                                             );
//                                                           },
//                                                           style: TextButton
//                                                               .styleFrom(
//                                                             backgroundColor:
//                                                                 Colors.amber,
//                                                             shape:
//                                                                 RoundedRectangleBorder(
//                                                               borderRadius:
//                                                                   BorderRadius
//                                                                       .circular(
//                                                                           10.0),
//                                                             ),
//                                                             padding:
//                                                                 const EdgeInsets
//                                                                     .symmetric(
//                                                                     vertical: 0,
//                                                                     horizontal:
//                                                                         0), // Reduced padding to make it compact
//                                                           ),
//                                                           child: const Text(
//                                                             'View',
//                                                             style: TextStyle(
//                                                                 color: Colors
//                                                                     .black,
//                                                                 fontSize:
//                                                                     10), // Adjust font size if necessary
//                                                           ),
//                                                         ),
//                                                       ),
//                                                     ),
//                                                   ],
//                                                 ),
//                                               ),
//                                               const SizedBox(width: 10),
//                                               Visibility(
//                                                 visible: !notification.isRead,
//                                                 child: Container(
//                                                   width: 10,
//                                                   height: 10,
//                                                   decoration:
//                                                       const BoxDecoration(
//                                                     color: Colors.amber,
//                                                     shape: BoxShape.circle,
//                                                   ),
//                                                 ),
//                                               ),
//                                             ],
//                                           ),
//                                         ),
//                                       ),
//                                     ),
//                                   );
//                                 },
//                               )
//                             : Center(
//                                 child: Padding(
//                                   padding: EdgeInsets.only(
//                                       bottom:
//                                           MediaQuery.of(context).size.height *
//                                               0.25),
//                                   child: const Text(
//                                     'No Notifications Available',
//                                     style: TextStyle(
//                                         color: Colors.black, fontSize: 14),
//                                   ),
//                                 ),
//                               ),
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

//   void _showMessageDialog(BuildContext context, String message) {
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           backgroundColor: const Color.fromARGB(255, 250, 239, 206),
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(15.0),
//           ),
//           title: const Center(
//             child: Text(
//               'Message',
//               style: TextStyle(
//                 fontSize: 20,
//                 fontWeight: FontWeight.bold,
//                 color: Colors.black,
//               ),
//             ),
//           ),
//           content: Container(
//             width: double.infinity,
//             child: Text(
//               message,
//               style: const TextStyle(
//                 fontSize: 16,
//                 color: Colors.black87,
//               ),
//               textAlign: TextAlign.center,
//             ),
//           ),
//           actions: <Widget>[
//             Center(
//               child: TextButton(
//                 onPressed: () {
//                   Navigator.of(context).pop(); // Dismiss the dialog
//                 },
//                 child: const Text(
//                   'OK',
//                   style: TextStyle(
//                     fontSize: 16,
//                     color: Colors.blue,
//                   ),
//                 ),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }
// }
