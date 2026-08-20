import 'package:cached_network_image/cached_network_image.dart';
import 'package:casting/service/apiservice/apiservices_org.dart';
import 'package:casting/model/orgmodel/org_get_artist_album_data.dart';
import 'package:casting/utils/app_loadbar.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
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

  void _showFullPhoto(
      BuildContext context, List<String> imageUrls, int initialIndex) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OrgFullPhotoViewer(
          imageUrls: imageUrls,
          initialIndex: initialIndex,
        ),
      ),
    );
  }

  Widget _buildGridItem(List<String> allImageUrls, int index) {
    final imageUrl = allImageUrls[index];
    return GestureDetector(
      onTap: () => _showFullPhoto(context, allImageUrls, index),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Stack(
          fit: StackFit.expand,
          children: [
            SvgPicture.asset(
              'assets/images/home_bg_org.svg',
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
          } else if (!snapshot.hasData || snapshot.data!.data.isEmpty) {
            return const Center(child: Text('No images available'));
          } else {
            final albumData = snapshot.data!;
            final imageUrls = albumData.data.map((item) => item.image).toList();
            return Padding(
              padding: const EdgeInsets.all(10.0),
              child: GridView.builder(
                itemCount: imageUrls.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 5,
                  crossAxisSpacing: 5,
                ),
                itemBuilder: (context, index) =>
                    _buildGridItem(imageUrls, index),
              ),
            );
          }
        },
      ),
    );
  }
}

class OrgFullPhotoViewer extends StatefulWidget {
  final List<String> imageUrls;
  final int initialIndex;

  const OrgFullPhotoViewer({
    Key? key,
    required this.imageUrls,
    required this.initialIndex,
  }) : super(key: key);

  @override
  State<OrgFullPhotoViewer> createState() => _OrgFullPhotoViewerState();
}

class _OrgFullPhotoViewerState extends State<OrgFullPhotoViewer> {
  late int _currentIndex;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: const Color.fromRGBO(208, 170, 43, 1),
        title: Text(
          '${_currentIndex + 1} / ${widget.imageUrls.length}',
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
      ),
      body: PhotoViewGallery.builder(
        pageController: _pageController,
        itemCount: widget.imageUrls.length,
        onPageChanged: (index) => setState(() => _currentIndex = index),
        builder: (context, index) {
          return PhotoViewGalleryPageOptions(
            imageProvider: CachedNetworkImageProvider(widget.imageUrls[index]),
            minScale: PhotoViewComputedScale.contained,
            maxScale: PhotoViewComputedScale.covered * 3,
          );
        },
        loadingBuilder: (context, event) => const Center(
          child: AppLoadbar(),
        ),
        backgroundDecoration: const BoxDecoration(color: Colors.black),
      ),
    );
  }
}
