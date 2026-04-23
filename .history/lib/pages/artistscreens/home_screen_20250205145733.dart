import 'package:cached_network_image/cached_network_image.dart';
import 'package:casting/pages/apiservice/apiservices_artist.dart';
import 'package:casting/pages/artistscreens/my_drawer_artist.dart';
import 'package:casting/pages/artistscreens/notifications_artist.dart';
import 'package:casting/pages/artistscreens/org_post_details.dart';
import 'package:casting/pages/errorhanling/connectivity_baseWidget.dart';
import 'package:casting/pages/model/artistmodel/org_post_list_data.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'dart:async';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Future<OrgPostListData>? futureOrgListData;
  Future<void>? futureconnect;
  String? artistName;
  late ScrollController _scrollController;
  List<Data> originalList = []; // Original list of organizations
  List<Data> filteredList = []; // Filtered list based on search query
  TextEditingController searchController =
      TextEditingController(); // Controller for search input
  bool isSearching = false; // Track if the user is searching
  Timer? _debounce;
  final FocusNode _focusNode = FocusNode();
  bool _showNoDataMessage = false;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    fetchList();
    fetchOrgName();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    searchController.dispose();
    _debounce?.cancel();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Refresh data when returning to the screen
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await fetchOrgName();
    });
  }

  Future<void> fetchOrgName() async {
    artistName = await StorageUtil.getArtistName();
  }

  Future<void> fetchList() async {
    final artistToken = await StorageUtil.getToken('artist');
    final apiService = ApiServicesArtist();
    try {
      setState(() {
        isLoading = true; // Start loading
      });
      artistName = await StorageUtil.getArtistName();
      setState(() {});
      // setState(() {
      futureOrgListData = apiService.orgPostList(context, 'Token $artistToken');
      // });
      futureOrgListData?.then((data) {
        setState(() {
          originalList = data.data; // Store original data
          filteredList =
              originalList; // Initially set filtered list to original
          _showNoDataMessage = originalList.isEmpty;
          isLoading = false;
        });
      });
    } catch (e) {
      print("Error fetching data: $e");
      futureOrgListData = Future.error("Failed to fetch data.");
      setState(() {});
    }
  }

  Future<void> artistConnect(int id) async {
    print('id $id');
    final artistToken = await StorageUtil.getToken('artist');
    final apiService = ApiServicesArtist();
    try {
      // Wait for the connection response
      await apiService.artistOrgConnect(context, 'Token $artistToken', id);

      // Fetch the updated list to refresh the connection status
      await fetchList(); // Ensure this is awaited to refresh the state
    } catch (e) {
      print("Error connecting artist: $e");
    }
  }

  // Future<void> artistConnect(int id) async {
  //   print('id $id');
  //   final artistToken = await StorageUtil.getToken('artist');
  //   final apiService = ApiServicesArtist();
  //   try {
  //     futureconnect =
  //         apiService.artistOrgConnect(context, 'Token $artistToken', id);
  //     fetchList();
  //   } catch (e) {
  //     print("Error data: $e");
  //   }
  // }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      filterSearchResults(query);
    });
  }

  void filterSearchResults(String query) {
    List<Data> searchResults = [];
    if (query.isNotEmpty) {
      searchResults = originalList
          .where((item) => item.organization.fullname
              .toLowerCase()
              .contains(query.toLowerCase()))
          .toList();
    } else {
      searchResults = originalList; // Reset to original list if query is empty
    }

    setState(() {
      filteredList = searchResults; // Update the filtered list
    });
    setState(() {
      filteredList = searchResults;
      _showNoDataMessage =
          searchResults.isEmpty; // Update the message display flag
    });
  }

  Future<void> _onRefresh() async {
    // Fetch the list again when the user swipes to refresh
    fetchList();
  }

  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

    return ConnectivityBaseWidget(
      child: GestureDetector(
        onTap: () {
          // Close the keyboard when tapping outside
          if (_focusNode.hasFocus) {
            _focusNode.unfocus();
          }
        },
        child: Scaffold(
          key: _scaffoldKey,
          extendBodyBehindAppBar: true,
          drawer: const MyDrawerArtist(),
          body: Stack(
            children: [
              SvgPicture.asset(
                'assets/images/home_bg.svg', // Background image
                fit: BoxFit.cover,
                height: MediaQuery.of(context).size.height / 1.8,
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Custom Header
                  Container(
                    padding: EdgeInsets.only(
                      top: MediaQuery.of(context).padding.top +
                          10, // Adjust for status bar
                      left: 5,
                      right: 5,
                      bottom: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            // Hamburger menu icon to open the drawer
                            IconButton(
                              icon: const Icon(Icons.menu, color: Colors.white),
                              onPressed: () {
                                _scaffoldKey.currentState?.openDrawer();
                              },
                            ),
                            const SizedBox(width: 2),
                            if (!isSearching)
                              const Text(
                                '',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                          ],
                        ),
                        // Search Bar or Actions
                        Row(
                          children: [
                            isSearching
                                ? Container(
                                    width:
                                        MediaQuery.of(context).size.width * 0.5,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: TextField(
                                      controller: searchController,
                                      autofocus: true,
                                      decoration: const InputDecoration(
                                        hintText: "Search...",
                                        hintStyle:
                                            TextStyle(color: Colors.white70),
                                        border: InputBorder.none,
                                        contentPadding: EdgeInsets.symmetric(
                                            horizontal: 16.0),
                                      ),
                                      style:
                                          const TextStyle(color: Colors.white),
                                      onChanged: _onSearchChanged,
                                      onSubmitted: (value) {
                                        setState(() {
                                          isSearching = false;
                                          searchController.clear();
                                          filteredList = originalList;
                                        });
                                      },
                                    ),
                                  )
                                : const SizedBox(),
                            IconButton(
                              icon: Icon(
                                isSearching ? Icons.close : Icons.search,
                                color: Colors.white,
                                size: 22,
                              ),
                              onPressed: () {
                                setState(() {
                                  if (isSearching) {
                                    searchController.clear();
                                    filterSearchResults('');
                                    isSearching = false;
                                    _focusNode.unfocus();
                                  } else {
                                    isSearching = true;
                                    _focusNode.requestFocus();
                                  }
                                });
                              },
                            ),
                            IconButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) =>
                                          const NotificationsArtist()),
                                );
                              },
                              icon: const Icon(
                                Icons.notifications,
                                color: Colors.white,
                                size: 22,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(left: 16.0, top: 16.0),
                    child: Text(
                      'Welcome',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(left: 16.0),
                    child: Text(
                      '$artistName',
                      style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.normal,
                          color: Colors.white),
                    ),
                  ),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: _onRefresh, // Call refresh function
                      child: isLoading
                          ? Center(
                              child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // Transparent background with specific size
                                Container(
                                  width: 300, // Set a specific width
                                  height: 200, // Set a specific height
                                  color: Colors.white.withOpacity(
                                      0.9), // Semi-transparent color
                                ),
                                // Centered content
                                Center(
                                  child: Padding(
                                    padding: EdgeInsets.only(
                                      bottom:
                                          MediaQuery.of(context).size.height *
                                              0,
                                    ),
                                    child: Image.asset(
                                        'assets/images/progrssbar6.gif'),
                                  ),
                                ),
                              ],
                            ))
                          : _showNoDataMessage
                              ? const Center(
                                  child: Text(
                                    "No Data Found",
                                    style: TextStyle(
                                      fontSize: 20,
                                    ),
                                  ),
                                )
                              : ListView.builder(
                                  itemCount: filteredList
                                      .length, // Show filtered list or original list
                                  itemBuilder: (context, index) {
                                    final orgPost = filteredList[index];

                                    final orgProfilePic =
                                        orgPost.organization.profilePic;
                                    final organizationName =
                                        orgPost.organization.fullname ??
                                            'Unknown';
                                    final characterTitle =
                                        orgPost.characterTitle ?? 'No Title';
                                    final lastDate =
                                        orgPost.lastDate ?? 'No Date';
                                    final age = orgPost.age ?? 'No Age';

                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 12),
                                      child: GestureDetector(
                                        onTap: () {
                                          // Close the keyboard
                                          FocusScope.of(context).unfocus();

                                          // Clear search input and reset filtered list
                                          setState(() {
                                            searchController.clear();
                                            filteredList = originalList;
                                            isSearching =
                                                false; // Hide the search bar
                                          });

                                          // Navigate to OrgPostDetails
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  OrgPostDetails(
                                                      artistId: orgPost.id),
                                            ),
                                          );
                                        },

                                        child: Stack(
                                          children: [
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 12.0),
                                              child: Center(
                                                child: Container(
                                                  width: MediaQuery.of(context)
                                                          .size
                                                          .width *
                                                      1, // Use a percentage of screen width
                                                  height: MediaQuery.of(context)
                                                          .size
                                                          .height *
                                                      0.30, // Use a percentage of screen height
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            15),
                                                  ),
                                                  child: SvgPicture.asset(
                                                    'assets/images/bg_post.svg',
                                                    fit: BoxFit.cover,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            Positioned(
                                              top: MediaQuery.of(context)
                                                      .size
                                                      .height *
                                                  0.050, // 10% from the top
                                              left: MediaQuery.of(context)
                                                      .size
                                                      .width *
                                                  0.45, // 10% from the right
                                              child: SizedBox(
                                                width: MediaQuery.of(context)
                                                        .size
                                                        .width *
                                                    0.7, // Use a percentage of screen width
                                                child: Row(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.end,
                                                  children: [
                                                    CachedNetworkImage(
                                                      imageUrl: orgProfilePic,
                                                      imageBuilder: (context,
                                                              imageProvider) =>
                                                          CircleAvatar(
                                                        radius: 14,
                                                        backgroundImage:
                                                            imageProvider,
                                                      ),
                                                      placeholder: (context,
                                                              url) =>
                                                          const CircleAvatar(
                                                        radius: 14,
                                                        backgroundColor:
                                                            Colors.grey,
                                                        child: Icon(
                                                            Icons.person,
                                                            color:
                                                                Colors.white),
                                                      ),
                                                      errorWidget: (context,
                                                              url, error) =>
                                                          const CircleAvatar(
                                                        radius: 14,
                                                        backgroundColor:
                                                            Colors.grey,
                                                        child: Icon(Icons.error,
                                                            color: Colors.red),
                                                      ),
                                                    ),
                                                    const SizedBox(width: 7),
                                                    Flexible(
                                                      child: Text(
                                                        organizationName,
                                                        style: const TextStyle(
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: Colors.black,
                                                        ),
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        maxLines: 2,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                            Positioned(
                                              top: MediaQuery.of(context)
                                                      .size
                                                      .height *
                                                  0.11, // 15% from the top
                                              left: MediaQuery.of(context)
                                                      .size
                                                      .width *
                                                  0.4, // 40% from the left
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .center,
                                                    children: [
                                                      const Icon(Icons.message),
                                                      const SizedBox(width: 10),
                                                      Text(
                                                        characterTitle,
                                                        style: const TextStyle(
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.normal,
                                                          color: Colors.black,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  Row(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .center,
                                                    children: [
                                                      const Icon(Icons
                                                          .date_range_outlined),
                                                      const SizedBox(width: 10),
                                                      Text(
                                                        lastDate,
                                                        style: const TextStyle(
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.normal,
                                                          color: Colors.black,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  Row(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .center,
                                                    children: [
                                                      const Icon(Icons.person),
                                                      const SizedBox(width: 10),
                                                      Text(
                                                        age,
                                                        style: const TextStyle(
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.normal,
                                                          color: Colors.black,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Positioned(
                                              top: MediaQuery.of(context)
                                                      .size
                                                      .height *
                                                  0.14, // 20% from the top
                                              right: MediaQuery.of(context)
                                                      .size
                                                      .width *
                                                  0.08, // 10% from the right
                                              child: Column(
                                                children: [
                                                  Row(
                                                    children: [
                                                      if (orgPost.gender
                                                          .contains('Male'))
                                                        Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                                  horizontal:
                                                                      4.0),
                                                          child: CircleAvatar(
                                                            radius: 14,
                                                            backgroundColor:
                                                                Colors
                                                                    .transparent,
                                                            child: SvgPicture.asset(
                                                                'assets/icons/male.svg'),
                                                          ),
                                                        ),
                                                      if (orgPost.gender
                                                          .contains('Female'))
                                                        Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                                  horizontal:
                                                                      4.0),
                                                          child: CircleAvatar(
                                                            radius: 14,
                                                            backgroundColor:
                                                                Colors
                                                                    .transparent,
                                                            child: SvgPicture.asset(
                                                                'assets/icons/female.svg'),
                                                          ),
                                                        ),
                                                      if (orgPost.gender
                                                          .contains('Other'))
                                                        Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                                  horizontal:
                                                                      4.0),
                                                          child: CircleAvatar(
                                                            radius: 14,
                                                            backgroundColor:
                                                                Colors
                                                                    .transparent,
                                                            child: SvgPicture.asset(
                                                                'assets/icons/other.svg'),
                                                          ),
                                                        ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),

                                            Positioned(
                                              bottom: MediaQuery.of(context)
                                                      .size
                                                      .height *
                                                  0.045,
                                              right: MediaQuery.of(context)
                                                      .size
                                                      .width *
                                                  0.1,
                                              child: ElevatedButton(
                                                style: ButtonStyle(
                                                  foregroundColor:
                                                      MaterialStateProperty.all<
                                                          Color>(Colors.white),
                                                  backgroundColor:
                                                      MaterialStateProperty.all<
                                                          Color>(
                                                    orgPost.isConnected
                                                        ? Colors.green
                                                        : const Color.fromRGBO(
                                                            208, 170, 43, 1),
                                                  ),
                                                  minimumSize:
                                                      MaterialStateProperty.all<
                                                          Size>(Size(10, 30)),
                                                ),
                                                onPressed: orgPost.isConnected
                                                    ? null // Disable button if already connected
                                                    : () async {
                                                        await artistConnect(
                                                            orgPost.id);
                                                        setState(() {
                                                          // After the connection attempt, check the updated state.
                                                          // You can also directly check if `orgPost` state has been updated
                                                          // to change its connected status or make another API call if needed.
                                                        });
                                                      },

                                                // onPressed: orgPost.isConnected
                                                //     ? null // Disable button if already connected
                                                //     : () async {
                                                //         await artistConnect(
                                                //             orgPost.id);
                                                //       },
                                                child: Text(
                                                  orgPost.isConnected
                                                      ? 'Connected'
                                                      : 'Connect',
                                                  style:
                                                      TextStyle(fontSize: 11),
                                                ),
                                              ),
                                            )

                                            // Positioned(
                                            //   bottom: MediaQuery.of(context)
                                            //           .size
                                            //           .height *
                                            //       0.045, // 10% from the bottom
                                            //   right: MediaQuery.of(context)
                                            //           .size
                                            //           .width *
                                            //       0.1, // 10% from the right
                                            //   child: Container(
                                            //     child: ElevatedButton(
                                            //       style: ButtonStyle(
                                            //           foregroundColor:
                                            //               MaterialStateProperty
                                            //                   .all<Color>(
                                            //                       Colors.white),
                                            //           backgroundColor:
                                            //               MaterialStateProperty
                                            //                   .all<Color>(
                                            //             orgPost.isConnected
                                            //                 ? Colors.green
                                            //                 : const Color
                                            //                     .fromRGBO(208,
                                            //                     170, 43, 1),
                                            //           ),
                                            //           minimumSize:
                                            //               MaterialStateProperty
                                            //                   .all<Size>(Size(
                                            //                       10, 30))),
                                            //       onPressed: () {
                                            //         if (!orgPost.isConnected) {
                                            //           artistConnect(orgPost.id);
                                            //           // fetchList();
                                            //         }
                                            //       },
                                            //       child: Text(
                                            //         orgPost.isConnected
                                            //             ? 'Connected'
                                            //             : 'Connect',
                                            //         style:
                                            //             TextStyle(fontSize: 11),
                                            //       ),
                                            //     ),
                                            //   ),
                                            // ),
                                          ],
                                        ),

                                        // child: Stack(
                                        //   children: [
                                        //     Center(
                                        //       child: Container(
                                        //         width: MediaQuery.of(context)
                                        //                 .size
                                        //                 .width /
                                        //             1.1,
                                        //         height: MediaQuery.of(context)
                                        //                 .size
                                        //                 .height /
                                        //             3.5,
                                        //         decoration: BoxDecoration(
                                        //           borderRadius:
                                        //               BorderRadius.circular(15),
                                        //         ),
                                        //         child: SvgPicture.asset(
                                        //           'assets/images/bg_post.svg',
                                        //           fit: BoxFit.cover,
                                        //         ),
                                        //       ),
                                        //     ),
                                        //     Positioned(
                                        //       top: 40,
                                        //       right: 28,
                                        //       child: SizedBox(
                                        //         width: 200,
                                        //         child: Row(
                                        //           crossAxisAlignment:
                                        //               CrossAxisAlignment.end,
                                        //           children: [
                                        //             // Use CachedNetworkImage for better performance
                                        //             CachedNetworkImage(
                                        //               imageUrl:
                                        //                   orgProfilePic, // URL of the profile picture
                                        //               imageBuilder: (context,
                                        //                       imageProvider) =>
                                        //                   CircleAvatar(
                                        //                 radius: 14,
                                        //                 backgroundImage:
                                        //                     imageProvider,
                                        //               ),
                                        //               placeholder: (context, url) =>
                                        //                   const CircleAvatar(
                                        //                 radius: 14,
                                        //                 backgroundColor: Colors
                                        //                     .grey, // Default placeholder color
                                        //                 child: Icon(Icons.person,
                                        //                     color: Colors
                                        //                         .white), // Default icon
                                        //               ),
                                        //               errorWidget:
                                        //                   (context, url, error) =>
                                        //                       const CircleAvatar(
                                        //                 radius: 14,
                                        //                 backgroundColor: Colors
                                        //                     .grey, // Default error color
                                        //                 child: Icon(Icons.error,
                                        //                     color: Colors
                                        //                         .red), // Error icon
                                        //               ),
                                        //             ),
                                        //             const SizedBox(width: 7),
                                        //             Flexible(
                                        //               child: Text(
                                        //                 organizationName,
                                        //                 style: const TextStyle(
                                        //                   fontSize: 14,
                                        //                   fontWeight:
                                        //                       FontWeight.bold,
                                        //                   color: Colors.black,
                                        //                 ),
                                        //                 overflow:
                                        //                     TextOverflow.ellipsis,
                                        //                 maxLines: 2,
                                        //               ),
                                        //             ),
                                        //           ],
                                        //         ),
                                        //       ),
                                        //     ),
                                        //     Positioned(
                                        //       top: 90,
                                        //       left: 160,
                                        //       child: Column(
                                        //         crossAxisAlignment:
                                        //             CrossAxisAlignment.start,
                                        //         children: [
                                        //           Row(
                                        //             crossAxisAlignment:
                                        //                 CrossAxisAlignment.center,
                                        //             children: [
                                        //               const Icon(Icons.message),
                                        //               const SizedBox(width: 10),
                                        //               Text(
                                        //                 characterTitle,
                                        //                 style: const TextStyle(
                                        //                   fontSize: 14,
                                        //                   fontWeight:
                                        //                       FontWeight.normal,
                                        //                   color: Colors.black,
                                        //                 ),
                                        //               ),
                                        //             ],
                                        //           ),
                                        //           Row(
                                        //             crossAxisAlignment:
                                        //                 CrossAxisAlignment.center,
                                        //             children: [
                                        //               const Icon(Icons
                                        //                   .date_range_outlined),
                                        //               const SizedBox(width: 10),
                                        //               Text(
                                        //                 lastDate,
                                        //                 style: const TextStyle(
                                        //                   fontSize: 14,
                                        //                   fontWeight:
                                        //                       FontWeight.normal,
                                        //                   color: Colors.black,
                                        //                 ),
                                        //               ),
                                        //             ],
                                        //           ),
                                        //           Row(
                                        //             crossAxisAlignment:
                                        //                 CrossAxisAlignment.center,
                                        //             children: [
                                        //               const Icon(Icons.person),
                                        //               const SizedBox(width: 10),
                                        //               Text(
                                        //                 age,
                                        //                 style: const TextStyle(
                                        //                   fontSize: 14,
                                        //                   fontWeight:
                                        //                       FontWeight.normal,
                                        //                   color: Colors.black,
                                        //                 ),
                                        //               ),
                                        //             ],
                                        //           ),
                                        //         ],
                                        //       ),
                                        //     ),
                                        //     Positioned(
                                        //       top: 100,
                                        //       right: 40,
                                        //       child: Column(
                                        //         children: [
                                        //           Row(
                                        //             children: [
                                        //               if (orgPost.gender
                                        //                   .contains('Male'))
                                        //                 Padding(
                                        //                   padding: const EdgeInsets
                                        //                       .symmetric(
                                        //                       horizontal: 4.0),
                                        //                   child: CircleAvatar(
                                        //                     radius: 14,
                                        //                     backgroundColor:
                                        //                         Colors.transparent,
                                        //                     child: SvgPicture.asset(
                                        //                         'assets/icons/male.svg'),
                                        //                   ),
                                        //                 ),
                                        //               // Check if 'female' is present in genderResponse and display the corresponding icon
                                        //               if (orgPost.gender
                                        //                   .contains('Female'))
                                        //                 Padding(
                                        //                   padding: const EdgeInsets
                                        //                       .symmetric(
                                        //                       horizontal: 4.0),
                                        //                   child: CircleAvatar(
                                        //                     radius: 14,
                                        //                     backgroundColor:
                                        //                         Colors.transparent,
                                        //                     child: SvgPicture.asset(
                                        //                         'assets/icons/female.svg'),
                                        //                   ),
                                        //                 ),
                                        //               if (orgPost.gender
                                        //                   .contains('Other'))
                                        //                 Padding(
                                        //                   padding: const EdgeInsets
                                        //                       .symmetric(
                                        //                       horizontal: 4.0),
                                        //                   child: CircleAvatar(
                                        //                     radius: 14,
                                        //                     backgroundColor:
                                        //                         Colors.transparent,
                                        //                     child: SvgPicture.asset(
                                        //                         'assets/icons/other.svg'),
                                        //                   ),
                                        //                 ),
                                        //             ],
                                        //           ),
                                        //         ],
                                        //       ),
                                        //     ),
                                        //     Positioned(
                                        //       bottom: 40,
                                        //       right: 50,
                                        //       child: Container(
                                        //         child: ElevatedButton(
                                        //           style: ButtonStyle(
                                        //             foregroundColor:
                                        //                 WidgetStateProperty.all<
                                        //                     Color>(Colors.white),
                                        //             backgroundColor:
                                        //                 WidgetStateProperty.all<
                                        //                     Color>(
                                        //               orgPost.isConnected
                                        //                   ? Colors
                                        //                       .green // Connected color
                                        //                   : const Color.fromRGBO(
                                        //                       208,
                                        //                       170,
                                        //                       43,
                                        //                       1), // Default connect color
                                        //             ),
                                        //           ),
                                        //           onPressed: () {
                                        //             if (!orgPost.isConnected) {
                                        //               artistConnect(orgPost.id);
                                        //               fetchList();
                                        //             }
                                        //           },
                                        //           child: Text(orgPost.isConnected
                                        //               ? 'Connected'
                                        //               : 'Connect'),
                                        //         ),
                                        //       ),
                                        //     ),
                                        //   ],
                                        // ),
                                      ),
                                    );
                                  },
                                ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

                  // Expanded(
                  //   child: RefreshIndicator(
                  //     onRefresh: _onRefresh, // Call refresh function
                  //     child: ListView.builder(
                  //       itemCount: filteredList
                  //           .length, // Show filtered list or original list
                  //       itemBuilder: (context, index) {
                  //         final orgPost = filteredList[index];

                  //         final orgProfilePic = orgPost.organization.profilePic;
                  //         final organizationName =
                  //             orgPost.organization.fullname ?? 'Unknown';
                  //         final characterTitle =
                  //             orgPost.characterTitle ?? 'No Title';
                  //         final lastDate = orgPost.lastDate ?? 'No Date';
                  //         final age = orgPost.age ?? 'No Age';

                  //         return Padding(
                  //           padding: const EdgeInsets.symmetric(vertical: 12),
                  //           child: GestureDetector(
                  //             onTap: () {
                  //               // Close the keyboard
                  //               FocusScope.of(context).unfocus();

                  //               // Clear search input and reset filtered list
                  //               setState(() {
                  //                 searchController.clear();
                  //                 filteredList = originalList;
                  //                 isSearching = false; // Hide the search bar
                  //               });

                  //               // Navigate to OrgPostDetails
                  //               Navigator.push(
                  //                 context,
                  //                 MaterialPageRoute(
                  //                   builder: (context) =>
                  //                       OrgPostDetails(artistId: orgPost.id),
                  //                 ),
                  //               );
                  //             },
                  //             child: Stack(
                  //               children: [
                  //                 Center(
                  //                   child: Container(
                  //                     width: MediaQuery.of(context).size.width /
                  //                         1.1,
                  //                     height:
                  //                         MediaQuery.of(context).size.height /
                  //                             3.5,
                  //                     decoration: BoxDecoration(
                  //                       borderRadius: BorderRadius.circular(15),
                  //                     ),
                  //                     child: SvgPicture.asset(
                  //                       'assets/images/bg_post.svg',
                  //                       fit: BoxFit.cover,
                  //                     ),
                  //                   ),
                  //                 ),
                  //                 Positioned(
                  //                   top: 38,
                  //                   right: 0.1,
                  //                   child: SizedBox(
                  //                     width: 200,
                  //                     child: Row(
                  //                       crossAxisAlignment:
                  //                           CrossAxisAlignment.end,
                  //                       children: [
                  //                         // Use CachedNetworkImage for better performance
                  //                         CachedNetworkImage(
                  //                           imageUrl:
                  //                               orgProfilePic, // URL of the profile picture
                  //                           imageBuilder:
                  //                               (context, imageProvider) =>
                  //                                   CircleAvatar(
                  //                             radius: 14,
                  //                             backgroundImage: imageProvider,
                  //                           ),
                  //                           placeholder: (context, url) =>
                  //                               const CircleAvatar(
                  //                             radius: 14,
                  //                             backgroundColor: Colors
                  //                                 .grey, // Default placeholder color
                  //                             child: Icon(Icons.person,
                  //                                 color: Colors
                  //                                     .white), // Default icon
                  //                           ),
                  //                           errorWidget:
                  //                               (context, url, error) =>
                  //                                   const CircleAvatar(
                  //                             radius: 14,
                  //                             backgroundColor: Colors
                  //                                 .grey, // Default error color
                  //                             child: Icon(Icons.error,
                  //                                 color:
                  //                                     Colors.red), // Error icon
                  //                           ),
                  //                         ),
                  //                         const SizedBox(width: 8),
                  //                         Flexible(
                  //                           child: Text(
                  //                             organizationName,
                  //                             style: const TextStyle(
                  //                               fontSize: 14,
                  //                               fontWeight: FontWeight.bold,
                  //                               color: Colors.black,
                  //                             ),
                  //                             overflow: TextOverflow.ellipsis,
                  //                             maxLines: 2,
                  //                           ),
                  //                         ),
                  //                       ],
                  //                     ),
                  //                   ),
                  //                 ),
                  //                 Positioned(
                  //                   top: 90,
                  //                   left: 160,
                  //                   child: Column(
                  //                     crossAxisAlignment:
                  //                         CrossAxisAlignment.start,
                  //                     children: [
                  //                       Row(
                  //                         crossAxisAlignment:
                  //                             CrossAxisAlignment.center,
                  //                         children: [
                  //                           const Icon(Icons.message),
                  //                           const SizedBox(width: 10),
                  //                           Text(
                  //                             characterTitle,
                  //                             style: const TextStyle(
                  //                               fontSize: 14,
                  //                               fontWeight: FontWeight.normal,
                  //                               color: Colors.black,
                  //                             ),
                  //                           ),
                  //                         ],
                  //                       ),
                  //                       Row(
                  //                         crossAxisAlignment:
                  //                             CrossAxisAlignment.center,
                  //                         children: [
                  //                           const Icon(
                  //                               Icons.date_range_outlined),
                  //                           const SizedBox(width: 10),
                  //                           Text(
                  //                             lastDate,
                  //                             style: const TextStyle(
                  //                               fontSize: 14,
                  //                               fontWeight: FontWeight.normal,
                  //                               color: Colors.black,
                  //                             ),
                  //                           ),
                  //                         ],
                  //                       ),
                  //                       Row(
                  //                         crossAxisAlignment:
                  //                             CrossAxisAlignment.center,
                  //                         children: [
                  //                           const Icon(Icons.person),
                  //                           const SizedBox(width: 10),
                  //                           Text(
                  //                             age,
                  //                             style: const TextStyle(
                  //                               fontSize: 14,
                  //                               fontWeight: FontWeight.normal,
                  //                               color: Colors.black,
                  //                             ),
                  //                           ),
                  //                         ],
                  //                       ),
                  //                     ],
                  //                   ),
                  //                 ),
                  //                 Positioned(
                  //                   top: 100,
                  //                   right: 40,
                  //                   child: Column(
                  //                     children: [
                  //                       Row(
                  //                         children: [
                  //                           if (orgPost.gender.contains('Male'))
                  //                             Padding(
                  //                               padding:
                  //                                   const EdgeInsets.symmetric(
                  //                                       horizontal: 4.0),
                  //                               child: CircleAvatar(
                  //                                 radius: 14,
                  //                                 backgroundColor:
                  //                                     Colors.transparent,
                  //                                 child: SvgPicture.asset(
                  //                                     'assets/icons/male.svg'),
                  //                               ),
                  //                             ),
                  //                           // Check if 'female' is present in genderResponse and display the corresponding icon
                  //                           if (orgPost.gender
                  //                               .contains('Female'))
                  //                             Padding(
                  //                               padding:
                  //                                   const EdgeInsets.symmetric(
                  //                                       horizontal: 4.0),
                  //                               child: CircleAvatar(
                  //                                 radius: 14,
                  //                                 backgroundColor:
                  //                                     Colors.transparent,
                  //                                 child: SvgPicture.asset(
                  //                                     'assets/icons/female.svg'),
                  //                               ),
                  //                             ),
                  //                           if (orgPost.gender
                  //                               .contains('Other'))
                  //                             Padding(
                  //                               padding:
                  //                                   const EdgeInsets.symmetric(
                  //                                       horizontal: 4.0),
                  //                               child: CircleAvatar(
                  //                                 radius: 14,
                  //                                 backgroundColor:
                  //                                     Colors.transparent,
                  //                                 child: SvgPicture.asset(
                  //                                     'assets/icons/other.svg'),
                  //                               ),
                  //                             ),
                  //                         ],
                  //                       ),
                  //                     ],
                  //                   ),
                  //                 ),

                  //                 Positioned(
                  //                   bottom: 40,
                  //                   right: 50,
                  //                   child: Container(
                  //                     child: ElevatedButton(
                  //                       style: ButtonStyle(
                  //                         foregroundColor:
                  //                             WidgetStateProperty.all<Color>(
                  //                                 Colors.white),
                  //                         backgroundColor:
                  //                             WidgetStateProperty.all<Color>(
                  //                           orgPost.isConnected
                  //                               ? Colors
                  //                                   .green // Connected color
                  //                               : const Color.fromRGBO(
                  //                                   208,
                  //                                   170,
                  //                                   43,
                  //                                   1), // Default connect color
                  //                         ),
                  //                       ),
                  //                       onPressed: () {
                  //                         if (!orgPost.isConnected) {
                  //                           artistConnect(orgPost.id);
                  //                           fetchList();
                  //                         }
                  //                       },
                  //                       child: Text(orgPost.isConnected
                  //                           ? 'Connected'
                  //                           : 'Connect'),
                  //                     ),
                  //                   ),
                  //                 ),
                  //                 // Positioned(
                  //                 //   bottom: 40,
                  //                 //   right: 50,
                  //                 //   child: Container(
                  //                 //     child: ElevatedButton(
                  //                 //       style: ButtonStyle(
                  //                 //         foregroundColor:
                  //                 //             WidgetStateProperty.all<Color>(
                  //                 //                 Colors.white),
                  //                 //         backgroundColor:
                  //                 //             WidgetStateProperty.all<Color>(
                  //                 //                 const Color.fromRGBO(
                  //                 //                     208, 170, 43, 1)),
                  //                 //       ),
                  //                 //       onPressed: () {
                  //                 //         artistConnect(orgPost.id);
                  //                 //       },
                  //                 //       child: const Text('Connect'),
                  //                 //     ),
                  //                 //   ),
                  //                 // ),
                  //               ],
                  //             ),
                  //           ),
                  //         );
                  //       },
                  //     ),
                  //   ),
                  // ),
//                 ],
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
