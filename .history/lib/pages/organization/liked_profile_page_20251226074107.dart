import 'package:cached_network_image/cached_network_image.dart';
import 'package:casting/pages/apiservice/apiservices_org.dart';
import 'package:casting/pages/model/orgmodel/liked_list_data.dart';
import 'package:casting/pages/organization/my_drawer_org.dart';
import 'package:casting/pages/organization/profile_screen_artist.dart';
import 'package:casting/utils/shimmer.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';


class LikedProfilePage extends StatefulWidget {
  const LikedProfilePage({super.key});

  @override
  State<LikedProfilePage> createState() => _LikedProfilePageState();
}

class _LikedProfilePageState extends State<LikedProfilePage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late final Future<LikedListData> futureArtistList;

  @override
  void initState() {
    super.initState();
    futureArtistList = _fetchLikedProfiles();
  }

  Future<LikedListData> _fetchLikedProfiles() async {
    final orgToken = await StorageUtil.getToken('organization');
    final apiServices = ApiServiceOrg();
    return apiServices.likedList(context, 'Token $orgToken');
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      key: _scaffoldKey,
      drawer: MyDrawerOrg(scaffoldKey: _scaffoldKey),
      body: Stack(
        children: [
          /// Background SVG (unchanged)
          SvgPicture.asset(
            'assets/images/home_bg_org.svg',
            fit: BoxFit.cover,
            height: size.height / 1.9,
            width: double.infinity,
          ),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppBar(
                backgroundColor: Colors.transparent,
                elevation: 0,
                title: const Text(
                  'Liked Profiles',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),

              /// Content
              Expanded(
                child: FutureBuilder<LikedListData>(
                  future: futureArtistList,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return _buildShimmerGrid();
                    }

                    if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          'Error: ${snapshot.error}',
                          style: const TextStyle(fontSize: 14),
                        ),
                      );
                    }

                    final data = snapshot.data?.data ?? [];

                    if (data.isEmpty) {
                      return const Center(
                        child: Text(
                          'No liked artists available.',
                          style: TextStyle(fontSize: 18),
                        ),
                      );
                    }

                    return _buildArtistGrid(data);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// ---------------- SHIMMER GRID ----------------
  Widget _buildShimmerGrid() {
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 8,
        mainAxisSpacing: 1,
        childAspectRatio: 0.75,
      ),
      itemCount: 10,
      itemBuilder: (_, __) => const ShimmerGridItem(),
    );
  }

  /// ---------------- MAIN GRID ----------------
  Widget _buildArtistGrid(List<LikedListData> list) {
    return GridView.builder(
      padding: const EdgeInsets.all(10),
      cacheExtent: 500, // improves scroll performance & battery
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 8,
        mainAxisSpacing: 7,
        childAspectRatio: 0.5,
      ),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final artist = list[index];
        final interest = _getInterest(artist.interests);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildArtistCard(artist),
            const SizedBox(height: 2),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                artist.fullname,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                interest,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.grey),
              ),
            ),
          ],
        );
      },
    );
  }

  /// ---------------- ARTIST CARD ----------------
  Widget _buildArtistCard(LikedListData artist) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProfileScreenArtist(artistId: artist.data[indde]),
          ),
        );
      },
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: AspectRatio(
            aspectRatio: 0.8,
            child: CachedNetworkImage(
              imageUrl: artist.profilePic,
              fit: BoxFit.cover,
              fadeInDuration: const Duration(milliseconds: 150),
              fadeOutDuration: const Duration(milliseconds: 100),
              memCacheHeight: 400, // 🔋 battery friendly
              memCacheWidth: 400,
              placeholder: (_, __) => const ShimmerGridItem(),
              errorWidget: (_, __, ___) => const Center(
                child: Icon(Icons.person, size: 40, color: Colors.grey),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// ---------------- INTEREST LOGIC ----------------
  String _getInterest(List<Interests>? interests) {
    if (interests == null || interests.isEmpty) {
      return 'Role not mentioned';
    }

    for (final i in interests) {
      if (i.name.isNotEmpty) return i.name;
    }

    return 'Role not mentioned';
  }
}


// class LikedProfilePage extends StatefulWidget {
//   const LikedProfilePage({super.key});

//   @override
//   State<LikedProfilePage> createState() => _LikedProfilePageState();
// }

// class _LikedProfilePageState extends State<LikedProfilePage> {
//   final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
//   late Future<LikedListData> futureArtistList;

//   @override
//   void initState() {
//     super.initState();
//     futureArtistList = fetechLikedProfiles();
//   }

//   Future<LikedListData> fetechLikedProfiles() async {
//     final orgToken = await StorageUtil.getToken('organization');
//     final apiServices = ApiServiceOrg();
//     return await apiServices.likedList(context, 'Token $orgToken');
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       key: _scaffoldKey,
//       drawer: MyDrawerOrg(
//         scaffoldKey: _scaffoldKey,
//       ),
//       body: Stack(children: [
//         // Background SVG Image covering the whole screen
//         SvgPicture.asset(
//           'assets/images/home_bg_org.svg', // Replace with your SVG file path
//           fit: BoxFit.cover,
//           height: MediaQuery.of(context).size.height / 1.9,
//         ),
//         Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             AppBar(
//               backgroundColor:
//                   Colors.transparent, // Transparent background for AppBar
//               elevation: 0, // No shadow
//               title: const Text('Liked Profiles', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),),
//               centerTitle: false,
//               actions: [
//                 // IconButton(
//                 //   onPressed: () {},
//                 //   icon: Icon(Icons.search, color: Colors.white),
//                 //   padding: EdgeInsets.only(right: 20),
//                 // ),
//               ],
//             ),
//             Expanded(
//               child: FutureBuilder<LikedListData>(
//                 future: futureArtistList,
//                 builder: (context, snapshot) {
//                   if (snapshot.connectionState == ConnectionState.waiting) {
//                     return GridView.builder(
//                       padding: const EdgeInsets.symmetric(
//                           horizontal: 30, vertical: 10),
//                       gridDelegate:
//                           const SliverGridDelegateWithFixedCrossAxisCount(
//                         crossAxisCount: 2,
//                         crossAxisSpacing: 8,
//                         mainAxisSpacing: 1,
//                         childAspectRatio: 0.75,
//                       ),
//                       itemCount: 10,
//                       itemBuilder: (context, index) {
//                         return const ShimmerGridItem(); // Replace with your shimmer loading widget
//                       },
//                     );
//                   } else if (snapshot.hasError) {
//                     return Center(
//                       child: Text('Error: ${snapshot.error}'),
//                     );
//                   } else if (snapshot.hasData && snapshot.data != null) {
//                     final listResponse = snapshot.data;
//                     if (listResponse!.data.isEmpty) {
//                       return const Center(
//                           child: Text(
//                         'No liked artists available.',
//                         style: TextStyle(fontSize: 18),
//                       ));
//                     } else {
//                       return GridView.builder(
//                         padding: const EdgeInsets.all(10),
//                         gridDelegate:
//                             const SliverGridDelegateWithFixedCrossAxisCount(
//                           crossAxisCount: 3,
//                           crossAxisSpacing: 8,
//                           mainAxisSpacing: 7,
//                           childAspectRatio: 0.5,
//                         ),
//                         itemCount: listResponse.data.length,
//                         itemBuilder: (context, index) {
//                           final artist = listResponse.data[index];

//                           List<Interests> interestsList = artist.interests;

//                           // Debugging: Print out the interests for the current artist
//                           print(
//                               'Artist ID: ${artist.id}, Interests: ${interestsList.map((interest) => interest.name).toList()}');

//                           String interestToShow;

//                           // Check if the interestsList is not null and has at least one interest
//                           if (interestsList != null &&
//                               interestsList.isNotEmpty) {
//                             // Find the first valid interest name
//                             interestToShow = interestsList
//                                 .map((interest) => interest.name)
//                                 .firstWhere((name) => name.isNotEmpty,
//                                     orElse: () =>
//                                         'No valid interests available');
//                           } else {
//                             interestToShow =
//                                 'Role not mentioned'; // Fallback message if no interests
//                           }

//                           return Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Stack(
//                                 children: [
//                                   GestureDetector(
//                                     onTap: () {
//                                       Navigator.push(
//                                         context,
//                                         MaterialPageRoute(
//                                           builder: (context) =>
//                                               ProfileScreenArtist(
//                                                   artistId: artist.id),
//                                         ),
//                                       );
//                                     },
//                                     child: Card(
//                                       elevation: 2,
//                                       shape: RoundedRectangleBorder(
//                                         borderRadius: BorderRadius.circular(10),
//                                       ),
//                                       child: ClipRRect(
//                                         borderRadius: BorderRadius.circular(
//                                             10), // Apply the same radius here
//                                         child: AspectRatio(
//                                           aspectRatio:
//                                               0.8, // Adjust this value to change the aspect ratio if needed
//                                           child: CachedNetworkImage(
//                                             imageUrl: artist.profilePic,
//                                             fit: BoxFit.cover,
//                                             placeholder: (context, url) =>
//                                                 const ShimmerGridItem(),
//                                             errorWidget:
//                                                 (context, url, error) =>
//                                                     const Icon(Icons.error),
//                                           ),
//                                         ),
//                                       ),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                               const SizedBox(height: 2),
//                               Padding(
//                                 padding:
//                                     const EdgeInsets.symmetric(horizontal: 8),
//                                 child: Text(
//                                   '${listResponse.data[index].fullname}',
//                                   style: const TextStyle(
//                                       fontWeight: FontWeight.bold),
//                                 ),
//                               ),
//                               Padding(
//                                 padding:
//                                     const EdgeInsets.symmetric(horizontal: 8),
//                                 child: Text(
//                                   '${interestToShow}',
//                                   style: const TextStyle(color: Colors.grey),
//                                 ),
//                               ),
//                             ],
//                           );
//                         },
//                       );
//                     }
//                   } else {
//                     return const Center(child: Text('No data available'));
//                   }
//                 },
//               ),
//             ),
//           ],
//         ),
//       ]),
//     );
//   }
// }
