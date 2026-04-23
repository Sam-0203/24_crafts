import 'package:casting/pages/apiservice/apiservices_org.dart';
import 'package:casting/pages/model/orgmodel/org_notification_data.dart';
import 'package:casting/pages/organization/my_drawer_org.dart';
import 'package:casting/pages/organization/profile_screen_artist.dart';
import 'package:casting/utils/app_loadbar.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';




// class NotificationsOrg extends StatefulWidget {
//   const NotificationsOrg({Key? key}) : super(key: key);

//   @override
//   State<NotificationsOrg> createState() => _NotificationsArtistState();
// }

// class _NotificationsArtistState extends State<NotificationsOrg> {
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
//       final orgToken = await StorageUtil.getToken('organization');
//       final apiServices = ApiServiceOrg();
//       // Fetch the notifications
//       return await apiServices.orgNotification(context, 'Token $orgToken');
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
//     return FutureBuilder<OrgNotificationData>(
//       future: futureNotifications,
//       builder: (context, snapshot) {
//         // Common AppBar
//         final appBar = AppBar(
//           titleSpacing: 0,
//           title: const Text(
//             'Notifications',
//             style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
//             textAlign: TextAlign.start,
//           ),
//           centerTitle: false,
//         );

//         // Common Drawer
//         final drawer = MyDrawerOrg(scaffoldKey: _scaffoldKey);

//         // Loading State
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return Scaffold(
//             appBar: appBar,
//             drawer: drawer,
//             body: const Center(
//               child: const AppLoadbar()
//             ),
//           );
//         }

//         // Error State
//         if (snapshot.hasError) {
//           return Scaffold(
//             appBar: appBar,
//             drawer: drawer,
//             body: Center(
//               child: Text('Error: ${snapshot.error}'),
//             ),
//           );
//         }

//         // Data Loaded State
//         if (snapshot.hasData && snapshot.data != null) {
//           final notificationsData = snapshot.data!;
//           final notifications = notificationsData.data;

//           return Scaffold(
//             appBar: appBar,
//             drawer: drawer,
//             body: Stack(
//               children: [
//                 // Background image
//                 Positioned(
//                   bottom: 0,
//                   child: SvgPicture.asset(
//                     'assets/images/notification.svg',
//                     fit: BoxFit.cover,
//                     height: MediaQuery.of(context).size.height / 1.8,
//                   ),
//                 ),
//                 notifications.isNotEmpty
//                     ? ListView.builder(
//                         itemCount: notifications.length,
//                         itemBuilder: (context, index) {
//                           final notification = notifications[index];
//                           return GestureDetector(
//                             onTap: () {
//                               Navigator.push(
//                                 context,
//                                 MaterialPageRoute(
//                                   builder: (context) => ProfileScreenArtist(
//                                     artistId: notification.artist.id,
//                                   ),
//                                 ),
//                               );
//                             },
//                             child: Padding(
//                               padding: const EdgeInsets.symmetric(
//                                   horizontal: 15, vertical: 8),
//                               child: Card(
//                                 elevation: 4,
//                                 color: Colors.black,
//                                 child: Padding(
//                                   padding: const EdgeInsets.all(8.0),
//                                   child: Row(
//                                     crossAxisAlignment:
//                                         CrossAxisAlignment.start,
//                                     children: [
//                                       CircleAvatar(
//                                         radius: 20,
//                                       //   backgroundColor: Colors.transparent,
//                                         child: ClipOval(
//                                       //     child: SvgPicture.network(
//                                       //       '${notification.artist.profilePic}',
//                                       //       fit: BoxFit.cover,
//                                       //       placeholderBuilder: (BuildContext
//                                       //               context) =>
//                                       //           SvgPicture.asset(
//                                       //               'assets/icons/user_icon.svg'),
//                                             // height: 40,
//                                             // width: 40,
//                                       //     ),
//                                       //   ),
//                                       // ),

                                   
//                                      child : Image.network(
//                                         '${notification.artist.profilePic}', // Network image URL
//                                         fit: BoxFit.cover,
//                                         height: 40,
//                                         width: 40,
//                                         loadingBuilder: (BuildContext context,
//                                             Widget child,
//                                             ImageChunkEvent? loadingProgress) {
//                                           if (loadingProgress == null) {
//                                             // Image fully loaded
//                                             return child;
//                                           }
//                                           // Keep showing the placeholder SVG while loading
//                                           return SvgPicture.asset(
//                                             'assets/icons/user_icon.svg',
//                                             height: 40,
//                                             width: 40,
//                                           );
//                                         },
//                                         errorBuilder: (BuildContext context,
//                                             Object error,
//                                             StackTrace? stackTrace) {
//                                           // Fallback to the placeholder SVG if there's an error loading the image
//                                           return SvgPicture.asset(
//                                             'assets/icons/user_icon.svg',
//                                             height: 40,
//                                             width: 40,
//                                           );
//                                         },
//                                       ),
//                                       ),
//                                       ),
//                                       const SizedBox(width: 10),
//                                       Expanded(
//                                         child: Column(
//                                           crossAxisAlignment:
//                                               CrossAxisAlignment.start,
//                                           children: [
//                                             Text(
//                                               '${notification.artist.fullname}',
//                                               style: const TextStyle(
//                                                 fontSize: 14,
//                                                 fontWeight: FontWeight.bold,
//                                                 color: Colors.white,
//                                               ),
//                                             ),
//                                             const SizedBox(height: 3),
//                                             Text(
//                                               '${notification.message}',
//                                               style: const TextStyle(
//                                                 color: Colors.white,
//                                               ),
//                                               overflow: TextOverflow.ellipsis,
//                                             ),
//                                             const SizedBox(height: 5),
//                                           ],
//                                         ),
//                                       ),
//                                       const SizedBox(width: 10),
//                                       Visibility(
//                                         visible: !notification.isRead,
//                                         child: Container(
//                                           width: 10,
//                                           height: 10,
//                                           decoration: const BoxDecoration(
//                                             color: Colors.amber,
//                                             shape: BoxShape.circle,
//                                           ),
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           );
//                         },
//                       )
//                     : Center(
//                         child: Padding(
//                           padding: EdgeInsets.only(
//                               bottom:
//                                   MediaQuery.of(context).size.height * 0.20),
//                           child: const Text(
//                             'No Notifications Available',
//                             style: TextStyle(color: Colors.black, fontSize: 18),
//                           ),
//                         ),
//                       ),
//               ],
//             ),
//           );
//         }

//         // Fallback: No Data
//         return Scaffold(
//           appBar: appBar,
//           drawer: drawer,
//           body: const Center(
//             child: Text('No Notifications Available'),
//           ),
//         );
//       },
//     );
//   }
// }

//   @override
//   Widget build(BuildContext context) {
//     return FutureBuilder<OrgNotificationData>(
//         future: futureNotifications,
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return Scaffold(
//               appBar: AppBar(
//                 titleSpacing: 0,
//                 title: const Text(
//                   'Notifications',
//                   style: TextStyle(fontSize: 18,fontWeight: FontWeight.bold),
//                   textAlign: TextAlign.start,
//                 ),
//                 centerTitle: false,
//               ),
//               drawer: MyDrawerOrg(
//                 scaffoldKey: _scaffoldKey,
//               ),
//               body: const Center(
//                 child: CircularProgressIndicator(),
//               ),
//             );
//           } else if (snapshot.hasError) {
//             return Scaffold(
//               appBar: AppBar(
//                 titleSpacing: 0,
//                 title: const Text(
//                   'Notifications',
//                   style: TextStyle(fontSize: 18,fontWeight: FontWeight.bold),
//                   textAlign: TextAlign.start,
//                 ),
//                 centerTitle: false,
//               ),
//               drawer: MyDrawerOrg(
//                 scaffoldKey: _scaffoldKey,
//               ),
//               body: Center(
//                 child: Text('Error: ${snapshot.error}'),
//               ),
//             );
//           } else if (snapshot.hasData && snapshot.data != null) {
//             final notificationsData = snapshot.data!;
//             final notifications = notificationsData.data;

//             return Scaffold(
//               appBar: AppBar(
//                 titleSpacing: 0,
//                 title: const Text(
//                   'Notifications',
//                   style: TextStyle(fontSize: 18,fontWeight: FontWeight.bold) ,
//                   textAlign: TextAlign.start,
//                 ),
//               ),
//               drawer: MyDrawerOrg(
//                 scaffoldKey: _scaffoldKey,
//               ),
//               body: Stack(
//                 children: [
//                   Positioned(
//                     bottom: 0,
//                     child: SvgPicture.asset(
//                       'assets/images/notification.svg',
//                       fit: BoxFit.cover,
//                       height: MediaQuery.of(context).size.height / 1.8,
//                     ),
//                   ),
//                   notifications
//                           .isNotEmpty // Check if the notifications list is not empty
//                       ? ListView.builder(
//                           itemCount: notifications.length,
//                           itemBuilder: (context, index) {
//                             final notification = notifications[index];
//                             return GestureDetector(
//                               onTap: () {
//                                 final notification = notifications[index];

//                                 Navigator.push(
//                                   context,
//                                   MaterialPageRoute(
//                                     builder: (context) => ProfileScreenArtist(
//                                       artistId: notification.artist.id,
//                                     ),
//                                   ),
//                                 );
//                               },
//                               child: Padding(
//                                 padding: const EdgeInsets.symmetric(
//                                     horizontal: 15, vertical: 8),
//                                 child: Card(
//                                   elevation: 4,
//                                   color: Colors.black,
//                                   child: Padding(
//                                     padding: const EdgeInsets.all(8.0),
//                                     child: Row(
//                                       crossAxisAlignment:
//                                           CrossAxisAlignment.start,
//                                       children: [
//                                         CircleAvatar(
//                                           radius: 20,
//                                           backgroundColor: Colors.transparent,
//                                           child: ClipOval(
//                                             child: SvgPicture.network(
//                                               '${notification.artist.profilePic}',
//                                               fit: BoxFit.cover,
//                                               placeholderBuilder: (BuildContext
//                                                       context) =>
//                                                   SvgPicture.asset(
//                                                       'assets/icons/user_icon.svg'),
//                                               height: 40,
//                                               width: 40,
//                                             ),
//                                           ),
//                                         ),
//                                         const SizedBox(width: 10),
//                                         Expanded(
//                                           child: Column(
//                                             crossAxisAlignment:
//                                                 CrossAxisAlignment.start,
//                                             children: [
//                                               Text(
//                                                 '${notification.artist.fullname}', // Display organization
//                                                 style: const TextStyle(
//                                                   fontSize: 14,
//                                                   fontWeight: FontWeight.bold,
//                                                   color: Colors.white,
//                                                 ),
//                                               ),
//                                               const SizedBox(height: 3),
//                                               Text(
//                                                 '${notification.message}', // Display message
//                                                 style: const TextStyle(
//                                                     color: Colors.white),
//                                                 overflow: TextOverflow.ellipsis,
//                                               ),
//                                               const SizedBox(height: 5),
//                                             ],
//                                           ),
//                                         ),
//                                         const SizedBox(width: 10),
//                                         Visibility(
//                                           visible: !notification.isRead,
//                                           child: Container(
//                                             width: 10,
//                                             height: 10,
//                                             decoration: const BoxDecoration(
//                                               color: Colors.amber,
//                                               shape: BoxShape.circle,
//                                             ),
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             );
//                           },
//                         )
//                       : Center(
//                           child: Padding(
//                             padding: EdgeInsets.only(
//                                 bottom:
//                                     MediaQuery.of(context).size.height * 0.20),
//                             child: const Text(
//                               'No Notifications Available',
//                               style:
//                                   TextStyle(color: Colors.black, fontSize: 18),
//                             ),
//                           ),
//                         ),
//                 ],
//               ),
//             );
//           } else {
//             return Scaffold(
//               appBar: AppBar(
//                 titleSpacing: 0,
//                 title: const Text(
//                   'Notifications',
//                   textAlign: TextAlign.start,
//                 ),
//               ),
//               drawer: MyDrawerOrg(
//                 scaffoldKey: _scaffoldKey,
//               ),
//               body: const Center(
//                 child: Padding(
//                   padding: EdgeInsets.only(bottom: 40), // Add bottom padding
//                   child: Text(
//                     'No Notifications Available',
//                     style: TextStyle(
//                         color: Colors.black,
//                         fontSize: 18), // Set text color to black
//                   ),
//                 ),
//               ),
//             );
//           }
//         });
//   }
// }
