import 'package:casting/pages/screens/artistscreens/home_screen.dart';
import 'package:casting/pages/screens/artistscreens/my_album.dart';
import 'package:casting/pages/screens/artistscreens/my_videos.dart';
import 'package:casting/pages/screens/artistscreens/my_drawer_artist.dart';
import 'package:casting/utils/drawerscreenbase.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class Reels extends StatefulWidget {
  const Reels({super.key});

  @override
  State<Reels> createState() => _ReelsState();
}

class _ReelsState extends State<Reels> {
  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
    double screenHeight = MediaQuery.of(context).size.height;
    double bottomPadding = screenHeight * 0.22; // 15% from the bottom

    return DrawerScreenBase(
      home: const HomeScreen(),
      child: Scaffold(
        key: _scaffoldKey,
        drawer: MyDrawerArtist(), // Your custom drawer widget
        body: Stack(
          children: [
            // Background image at the bottom
            Positioned(
              child: SvgPicture.asset(
                'assets/images/reels_bg.svg',
                fit: BoxFit.cover,
              ),
            ),
      
            // Main content area
            SafeArea(
              child: Column(
                children: [
                  // Custom title header
                  Padding(
                    padding: const EdgeInsets.only(left: 12.0, top: 8.0),
                    child: Row(
                      children: [
                        // Optional drawer button
                        IconButton(
                          icon: const Icon(Icons.menu),
                          onPressed: () {
                            _scaffoldKey.currentState
                                ?.openDrawer(); // Open drawer
                          },
                        ),
                        const SizedBox(width: 4),
                        const Text(
                          'Showreel',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
      
                  // Cards for "My Album" and "My Videos"
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: EdgeInsets.only(bottom: bottomPadding),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              height: 140,
                              width: 140,
                              child: GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) => const MyAlbum()));
                                },
                                child: const Card(
                                  color: Colors.black,
                                  child: Padding(
                                    padding: EdgeInsets.all(12.0),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.photo_album,
                                          size: 50,
                                          color: Colors.white,
                                        ),
                                        SizedBox(height: 10),
                                        Text(
                                          'My Album',
                                          style: TextStyle(
                                              fontSize: 18, color: Colors.white),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(
                                width: 20), // Add spacing between cards
                            Container(
                              height: 140,
                              width: 140,
                              child: GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (context) =>
                                              const MyVideos()));
                                },
                                child: const Card(
                                  color: Colors.black,
                                  child: Padding(
                                    padding: EdgeInsets.all(12.0),
                                    child: Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.video_library,
                                          size: 50,
                                          color: Colors.white,
                                        ),
                                        SizedBox(height: 10),
                                        Text(
                                          'My Videos',
                                          style: TextStyle(
                                              fontSize: 18, color: Colors.white),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
