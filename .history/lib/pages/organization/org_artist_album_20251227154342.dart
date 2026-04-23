import 'package:cached_network_image/cached_network_image.dart';
import 'package:casting/pages/apiservice/apiservices_org.dart';
import 'package:casting/pages/model/orgmodel/org_get_artist_album_data.dart';
import 'package:casting/utils/app_loadbar.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:photo_view/photo_view.dart';
import 'package:shimmer/shimmer.dart';


class OrgArtistAlbum extends StatefulWidget {
  final int artistId;

  const OrgArtistAlbum({Key? key, required this.artistId}) : super(key: key);

  @override
  State<OrgArtistAlbum> createState() => _OrgArtistAlbumState();
}

class _OrgArtistAlbumState extends State<OrgArtistAlbum> {
  late Future<OrgGetArtistAlbum> futureData;

  @override
  void initState() {
    super.initState();
    futureData = _fetchAlbumData();
  }

  Future<OrgGetArtistAlbum> _fetchAlbumData() async {
    final token = await StorageUtil.getToken('organization');
    return ApiServiceOrg()
        .orgArtistGetalbum(context, 'Token $token', widget.artistId);
  }

  void _showFullPhoto(BuildContext context, String imageUrl) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(
            backgroundColor: const Color.fromRGBO(208, 170, 43, 1),
          ),
          body: Center(
            child: PhotoView(
              imageProvider: CachedNetworkImageProvider(imageUrl),
              loadingBuilder: (context, event) => const Center(child: AppLoadbar()),
              backgroundDecoration: const BoxDecoration(color: Colors.black),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGridItem(String imageUrl) {
    return GestureDetector(
      onTap: () => _showFullPhoto(context, imageUrl),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Stack(
          fit: StackFit.expand,
          children: [
            SvgPicture.asset(
              'images/home_bg_org.svg',
              fit: BoxFit.cover,
            ),
            CachedNetworkImage(
              imageUrl: imageUrl,
              fit: BoxFit.cover,
              placeholder: (context, url) => Shimmer.fromColors(
                baseColor: Colors.grey[300]!,
                highlightColor: Colors.grey[100]!,
                child: Container(color: Colors.white),
              ),
              errorWidget: (context, url, error) => const Center(
                child: Icon(Icons.error, color: Colors.red),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromRGBO(208, 170, 43, 1),
        title: const Text(
          'My Album',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
      body: FutureBuilder<OrgGetArtistAlbum>(
        future: futureData,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: AppLoadbar());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.data.isEmpty) {
            return const Center(child: Text('No images available'));
          } else {
            final albumData = snapshot.data!;
            return Padding(
              padding: const EdgeInsets.all(10.0),
              child: GridView.builder(
                itemCount: albumData.data.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 5,
                  crossAxisSpacing: 5,
                ),
                itemBuilder: (context, index) =>
                    _buildGridItem(albumData.data[index].image),
              ),
            );
          }
        },
      ),
    );
  }
}

// class OrgArtistAlbum extends StatefulWidget {
//   final int artistId;

//   const OrgArtistAlbum({Key? key, required this.artistId}) : super(key: key);

//   @override
//   State<OrgArtistAlbum> createState() => _OrgArtistAlbumState();
// }

// class _OrgArtistAlbumState extends State<OrgArtistAlbum> {
//   late Future<OrgGetArtistAlbum> futureData;

//   @override
//   void initState() {
//     super.initState();
//     futureData = initializeProfileData();
//   }

//   Future<OrgGetArtistAlbum> initializeProfileData() async {
//     final orgToken = await StorageUtil.getToken('organization');
//     return ApiServiceOrg()
//         .orgArtistGetalbum(context, 'Token $orgToken', widget.artistId);
//   }

//   void _showFullPhoto(BuildContext context, String imageUrl) {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (context) => Scaffold(
//           appBar: AppBar(
//             backgroundColor: const Color.fromRGBO(208, 170, 43, 1),
            
//           ),
//           body: Center(
//             child: PhotoView(
//               imageProvider: CachedNetworkImageProvider(imageUrl),
//               loadingBuilder: (context, event) => const Center(
//                 child: const AppLoadbar(),
//               ),
//               backgroundDecoration: const BoxDecoration(color: Colors.black),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: const Color.fromRGBO(208, 170, 43, 1),
//         titleSpacing: 0,
//         title: const Row(
//           mainAxisAlignment: MainAxisAlignment.start,
//           children: [
//             Text(
//               'My Album',
//               style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//             ),
//           ],
//         ),
//       ),
//       body: FutureBuilder<OrgGetArtistAlbum?>(
//         future: futureData,
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: const AppLoadbar());
//           } else if (snapshot.hasError) {
//             return Center(child: Text('Error: ${snapshot.error}'));
//           } else if (snapshot.hasData) {
//             final albumData = snapshot.data;
//             if (albumData != null && albumData.data.isNotEmpty) {
//               return Padding(
//                 padding: const EdgeInsets.all(10.0),
//                 child: GridView.builder(
//                   gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                     crossAxisCount: 3,
//                     crossAxisSpacing: 5.0,
//                     mainAxisSpacing: 5.0,
//                   ),
//                   itemCount: albumData.data.length,
//                   itemBuilder: (context, index) {
//                     final imageUrl = albumData.data[index].image;
//                     return GestureDetector(
//                       onTap: () => _showFullPhoto(context, imageUrl),
//                       child: AspectRatio(
//                         aspectRatio: 1.0,
//                         child: Container(
//                           decoration: BoxDecoration(
//                             borderRadius: BorderRadius.circular(
//                                 10.0), // Circular border radius
//                           ),
//                           child: ClipRRect(
//                             borderRadius: BorderRadius.circular(
//                                 10.0), // ClipRRect to clip the content
//                             child: Stack(
//                               children: [
//                                 const Center(
//                                   child: const AppLoadbar(),
//                                 ),
//                                 Center(
//                                   child: SvgPicture.asset(
//                                       'images/home_bg_org.svg'),
//                                 ),
//                                 Image.network(
//                                   imageUrl,
//                                   fit: BoxFit.cover,
//                                   alignment: Alignment.topCenter,
//                                   width: double.infinity,
//                                   height: double.infinity,
//                                   loadingBuilder: (BuildContext context,
//                                       Widget child,
//                                       ImageChunkEvent? loadingProgress) {
//                                     if (loadingProgress == null) return child;
//                                     return Shimmer.fromColors(
//                                       baseColor: Colors.grey[300]!,
//                                       highlightColor: Colors.grey[100]!,
//                                       child: Container(
//                                         width: double.infinity,
//                                         height: double.infinity,
//                                         color: Colors.white,
//                                       ),
//                                     );
//                                   },
//                                   errorBuilder: (context, error, stackTrace) {
//                                     return const Center(
//                                         child: Icon(Icons.error));
//                                   },
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ),
//                     );
//                   },
//                 ),
//               );
//             } else {
//               return const Center(child: Text('No images available'));
//             }
//           } else {
//             return const Center(child: const AppLoadbar());
//           }
//         },
//       ),
//     );
//   }
// }
