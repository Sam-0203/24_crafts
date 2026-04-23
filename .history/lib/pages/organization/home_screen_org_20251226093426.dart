import 'package:cached_network_image/cached_network_image.dart';
import 'package:casting/pages/apiservice/apiservices_org.dart';
import 'package:casting/pages/model/orgmodel/artist_list_Data.dart';
import 'package:casting/pages/organization/filter_screen.dart';
import 'package:casting/pages/organization/my_drawer_org.dart';
import 'package:casting/pages/organization/profile_screen_artist.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_svg/svg.dart';
import 'package:shimmer/shimmer.dart';

class HomeScreenOrg extends StatefulWidget {
  const HomeScreenOrg({super.key});

  @override
  _HomeScreenOrgState createState() => _HomeScreenOrgState();
}

class _HomeScreenOrgState extends State<HomeScreenOrg> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late Future<ArtistListData> futureArtistList;
  late Set<int> likedProfiles;
  String? orgName;
  Map<String, List<String>> selectedFilters = {
    'Interest': [],
    'Gender': [],
    'Language': [],
  };

  @override
  void initState() {
    super.initState();
    futureArtistList = fetchArtistList();
    likedProfiles = <int>{};
    fetchOrgName();
  }

  Future<void> fetchOrgName() async {
    String? newOrgName = await StorageUtil.getOrgName();
    if (newOrgName != orgName) {
      setState(() {
        orgName = newOrgName;
      });
    }
  }

  void openFilterScreen() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => FilterScreen(selectedFilters: selectedFilters),
      ),
    );

    if (result != null) {
      setState(() {
        selectedFilters = result;
        futureArtistList = fetchArtistList(filters: selectedFilters);
      });
    }
  }

  Future<ArtistListData> fetchArtistList({Map<String, List<String>>? filters}) async {
    try {
      final orgToken = await StorageUtil.getToken('organization');
      final apiServices = ApiServiceOrg();
      return await apiServices.artistList(context, 'Token $orgToken', filters);
    } catch (e) {
      print("Error fetching artist list: $e");
      throw e;
    }
  }

  Future<void> likeUnlikeAction(int artistId) async {
    try {
      final orgToken = await StorageUtil.getToken('organization');
      final apiServices = ApiServiceOrg();
      await apiServices.like_unlike_action(context, 'Token $orgToken', artistId);
      setState(() {
        likedProfiles.contains(artistId)
            ? likedProfiles.remove(artistId)
            : likedProfiles.add(artistId);
      });
      await fetchOrgName();
    } catch (e) {
      print("Error in like/unlike action: $e");
    }
  }

  Future<void> fetchLikedProfiles() async {
    try {
      final orgToken = await StorageUtil.getToken('organization');
      final apiServices = ApiServiceOrg();
      final likedList = await apiServices.likedList(context, 'Token $orgToken');
      setState(() {
        likedProfiles.clear();
        likedProfiles.addAll(likedList.data.map((item) => item.id));
      });
      await fetchOrgName();
    } catch (e) {
      print("Error fetching liked profiles: $e");
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    fetchLikedProfiles();
  }

  Future<void> _onRefresh() async {
    await fetchOrgName();
    setState(() {
      futureArtistList = fetchArtistList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      drawer: MyDrawerOrg(scaffoldKey: _scaffoldKey),
      body: Stack(
        children: [
          buildBackgroundImage(),
          buildBodyContent(),
        ],
      ),
    );
  }

  Widget buildBackgroundImage() {
    return SvgPicture.asset(
      'assets/images/home_bg.svg',
      fit: BoxFit.cover,
      height: MediaQuery.of(context).size.height / 1.8,
      width: double.infinity,
    );
  }

  Widget buildBodyContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildAppBar(),
        buildWelcomeText(),
        const SizedBox(height: 18),
        buildArtistGrid(),
      ],
    );
  }

  AppBar buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      actions: [
        IconButton(
          onPressed: openFilterScreen,
          icon: const Icon(Icons.filter_list_rounded, color: Colors.white),
          padding: const EdgeInsets.only(right: 25),
        ),
      ],
    );
  }

  Padding buildWelcomeText() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 30.0, vertical: 6.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Welcome',
            style: TextStyle(fontSize: 25, color: Colors.white),
          ),
          Text(
            orgName ?? '',
            style: const TextStyle(fontSize: 18, letterSpacing: 1, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Expanded buildArtistGrid() {
    return Expanded(
      child: RefreshIndicator(
        onRefresh: _onRefresh,
        child: FutureBuilder<ArtistListData>(
          future: futureArtistList,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: buildLoadingIndicator());
            } else if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            } else if (snapshot.hasData) {
              final listResponse = snapshot.data!.data;
              if (listResponse.isEmpty) {
                return const Center(child: Text('No data available'));
              } else {
                return buildArtistGridView(listResponse);
              }
            } else {
              return const Center(child: Text('No data available'));
            }
          },
        ),
      ),
    );
  }

 Widget buildLoadingIndicator() {
  return Stack(
    alignment: Alignment.center,
    children: [
      Container(
        width: 280,
        height: 180,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.95),
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
      ),
      const SizedBox(
        width: 40,
        height: 40,
        child: CircularProgressIndicator(
          strokeWidth: 3,
          valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
        ),
      ),
    ],
  );
}


  GridView buildArtistGridView(List<Data> listResponse) {
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 1,
        childAspectRatio: 0.75,
      ),
      itemCount: listResponse.length,
      itemBuilder: (context, index) {
        final artist = listResponse[index];
        bool isLiked = likedProfiles.contains(artist.id);
        return buildArtistCard(artist, isLiked);
      },
    );
  }

  Column buildArtistCard(Data artist, bool isLiked) {
    final interestsList = artist.intersts;
    String interestToShow = interestsList.isNotEmpty && interestsList[0].name.isNotEmpty
        ? interestsList[0].name
        : interestsList.length > 1 && interestsList[1].name.isNotEmpty
            ? interestsList[1].name
            : 'Role not mentioned';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildArtistImage(artist, isLiked),
        const SizedBox(height: 2),
        Padding(
          padding: const EdgeInsets.fromLTRB(8.0, 0, 0, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(artist.fullname, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(interestToShow, style: const TextStyle(color: Colors.grey)),
            ],
          ),
        ),
      ],
    );
  }

  Stack buildArtistImage(Data artist, bool isLiked) {
    return Stack(
      children: [
        GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ProfileScreenArtist(artistId: artist.id),
            ),
          ),
          child: Card(
            elevation: 5,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: AspectRatio(
                aspectRatio: 1,
                child: CachedNetworkImage(
                  imageUrl: artist.profilePic ?? '',
                  fit: BoxFit.cover,
                  placeholder: (context, url) => buildShimmerGridItem(),
                  errorWidget: (context, url, error) => Container(
                    color: Colors.grey[300],
                    child: const Center(
                      child: Icon(Icons.person, size: 50, color: Colors.grey),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        buildLikeButton(artist, isLiked),
      ],
    );
  }

  Positioned buildLikeButton(Data artist, bool isLiked) {
    return Positioned(
      bottom: 8,
      left: 8,
      child: IconButton(
        onPressed: () => likeUnlikeAction(artist.id),
        icon: Icon(
          isLiked ? Icons.thumb_up : Icons.thumb_up_alt_outlined,
          color: isLiked ? const Color.fromARGB(255, 53, 107, 55) : Colors.white,
        ),
        iconSize: 30,
      ),
    );
  }

  Widget buildShimmerGridItem() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(color: Colors.white),
    );
  }
}

// class HomeScreenOrg extends StatefulWidget {
//   @override
//   _HomeScreenOrgState createState() => _HomeScreenOrgState();
// }

// class _HomeScreenOrgState extends State<HomeScreenOrg> {
//   final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
//   late Future<ArtistListData> futureArtistList;
//   late Set<int> likedProfiles;
//   String? orgName;
//    Map<String, List<String>> selectedFilters = {
//     'Interest': [],
//     'Gender': [],
//     'Language': [],
//   };

//   @override
//   void initState() {
//     super.initState();
//     futureArtistList = fetchArtistList();
//     likedProfiles = Set<int>();
//     fetchOrgName();
//   }

//   Future<void> fetchOrgName() async {
//     String? newOrgName = await StorageUtil.getOrgName();
//     // Check if the orgName has changed
//     if (newOrgName != orgName) {
//       setState(() {
//         orgName = newOrgName;
//         print(orgName);
//       });
//     }
//   }

//    void openFilterScreen() async {
//     final result = await Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => FilterScreen(selectedFilters: selectedFilters),
//       ),
//     );

//     if (result != null) {
//       setState(() {
//         selectedFilters = result;
//         futureArtistList = fetchArtistList(filters: selectedFilters); // Fetch new artist list based on selected filters
//       });
//     }
//   }
//   // Future<void> fetchOrgName() async {
//   //   orgName = await StorageUtil.getOrgName();
//   //   setState(() {});
//   // }

//   Future<ArtistListData> fetchArtistList(
//       {Map<String, List<String>>? filters}) async {
//     try {
//       final orgToken = await StorageUtil.getToken('organization');
//       final apiServices = ApiServiceOrg();
//       return await apiServices.artistList(context, 'Token $orgToken', filters);
//     } catch (e) {
//       print("Error fetching artist list: $e");
//       throw e;
//     }
//   }

//   Future<void> likeUnlikeAction(int artistId) async {
//     try {
//       final orgToken = await StorageUtil.getToken('organization');
//       final apiServices = ApiServiceOrg();
//       await apiServices.like_unlike_action(
//           context, 'Token $orgToken', artistId);
//       setState(() {
//         likedProfiles.contains(artistId)
//             ? likedProfiles.remove(artistId)
//             : likedProfiles.add(artistId);
//       });
//        await fetchOrgName();
//     } catch (e) {
//       print("Error in like/unlike action: $e");
//     }
//   }

//   Future<void> fetchLikedProfiles() async {
//     try {
//       final orgToken = await StorageUtil.getToken('organization');
//       final apiServices = ApiServiceOrg();
//       final likedList = await apiServices.likedList(context, 'Token $orgToken');
//       setState(() {
//         likedProfiles.clear();
//         likedProfiles.addAll(likedList.data.map((item) => item.id));
//       });
//       await fetchOrgName();
//     } catch (e) {
//       print("Error fetching liked profiles: $e");
//     }
//   }

//   // Future<void> onFilterButtonPressed() async {
//   //   final filters = await Navigator.push(
//   //     context,
//   //     MaterialPageRoute(builder: (context) => FilterScreen()),
//   //   );

//   //   if (filters != null) {
//   //     setState(() {
//   //       futureArtistList = fetchArtistList(filters: filters);
//   //     });
//   //   }
//   // }

//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     fetchLikedProfiles();
//   }

//   Future<void> _onRefresh() async {
//     await fetchOrgName();
//     setState(() {
//       futureArtistList = fetchArtistList();
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       key: _scaffoldKey,
//       drawer: MyDrawerOrg(scaffoldKey: _scaffoldKey),
//       body: Stack(
//         children: [
//           buildBackgroundImage(),
//           buildBodyContent(),
//         ],
//       ),
//     );
//   }

//   Widget buildBackgroundImage() {
//     return SvgPicture.asset(
//       'assets/images/home_bg.svg',
//       fit: BoxFit.cover,
//       height: MediaQuery.of(context).size.height / 1.8,
//     );
//   }

//   Widget buildBodyContent() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         buildAppBar(),
//         buildWelcomeText(),
//         const SizedBox(height: 18),
//         buildArtistGrid(),
//       ],
//     );
//   }

//   AppBar buildAppBar() {
//     return AppBar(
//       backgroundColor: Colors.transparent,
//       elevation: 0,
//       actions: [
//         IconButton(
//           onPressed: openFilterScreen,
//           icon: const Icon(Icons.filter_list_rounded, color: Colors.white),
//           padding: const EdgeInsets.only(right: 25),
//         ),
//       ],
//     );
//   }

//   Padding buildWelcomeText() {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 30.0, vertical: 6.0),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Text(
//             'Welcome',
//             style: TextStyle(fontSize: 25, color: Colors.white),
//           ),
//           Text(
//             '$orgName',
//             style: const TextStyle(
//                 fontSize: 18, letterSpacing: 1, color: Colors.white),
//           ),
//         ],
//       ),
//     );
//   }

//   Expanded buildArtistGrid() {
//     return Expanded(
//       child: RefreshIndicator(
//         onRefresh: _onRefresh,
//         child: FutureBuilder<ArtistListData>(
//           future: futureArtistList,
//           builder: (context, snapshot) {
//             if (snapshot.connectionState == ConnectionState.waiting) {
//               return Center(
//                   child: Stack(alignment: Alignment.center, children: [
//                 // Transparent background with specific size
//                 Container(
//                   width: 300, // Set a specific width
//                   height: 200, // Set a specific height
//                   color:
//                       Colors.white.withOpacity(0.9), // Semi-transparent color
//                 ),
//                 // Centered content
//                 Center(
//                   child: Padding(
//                     padding: EdgeInsets.only(
//                       bottom: MediaQuery.of(context).size.height * 0,
//                     ),
//                     child: Image.asset('assets/images/progrssbar6.gif'),
//                   ),
//                 )
//               ]));
//             } else if (snapshot.hasError) {
//               return Center(child: Text('Error: ${snapshot.error}'));
//             } else if (snapshot.hasData) {
//               final listResponse = snapshot.data!.data;
//               if (listResponse.isEmpty) {
//                 return const Center(child: Text('No data available'));
//               } else {
//                 return buildArtistGridView(listResponse);
//               }
//             } else {
//               return const Center(child: Text('No data available'));
//             }
//           },
//         ),
//       ),
//     );
//   }

//   GridView buildArtistGridView(List<Data> listResponse) {
//     return GridView.builder(
//       padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
//       gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//         crossAxisCount: 2,
//         crossAxisSpacing: 8,
//         mainAxisSpacing: 1,
//         childAspectRatio: 0.75,
//       ),
//       itemCount: listResponse.length,
//       itemBuilder: (context, index) {
//         final artist = listResponse[index];
//         bool isLiked = likedProfiles.contains(artist.id);
//         return buildArtistCard(artist, isLiked);
//       },
//     );
//   }

//   Column buildArtistCard(Data artist, bool isLiked) {
//     // Assuming artist.intersts is a List<Intersts>
//     List<Intersts> interestsList = artist.intersts; // List of Intersts

//     // Determine which interest to display
//     String interestToShow;

//     // Check available indices for interests
//     if (interestsList.isNotEmpty) {
//       // Check the first interest
//       if (interestsList[0].name.isNotEmpty) {
//         interestToShow = interestsList[0].name; // First interest is not empty
//       } else if (interestsList.length > 1 && interestsList[1].name.isNotEmpty) {
//         interestToShow = interestsList[1].name; // Second interest is not empty
//       } else {
//         interestToShow = 'No valid interests available'; // Fallback message
//       }
//     } else {
//       interestToShow = 'Role not mentioned'; // Fallback message if no interests
//     }

//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         buildArtistImage(artist, isLiked),
//         const SizedBox(height: 2),
//         Padding(
//           padding: const EdgeInsets.fromLTRB(8.0, 0, 0, 0),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(artist.fullname,
//                   style: const TextStyle(fontWeight: FontWeight.bold)),
//               Text(interestToShow,
//                   style: const TextStyle(
//                       color: Colors.grey)), // Show the selected interest
//             ],
//           ),
//         ),
//       ],
//     );
//   }

//   // Column buildArtistCard(Data artist, bool isLiked) {
//   //   return Column(
//   //     crossAxisAlignment: CrossAxisAlignment.start,
//   //     children: [
//   //       buildArtistImage(artist, isLiked),
//   //       const SizedBox(height: 2),
//   //       Padding(
//   //         padding: const EdgeInsets.fromLTRB(8.0, 0, 0, 0),
//   //         child: Column(
//   //           crossAxisAlignment: CrossAxisAlignment.start,
//   //           children: [
//   //             Text(artist.fullname, style: const TextStyle(fontWeight: FontWeight.bold)),
//   //             Text(artist.fullname, style: const TextStyle(color: Colors.grey)),
//   //           ],
//   //         ),
//   //       ),
//   //     ],
//   //   );
//   // }

//   Stack buildArtistImage(Data artist, bool isLiked) {
//     return Stack(
//       children: [
//         GestureDetector(
//           onTap: () {
//             Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (context) => ProfileScreenArtist(artistId: artist.id),
//               ),
//             );
//           },
//           child: Card(
//             elevation: 5,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(10),
//             ),
//             child: ClipRRect(
//               borderRadius: BorderRadius.circular(10),
//               child: AspectRatio(
//                 aspectRatio: 1,
//                 child: CachedNetworkImage(
//                   imageUrl: artist.profilePic ?? '',
//                   fit: BoxFit.cover,
//                   placeholder: (context, url) => buildShimmerGridItem(),
//                   errorWidget: (context, url, error) => const Icon(Icons.error),
//                 ),
//               ),
//             ),
//           ),
//         ),
//         buildLikeButton(artist, isLiked),
//       ],
//     );
//   }

//   Positioned buildLikeButton(Data artist, bool isLiked) {
//     return Positioned(
//       bottom: 8,
//       left: 8,
//       child: IconButton(
//         onPressed: () => likeUnlikeAction(artist.id),
//         icon: Icon(
//           isLiked ? Icons.thumb_up : Icons.thumb_up_alt_outlined,
//           color:
//               isLiked ? const Color.fromARGB(255, 53, 107, 55) : Colors.white,
//         ),
//         iconSize: 30,
//       ),
//     );
//   }

//   Widget buildShimmerGridItem() {
//     return Shimmer.fromColors(
//       baseColor: Colors.grey[300]!,
//       highlightColor: Colors.grey[100]!,
//       child: Container(color: Colors.white),
//     );
//   }
// }
