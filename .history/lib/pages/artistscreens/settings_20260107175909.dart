import 'package:casting/pages/artistscreens/my_drawer_artist.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class Settings extends StatelessWidget {
  const Settings({super.key});

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
    return Scaffold(
      key: _scaffoldKey,
      drawer: MyDrawerArtist(), // Your custom drawer widget
      body: Stack(
        children: [
          // Background image at the bottom
          Positioned(
            bottom: 0,
            right: 0,
            left: 0,
            child: SvgPicture.asset(
              'assets/images/setting_bg.svg',
              fit: BoxFit.fitWidth,
            ),
          ),

          // Main content
          SafeArea(
            child: Column(
              children: [
                // Custom title header
                Padding(
                  padding: const EdgeInsets.only(left: 12.0, top: 8.0),
                  child: Row(
                    children: [
                      // Hamburger menu button to open drawer
                      IconButton(
                        icon: const Icon(Icons.menu),
                        onPressed: () {
                          _scaffoldKey.currentState
                              ?.openDrawer(); // Open drawer when the menu icon is pressed
                        },
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        'Settings',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),

                // Settings options
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTextWithLine('Privacy & Policies'),
                      const SizedBox(height: 20),
                      _buildTextWithLine('Terms & Conditions'),
                      const SizedBox(height: 20),
                      _buildTextWithLine('Help & Feedback'),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Helper method to create Text with line below
  Widget _buildTextWithLine(String text) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text,
            style: const TextStyle(fontSize: 14, color: Colors.black),
          ),
          Container(
            height: 1.0,
            color: Colors.black12,
          ),
        ],
      ),
    );
  }
}
