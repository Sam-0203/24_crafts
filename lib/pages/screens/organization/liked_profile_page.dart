import 'package:cached_network_image/cached_network_image.dart';
import 'package:casting/service/apiservice/apiservices_org.dart';
import 'package:casting/model/orgmodel/liked_list_data.dart';
import 'package:casting/pages/screens/organization/home_screen_org.dart';
import 'package:casting/pages/screens/organization/my_drawer_org.dart';
import 'package:casting/pages/screens/organization/artist_details_screen.dart';
import 'package:casting/utils/drawerscreenbase.dart';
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

    return DrawerScreenBase(
      home: const HomeScreenOrg(),
      child: Scaffold(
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

  Widget _buildArtistGrid(List<Data> list) {
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 14,
        childAspectRatio: 0.70, // ✅ FIXED
      ),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final artist = list[index];

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProfileScreenArtist(artistId: artist.id),
              ),
            );
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// IMAGE
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AspectRatio(
                  aspectRatio: 1, // ✅ square image
                  child: CachedNetworkImage(
                    imageUrl: artist.profilePic ?? '',
                    fit: BoxFit.cover,
                    placeholder: (_, __) => const ShimmerGridItem(),
                    errorWidget: (_, __, ___) => Container(
                      color: Colors.grey[200],
                      child: const Icon(Icons.person, size: 30),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 6),

              /// NAME
              Text(
                artist.fullname ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),

              /// ROLE
              Text(
                _getInterest(artist.interests),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// ---------------- INTEREST LOGIC ----------------
  String _getInterest(List<String> interests) {
    if (interests == null || interests.isEmpty) {
      return 'Role not mentioned';
    }

    for (final i in interests) {
      if (i.isNotEmpty) return i;
    }

    return 'Role not mentioned';
  }
}
