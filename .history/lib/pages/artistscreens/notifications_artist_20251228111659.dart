import 'package:casting/pages/apiservice/apiservices_artist.dart';
import 'package:casting/pages/artistscreens/my_drawer_artist.dart';
import 'package:casting/pages/model/orgmodel/org_notification_data.dart';
import 'package:casting/utils/app_loadbar.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';


class NotificationsArtist extends StatefulWidget {
  const NotificationsArtist({Key? key}) : super(key: key);

  @override
  State<NotificationsArtist> createState() => _NotificationsArtistState();
}

class _NotificationsArtistState extends State<NotificationsArtist> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late final Future<OrgNotificationData> _futureNotifications;

  @override
  void initState() {
    super.initState();
    _futureNotifications = _fetchNotifications();
  }

  Future<OrgNotificationData> _fetchNotifications() async {
    try {
      final token = await StorageUtil.getToken('artist');
      return await ApiServicesArtist()
          .artistNotification(context, 'Token $token');
    } catch (e) {
      debugPrint('Notification fetch error: $e');
      return OrgNotificationData(
        status: false,
        statusCode: 0,
        code: 0,
        message: 'Failed to fetch notifications',
        data: const [],
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);

    return Scaffold(
      key: _scaffoldKey,
      drawer: const MyDrawerArtist(),
      body: FutureBuilder<OrgNotificationData>(
        future: _futureNotifications,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: AppLoadbar());
          }

          if (!snapshot.hasData || snapshot.data == null) {
            return const Center(child: Text('No data available'));
          }

          final notifications = snapshot.data!.data;

          return SafeArea(
            child: Stack(
              children: [
                Positioned(
                  bottom: 0,
                  child: SvgPicture.asset(
                    'assets/images/notification.svg',
                    height: media.size.height / 1.8,
                    fit: BoxFit.cover,
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Header(scaffoldKey: _scaffoldKey),
                    Expanded(
                      child: notifications.isEmpty
                          ? _EmptyState(mediaHeight: media.size.height)
                          : ListView.builder(
                              padding: const EdgeInsets.only(bottom: 20),
                              itemCount: notifications.length,
                              itemBuilder: (_, index) =>
                                  _NotificationCard(
                                notification: notifications[index],
                                onView: _showMessageDialog,
                              ),
                            ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

 void _showMessageDialog(BuildContext context, String message) {
  showDialog(
    context: context,
    builder: (_) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.info_outline, size: 40, color: Colors.orange),
            const SizedBox(height: 15),
            const Text('Message',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('OK',style: TextStyle(color: Colors.black),),
            ),
          ],
        ),
      ),
    ),
  );
}
}

/* ----------------------------- SMALL WIDGETS ----------------------------- */

class _Header extends StatelessWidget {
  final GlobalKey<ScaffoldState> scaffoldKey;

  const _Header({required this.scaffoldKey});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 20),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.menu, color: Colors.black),
            onPressed: () => scaffoldKey.currentState?.openDrawer(),
          ),
          const SizedBox(width: 4),
          const Text(
            'Notifications',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  final double mediaHeight;

  const _EmptyState({required this.mediaHeight});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: mediaHeight * 0.25),
      child: const Center(
        child: Text(
          'No Notifications Available',
          style: TextStyle(fontSize: 14),
        ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final dynamic notification;
  final Function(BuildContext, String) onView;

  const _NotificationCard({
    required this.notification,
    required this.onView,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      child: Card(
        elevation: 4,
        color: Colors.black,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Avatar(imageUrl: notification.organization.profilePic),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notification.organization.fullname,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      notification.message ?? 'No Message',
                      style: const TextStyle(color: Colors.white),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 5),
                    SizedBox(
                      width: 80,
                      height: 30,
                      child: TextButton(
                        onPressed: () =>
                            onView(context, notification.message ?? ''),
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.amber,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          'View',
                          style:
                              TextStyle(color: Colors.black, fontSize: 10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (!notification.isRead)
                const Padding(
                  padding: EdgeInsets.only(left: 10),
                  child: CircleAvatar(
                    radius: 5,
                    backgroundColor: Colors.amber,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String imageUrl;

  const _Avatar({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 20,
      backgroundColor: Colors.grey[300],
      child: imageUrl.isEmpty
          ? const Icon(Icons.person, color: Colors.grey)
          : ClipOval(
              child: Image.network(
                imageUrl,
                width: 40,
                height: 40,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) =>
                    const Icon(Icons.person, color: Colors.grey),
                loadingBuilder: (_, child, progress) =>
                    progress == null
                        ? child
                        : const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
              ),
            ),
    );
  }
}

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
