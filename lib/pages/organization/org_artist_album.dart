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
              loadingBuilder: (context, event) =>
                  const Center(child: AppLoadbar()),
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
