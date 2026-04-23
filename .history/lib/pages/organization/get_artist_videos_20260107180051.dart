import 'package:casting/pages/apiservice/apiservices_org.dart';
import 'package:casting/pages/artistscreens/VideoPlayerScreen.dart';
import 'package:casting/pages/model/artistmodel/get_org_videos_data.dart';
import 'package:casting/pages/model/artistmodel/get_video_data.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:video_player/video_player.dart';

class GetAristVideos extends StatefulWidget {
  final int artistId;

  const GetAristVideos({Key? key, required this.artistId}) : super(key: key);

  @override
  State<GetAristVideos> createState() => _GetAristVideosState();
}

class _GetAristVideosState extends State<GetAristVideos> {
  late Future<GetOrgVideosData> futureVideoData;
  final List<VideoPlayerController> _controllers = [];
  final List<ChewieController> _chewieControllers = [];
  List<String> _videoUrls = [];

  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    loadVideos();
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    for (var chewieController in _chewieControllers) {
      chewieController.dispose();
    }
    super.dispose();
  }

  Future<void> loadVideos() async {
    setState(() {
      _isLoading = true;
    });

    final orgToken = await StorageUtil.getToken('organization');

    try {
      final videoData = await ApiServiceOrg().orgArtistVideos(
        context,
        'Token $orgToken',
        widget.artistId,
      );
      // Populate the _videoUrls list
      _videoUrls = videoData.data
          .map((item) => item.video ?? '') // Ensure video is not null
          .toList();

      // Initialize video controllers
      List<VideoData> videoItems =
          videoData.data.map((item) => VideoData(video: item.video)).toList();
      await initializeVideoControllers(videoItems);
    } catch (e) {
      print('Error loading videos: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> initializeVideoControllers(List<VideoData> videoItems) async {
    _controllers.clear();
    _chewieControllers.clear();

    for (var item in videoItems) {
      if (item.video != null) {
        try {
          final controller = VideoPlayerController.network(item.video!);
          await controller.initialize();

          final chewieController = ChewieController(
            videoPlayerController: controller,
            autoPlay: false,
            looping: false,
            showControls: false,
          );

          _controllers.add(controller);
          _chewieControllers.add(chewieController);
        } catch (e) {
          print('Error initializing video controller for ${item.video}: $e');
        }
      }
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromRGBO(208, 170, 43, 1),
        title: const Text(
          'Artist Reels',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
      body: _isLoading
          ? buildShimmerEffect() // Show shimmer while loading
          : _chewieControllers.isEmpty
              ? const Center(child: Text('No videos available'))
              : GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 4.0,
                    mainAxisSpacing: 4.0,
                  ),
                  itemCount: _chewieControllers.length,
                  itemBuilder: (context, index) {
                    final chewieController = _chewieControllers[index];
                    return GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => VideoPlayerScreen(
                              videoUrl: _videoUrls[
                                  index], // Navigate to the video player
                            ),
                          ),
                        );
                      },
                      child: Card(
                        color: Colors.white,
                        elevation: 4.0,
                        margin: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12.0),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              FittedBox(
                                fit: BoxFit.fill,
                                child: SizedBox(
                                  width: chewieController.videoPlayerController
                                          .value.size.width ??
                                      1,
                                  height: chewieController.videoPlayerController
                                          .value.size.height ??
                                      1,
                                  child: Chewie(
                                    controller: chewieController,
                                  ),
                                ),
                              ),
                              Center(
                                child: Icon(
                                  Icons.play_circle_fill,
                                  size: 50.0,
                                  color: Colors.white.withOpacity(0.8),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }

  Widget buildShimmerEffect() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 4.0,
          mainAxisSpacing: 4.0,
        ),
        itemCount: 6, // Number of shimmer items to display
        itemBuilder: (context, index) {
          return Card(
            color: Colors.white,
            elevation: 4.0,
            margin: const EdgeInsets.all(8.0),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10.0),
            ),
            child: Center(
              child: Container(
                color: Colors.grey,
              ),
            ),
          );
        },
      ),
    );
  }
}
