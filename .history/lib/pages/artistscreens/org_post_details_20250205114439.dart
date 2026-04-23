import 'package:cached_network_image/cached_network_image.dart';
import 'package:casting/pages/apiservice/apiservices_artist.dart';
import 'package:casting/pages/artistscreens/home_screen.dart';
import 'package:casting/pages/model/artistmodel/org_detailed_post_data.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:casting/utils/web_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class OrgPostDetails extends StatefulWidget {
  final int artistId;

  const OrgPostDetails({Key? key, required this.artistId}) : super(key: key);

  @override
  State<OrgPostDetails> createState() => _OrgPostDetailsState();
}

class _OrgPostDetailsState extends State<OrgPostDetails> {
  late Future<OrgDetailedPostData?> futurePostDetails = Future(() => null);
  Future<void>? futureconnect;
  bool _isClicked = false;

  @override
  void initState() {
    super.initState();
    fetchOrgDetails();
  }

  void fetchOrgDetails() async {
    print('id ${widget.artistId}');
    final artistToken = await StorageUtil.getToken('artist');
    setState(() {
      futurePostDetails = ApiServicesArtist()
          .orgDetailedPost('Token $artistToken', widget.artistId);
    });
  }

  Future<void> artistConnect(int id) async {
    print('id $id');
    final artistToken = await StorageUtil.getToken('artist');
    final apiService = ApiServicesArtist();
    try {
      setState(() {
        _isClicked = true;
      });
      futureconnect =
          apiService.artistOrgConnect(context, 'Token $artistToken', id);
          fetchOrgDetails();
      // Navigator.pushAndRemoveUntil(
      //     context,
      //     MaterialPageRoute(builder: (context) => const HomeScreen()),
      //     (route) => false);
    } catch (e) {
      print("Error data: $e");
      setState(() {});
    }
  }

  void _openWebView(BuildContext context, String url) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            WebViewScreen(url: url), // Navigate to WebViewScreen
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //    appBar: AppBar(
      //     title: Text('Organization Profile', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),),
      //   backgroundColor: Colors.amber,
      // ),
      body: FutureBuilder<OrgDetailedPostData?>(
        future: futurePostDetails,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          } else if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          } else if (!snapshot.hasData || snapshot.data == null) {
            return const Center(
              child: Text('No data available'),
            );
          } else {
            final orgDetails = snapshot.data!;
            final organization = orgDetails.data.organization;
            final profilePic = organization.profilePic;

            return SingleChildScrollView(
              child: Column(
                children: [
                  Stack(
                    children: [
                      Container(
                        width: MediaQuery.of(context).size.width,
                        height: MediaQuery.of(context).size.height / 2.5,
                        child: CachedNetworkImage(
                          imageUrl: profilePic.isNotEmpty ? profilePic : '',
                          fit: BoxFit.fill,
                          placeholder: (BuildContext context, String url) {
                            // Display SVG placeholder while the image is loading
                            return Center(
                              child: SvgPicture.asset(
                                'assets/icons/user_icon.svg',
                                fit: BoxFit.fill,
                              ),
                            );
                          },
                          errorWidget: (BuildContext context, String url,
                              dynamic error) {
                            // Error widget if the image fails to load
                            return SvgPicture.asset(
                              'assets/icons/user_icon.svg',
                              fit: BoxFit.fill,
                            );
                          },
                        ),
                      ),
                      Positioned(
                        top: 45,
                        left: 5,
                        child: GestureDetector(
                          onTap: () {
                            Navigator.pop(context);
                          },
                          child: Container(
                            width: 60,
                            height: 50,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: Colors
                                  .transparent, // Ensure it registers taps
                              shape: BoxShape.rectangle,
                            ),
                            child: const Icon(
                              Icons.arrow_back_ios,
                              size: 25,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(
                            top: MediaQuery.of(context).size.height / 3),
                        child: Column(
                          children: [
                            Container(
                                width: MediaQuery.of(context).size.width,
                                decoration: const BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.only(
                                    topLeft: Radius.circular(30),
                                    topRight: Radius.circular(30),
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          organization.fullname,
                                          style: const TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold),
                                        ),
                                        Text(
                                          organization.location,
                                          style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w400),
                                        ),
                                        const SizedBox(
                                          height: 10,
                                        ),
                                        Text(
                                          organization.bio,
                                          style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.normal),
                                        ),
                                        const SizedBox(
                                          height: 10,
                                        ),
                                        const Row(
                                          children: [
                                            Icon(
                                              Icons.language,
                                              color: Colors.amberAccent,
                                            ),
                                            SizedBox(width: 6),
                                            Text(
                                              'Languages',
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 10),
                                        Container(
                                          height: 35,
                                          child: organization
                                                  .languages.isNotEmpty
                                              ? ListView.builder(
                                                  scrollDirection:
                                                      Axis.horizontal,
                                                  itemCount: organization
                                                      .languages.length,
                                                  itemBuilder:
                                                      (context, index) {
                                                    return Padding(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                          horizontal: 4.0),
                                                      child: Chip(
                                                        backgroundColor:
                                                            Colors.black,
                                                        label: Text(
                                                          organization
                                                              .languages[index]
                                                              .name,
                                                          style:
                                                              const TextStyle(
                                                                  color: Colors
                                                                      .white),
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                )
                                              : const Center(
                                                  child: Text(
                                                    'No Languages available',
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      color: Colors.grey,
                                                    ),
                                                  ),
                                                ),
                                        ),
                                        const SizedBox(
                                          height: 20,
                                        ),
                                        const Row(
                                          children: [
                                            Icon(
                                              Icons.language,
                                              color: Colors.amberAccent,
                                            ),
                                            SizedBox(width: 6),
                                            Text(
                                              'Platforms',
                                              style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 16),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 10),
                                        Container(
                                          height: 35,
                                          child: organization
                                                  .platforms.isNotEmpty
                                              ? ListView.builder(
                                                  scrollDirection:
                                                      Axis.horizontal,
                                                  itemCount: organization
                                                      .platforms.length,
                                                  itemBuilder:
                                                      (context, index) {
                                                    return Padding(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                          horizontal: 4.0),
                                                      child: Chip(
                                                        backgroundColor:
                                                            Colors.black,
                                                        label: Text(
                                                          organization
                                                              .platforms[index]
                                                              .name,
                                                          style:
                                                              const TextStyle(
                                                                  color: Colors
                                                                      .white),
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                )
                                              : const Center(
                                                  child: Text(
                                                    'No platforms available',
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      color: Colors.grey,
                                                    ),
                                                  ),
                                                ),
                                        ),
                                        const SizedBox(
                                          height: 20,
                                        ),
                                        Column(
                                          children: [
                                            _buildSectionTitle(
                                                'References', Icons.link_sharp),
                                            const SizedBox(height: 10),
                                            organization.references != null &&
                                                    organization
                                                        .references.isNotEmpty
                                                ? Padding(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        vertical: 4.0),
                                                    child: GestureDetector(
                                                      onTap: () {
                                                        _openWebView(
                                                            context,
                                                            organization
                                                                .references
                                                                .trim());
                                                      },
                                                      child: Container(
                                                        alignment: Alignment
                                                            .centerLeft,
                                                        child: Text(
                                                          organization
                                                              .references
                                                              .trim(),
                                                          style:
                                                              const TextStyle(
                                                            fontSize: 14,
                                                            color: Colors.blue,
                                                            decoration:
                                                                TextDecoration
                                                                    .underline,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  )
                                                : const Text(
                                                    'No references available',
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      color: Colors.grey,
                                                    ),
                                                  ),
                                            const SizedBox(height: 20),
                                          ],
                                        ),
                                        const SizedBox(
                                          height: 10,
                                        ),
                                        Card(
                                          color: const Color.fromRGBO(
                                              208, 170, 43, 1),
                                          elevation: 10,
                                          child: Padding(
                                            padding: const EdgeInsets.all(12.0),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  orgDetails.data
                                                          .characterTitle ??
                                                      'No name available',
                                                  style: const TextStyle(
                                                      fontSize: 18,
                                                      fontWeight:
                                                          FontWeight.bold),
                                                ),
                                                const SizedBox(height: 8),
                                                Text(
                                                  orgDetails.data.lookingFor ??
                                                      'No data available',
                                                  style: const TextStyle(
                                                      fontSize: 15,
                                                      fontWeight:
                                                          FontWeight.normal),
                                                ),
                                                const SizedBox(height: 15),
                                                Row(
                                                  children: [
                                                    const Icon(
                                                        Icons.calendar_today),
                                                    const SizedBox(width: 8),
                                                    Text(
                                                      orgDetails
                                                              .data.lastDate ??
                                                          'No data available',
                                                      style: const TextStyle(
                                                          fontSize: 14,
                                                          fontWeight: FontWeight
                                                              .normal),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 8),
                                                Row(
                                                  children: [
                                                    const Icon(Icons.person),
                                                    const SizedBox(width: 8),
                                                    Text(
                                                      orgDetails.data.gender ??
                                                          'No data available',
                                                      style: const TextStyle(
                                                          fontSize: 12,
                                                          fontWeight: FontWeight
                                                              .normal),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 8),
                                                Row(
                                                  children: [
                                                    const Icon(Icons.cake),
                                                    const SizedBox(width: 8),
                                                    Text(
                                                      orgDetails.data.age ??
                                                          'No data available',
                                                      style: const TextStyle(
                                                          fontSize: 12,
                                                          fontWeight: FontWeight
                                                              .normal),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        const SizedBox(
                                          height: 20,
                                        ),
                                        Center(
                                          child: AnimatedContainer(
                                            duration: const Duration(
                                                milliseconds: 300),
                                            curve: Curves.easeInOut,
                                            child: ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    orgDetails.data.isConnected
                                                        ? Colors.green
                                                        : Colors.black,
                                                foregroundColor: Colors.white,
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 15,
                                                        horizontal: 40),
                                              ),
                                              onPressed: (orgDetails
                                                          .data.isConnected ||
                                                      _isClicked)
                                                  ? null // Button remains disabled during API call
                                                  : () async {
                                                      await artistConnect(
                                                          orgDetails.data.id);
                                                    },
                                              child: AnimatedSwitcher(
                                                duration: const Duration(
                                                    milliseconds: 300),
                                                child: orgDetails
                                                        .data.isConnected
                                                    ? const Text('Connected',
                                                        key: ValueKey(
                                                            'Connected'))
                                                    : const Text('Connect',
                                                        key: ValueKey(
                                                            'Connect')),
                                              ),
                                            ),
                                          ),
                                        ),

                                        // Center(
                                        //   child: AnimatedContainer(
                                        //     duration: const Duration(
                                        //         milliseconds: 300),
                                        //     curve: Curves.easeInOut,
                                        //     child: ElevatedButton(
                                        //       style: ElevatedButton.styleFrom(
                                        //         backgroundColor: orgDetails
                                        //                 .data.isConnected
                                        //             ? Colors.green
                                        //             : Colors
                                        //                 .black, // Change color based on connected state
                                        //         foregroundColor: Colors.white,
                                        //         padding:
                                        //             const EdgeInsets.symmetric(
                                        //                 vertical: 15,
                                        //                 horizontal: 40),
                                        //       ),
                                        //       onPressed: orgDetails
                                        //                   .data.isConnected ||
                                        //               _isClicked
                                        //           ? null // Disable button if already connected or in progress
                                        //           : () async {
                                        //               setState(() {
                                        //                 _isClicked =
                                        //                     true; // Disable button temporarily
                                        //               });
                                        //               await artistConnect(
                                        //                   orgDetails.data.id);
                                        //               setState(() {
                                        //                 _isClicked =
                                        //                     false; // Re-enable button after API call
                                        //               });
                                        //             },
                                        //       child: AnimatedSwitcher(
                                        //         duration: const Duration(
                                        //             milliseconds: 300),
                                        //         child:
                                        //             orgDetails.data.isConnected
                                        //                 ? const Text(
                                        //                     'Connected',
                                        //                     key: ValueKey(
                                        //                         'Connected'), // Key for text animation
                                        //                   )
                                        //                 : const Text(
                                        //                     'Connect',
                                        //                     key: ValueKey(
                                        //                         'Connect'), // Key for text animation
                                        //                   ),
                                        //       ),
                                        //     ),
                                        //   ),
                                        // ),
                                        const SizedBox(
                                          height: 20,
                                        ),
                                      ]),
                                ))
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          }
        },
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Colors.amberAccent),
        const SizedBox(width: 6),
        Text(title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ],
    );
  }
}
