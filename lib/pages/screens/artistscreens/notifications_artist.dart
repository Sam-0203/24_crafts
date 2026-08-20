import 'package:casting/service/apiservice/apiservices_artist.dart';
import 'package:casting/pages/screens/artistscreens/home_screen.dart';
import 'package:casting/pages/screens/artistscreens/my_drawer_artist.dart';
import 'package:casting/model/orgmodel/org_notification_data.dart';
import 'package:casting/utils/app_loadbar.dart';
import 'package:casting/utils/drawerscreenbase.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class NotificationsArtist extends StatefulWidget {
  final bool fromHome;

  const NotificationsArtist({
    Key? key,
    this.fromHome = false,
  }) : super(key: key);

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

    return DrawerScreenBase(
      home: const HomeScreen(),
      child: Scaffold(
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
              top: true,
              bottom: true,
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
                      _Header(
                        scaffoldKey: _scaffoldKey,
                        showBackButton: widget.fromHome,
                      ),
                      Expanded(
                        child: notifications.isEmpty
                            ? _EmptyState(mediaHeight: media.size.height)
                            : ListView.builder(
                                padding: const EdgeInsets.only(bottom: 20),
                                itemCount: notifications.length,
                                itemBuilder: (_, index) => SizedBox(
                                  child: _NotificationCard(
                                    notification: notifications[index],
                                    onView: _showMessageDialog,
                                  ),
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
                child: const Text(
                  'OK',
                  style: TextStyle(color: Colors.black),
                ),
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
  final bool showBackButton;

  const _Header({
    required this.scaffoldKey,
    required this.showBackButton,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 20),
      child: Row(
        children: [
          IconButton(
            icon: Icon(
              showBackButton ? Icons.arrow_back_ios_new : Icons.menu,
              color: Colors.black,
            ),
            onPressed: showBackButton
                ? () => Navigator.pop(context)
                : () => scaffoldKey.currentState?.openDrawer(),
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
                    const SizedBox(height: 4),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          formatNotificationDateTime(notification),
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.white60,
                          ),
                        ),
                        const Spacer(),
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
                loadingBuilder: (_, child, progress) => progress == null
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

String formatNotificationDateTime(Data notification) {
  final DateTime utcTime = DateTime.parse(notification.timestamp);
  final DateTime localTime = utcTime.toLocal();

  final hour = localTime.hour % 12 == 0 ? 12 : localTime.hour % 12;
  final minute = localTime.minute.toString().padLeft(2, '0');
  final amPm = localTime.hour >= 12 ? 'PM' : 'AM';

  final day = localTime.day.toString().padLeft(2, '0');
  final month = localTime.month.toString().padLeft(2, '0');
  final year = localTime.year;

  return "$day/$month/$year  $hour:$minute $amPm";
}
