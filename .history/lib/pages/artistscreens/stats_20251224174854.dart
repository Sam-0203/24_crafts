import 'dart:convert';

import 'package:casting/pages/apiservice/apiconstants.dart';
import 'package:casting/pages/artistscreens/my_drawer_artist.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class Stats extends StatefulWidget {
  const Stats({super.key});

  @override
  _StatsState createState() => _StatsState();
}

class _StatsState extends State<Stats> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _appliedCount = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchAppliedCount();
  }

  Future<void> _fetchAppliedCount() async {
    try {
      final token = await StorageUtil.getToken('artist');
      if (token == null) return;

      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.applied_count}'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': "Token $token",
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          _appliedCount = data['connected_post_count'] ?? 0;
          _isLoading = false;
        });
      } else {
        print('Failed to fetch count: ${response.statusCode}');
        setState(() => _isLoading = false);
      }
    } catch (e) {
      print('Exception fetching applied count: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final todayDate = DateFormat('dd MMM yyyy').format(DateTime.now());
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      key: _scaffoldKey,
      drawer: const MyDrawerArtist(),
      body: Stack(
        children: [
          // Background image
          Positioned.fill(
            child: SvgPicture.asset(
              'assets/images/my_stats_bg.svg',
              fit: BoxFit.cover,
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.menu),
                        onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                      ),
                      const SizedBox(width: 4),
                      const Text(
                        'My Stats',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),

                  // Loading indicator or applied count
                  Center(
                    child: _isLoading
                        ? const CircularProgressIndicator()
                        : Column(
                            children: [
                              const Text(
                                'You applied for',
                                style: TextStyle(fontSize: 16),
                              ),
                              const SizedBox(height: 10),
                              Card(
                                color: Colors.black,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: screenWidth * 0.15,
                                    vertical: 20,
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        '$_appliedCount',
                                        style: const TextStyle(
                                          fontSize: 70,
                                          color: Colors.white,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const Text(
                                        'Roles',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.white,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 20),
                              Card(
                                color: Colors.black,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 12, horizontal: 20),
                                  child: Text(
                                    todayDate,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w500,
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
          ),
        ],
      ),
    );
  }
}


// class Stats extends StatefulWidget {
//   const Stats({super.key});

//   @override
//   _StatsState createState() => _StatsState();
// }

// class _StatsState extends State<Stats> {
//   final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
//   int _appliedCount = 0; // Variable to hold the count

//   @override
//   void initState() {
//     super.initState();
//     // Replace 'your_token' with the actual token you need to use
//     applyCount('your_token'); 
//   }

//   Future<void> applyCount(String token) async {
//     try {
//       token = (await StorageUtil.getToken('artist'))!;
//       final response = await http.get(
//         Uri.parse('${ApiConstants.baseUrl}${ApiConstants.applied_count}'),
//         headers: {
//           'Content-Type': 'application/json; charset=UTF-8',
//           'Authorization': "Token $token", // Make sure the token is formatted correctly
//         },
//       );

//       if (response.statusCode == 200) {
//         final data = json.decode(response.body);
//         setState(() {
//           _appliedCount = data['connected_post_count']; // Update state with the count
//         });
//         print(_appliedCount);
//       } else {
//         print('Failed to get count: ${response.statusCode}');
//         print('Response body: ${response.body}');
//         throw Exception('Failed to get count with status code: ${response.statusCode}');
//       }
//     } catch (e) {
//       print('Exception occurred during get count: $e');
//       throw Exception('Failed to get count: $e');
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     String todayDate = DateFormat('dd MMM yyyy').format(DateTime.now());
//     return Scaffold(
//       key: _scaffoldKey,
//       drawer: MyDrawerArtist(), // Your custom drawer widget
//       body: Stack(
//         children: [
//           // Background image at the bottom
//           Positioned(
//             bottom: 0,
//             right: 0,
//             left: 0,
//             child: SvgPicture.asset(
//               'assets/images/my_stats_bg.svg',
//               fit: BoxFit.cover,
//             ),
//           ),
          
//           // Main content
//           SafeArea(
//             child: Column(
//               children: [
//                 // Custom title header
//                 Padding(
//                   padding: const EdgeInsets.only(left: 12.0, top: 8.0),
//                   child: Row(
//                     children: [
//                       // Hamburger menu button to open drawer
//                       IconButton(
//                         icon: const Icon(Icons.menu),
//                         onPressed: () {
//                           _scaffoldKey.currentState?.openDrawer(); // Open drawer when the menu icon is pressed
//                         },
//                       ),
//                       const SizedBox(width: 4),
//                       const Text(
//                         'My Stats',
//                         style: TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
                
//                 // Stats content
//                 const SizedBox(height: 40),
//                 const Text(
//                   'You applied for',
//                   style: TextStyle(
//                     fontSize: 16,
//                   ),
//                 ),
//                 const SizedBox(height: 10),
//                 Card(
//                   color: Colors.black,
//                   child: Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
//                     child: Column(
//                       children: [
//                         Text(
//                           '$_appliedCount', // Display the count here
//                           style: const TextStyle(
//                             fontSize: 70,
//                             color: Colors.white,
//                             fontWeight: FontWeight.w500,
//                           ),
//                         ),
//                         const Text(
//                           'Roles',
//                           style: TextStyle(
//                             fontSize: 14,
//                             color: Colors.white,
//                             fontWeight: FontWeight.w500,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 20),
//                 Card(
//                   color: Colors.black,
//                   child: Padding(
//                     padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
//                     child: Column(
//                       children:  [
//                         Text(
//                           '$todayDate',
//                           style: TextStyle(
//                             fontSize: 18,
//                             color: Colors.white,
//                             fontWeight: FontWeight.w500,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }