import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:casting/pages/apiservice/apiconstants.dart';
import 'package:casting/pages/apiservice/apiservices_artist.dart';
import 'package:casting/pages/artistscreens/VideoPlayerScreen.dart';
import 'package:casting/pages/model/artistmodel/get_video_data.dart';
import 'package:casting/utils/snackbar.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shimmer/shimmer.dart';
import 'package:video_compress/video_compress.dart';
// import 'package:video_compress/video_compress.dart';
import 'package:video_player/video_player.dart';
import 'package:http/http.dart' as http;

class MyVideos extends StatefulWidget {
  const MyVideos({Key? key}) : super(key: key);

  @override
  State<MyVideos> createState() => _MyVideosState();
}

class _MyVideosState extends State<MyVideos> {
  final List<VideoPlayerController> _videoControllers = [];
  final List<ChewieController> _chewieControllers = [];

  List<String> _videoUrls = [];
  List<int> _videoIds = [];
  List<int> _selectedVideoIds = [];

  bool _isSelectionMode = false;
  bool _isLoading = true;
  bool _isUploading = false;

  double _uploadProgress = 0.0;
  String _uploadMessage = '';

  @override
  void initState() {
    super.initState();
    _loadVideos();
  }

  @override
  void dispose() {
    for (final c in _chewieControllers) {
      c.dispose();
    }
    for (final v in _videoControllers) {
      v.dispose();
    }
    super.dispose();
  }

  /* ---------------- LOAD VIDEOS ---------------- */

  Future<void> _loadVideos() async {
    setState(() => _isLoading = true);

    try {
      final token = await StorageUtil.getToken('artist');
      final res = await ApiServicesArtist().getVideo('Token $token');

      _clearControllers();

      if (res?.data != null) {
        _videoUrls = res!.data!.map((e) => e.video!).toList();
        _videoIds = res.data!.map((e) => e.id!).toList();
        await _initControllers();
      }
    } catch (e) {
      debugPrint('Load video error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _clearControllers() {
    for (final c in _chewieControllers) {
      c.dispose();
    }
    for (final v in _videoControllers) {
      v.dispose();
    }
    _chewieControllers.clear();
    _videoControllers.clear();
  }

  Future<void> _initControllers() async {
    for (final url in _videoUrls) {
      final vc = VideoPlayerController.network(url);
      await vc.initialize();

      _videoControllers.add(vc);
      _chewieControllers.add(
        ChewieController(
          videoPlayerController: vc,
          autoPlay: false,
          looping: false,
          showControls: false,
        ),
      );
    }
  }

  /* ---------------- UPLOAD VIDEO ---------------- */

  // Future<void> _pickVideo() async {
  //   final file = await ImagePicker().pickVideo(source: ImageSource.gallery);
  //   if (file == null) return;

  //   setState(() {
  //     _isUploading = true;
  //     _uploadMessage = 'Uploading video...';
  //     _uploadProgress = 0.2;
  //   });

  //   try {
  //     final compressed = await VideoCompress.compressVideo(
  //       file.path,
  //       quality: VideoQuality.MediumQuality,
  //       deleteOrigin: true,
  //     );

  //     if (compressed?.path == null) return;

  //     final controller =
  //         VideoPlayerController.file(File(compressed!.path!));
  //     await controller.initialize();

  //     if (controller.value.duration.inSeconds > 60) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         const SnackBar(content: Text('Video must be under 1 minute')),
  //       );
  //       controller.dispose();
  //       return;
  //     }

  //     final token = await StorageUtil.getToken('artist');
  //     await ApiServicesArtist().addVideo('Token $token', compressed.path!);

  //     setState(() {
  //       _uploadProgress = 1;
  //       _uploadMessage = 'Upload complete';
  //     });

  //     await _loadVideos();
  //   } catch (e) {
  //     debugPrint('Upload error: $e');
  //   } finally {
  //     VideoCompress.deleteAllCache();
  //     setState(() {
  //       _isUploading = false;
  //       _uploadProgress = 0;
  //       _uploadMessage = '';
  //     });
  //   }
  // }

  Future<void> _pickVideo() async {
    if (_videoUrls.length >= 4) {
      showCustomSnackBar(context, "You can upload a maximum of 4 videos");
      return;
    }

    final file = await ImagePicker().pickVideo(source: ImageSource.gallery);
    if (file == null) return;

    // 🔥 STEP 1: QUICK duration check (no compression)
    final controller = VideoPlayerController.file(File(file.path));
    await controller.initialize();

    final durationInSeconds = controller.value.duration.inSeconds;
    controller.dispose();

    if (durationInSeconds > 60) {
      showCustomSnackBar(context, "Video must be under 1 minute");
      return;
    }

    // ✅ STEP 2: Now start upload flow
    setState(() {
      _isUploading = true;
      _uploadMessage = 'Uploading video...';
      _uploadProgress = 0.2;
    });

    try {
      // 🔥 STEP 3: Compress only valid videos
      final compressed = await VideoCompress.compressVideo(
        file.path,
        quality: VideoQuality.MediumQuality,
        deleteOrigin: false, // safer
      );

      if (compressed?.path == null) return;

      final token = await StorageUtil.getToken('artist');
      await ApiServicesArtist().addVideo('Token $token', compressed!.path!);

      setState(() {
        _uploadProgress = 1;
        _uploadMessage = 'Upload complete';
      });

      await _loadVideos();
    } catch (e) {
      debugPrint('Upload error: $e');
    } finally {
      VideoCompress.deleteAllCache();
      setState(() {
        _isUploading = false;
        _uploadProgress = 0;
        _uploadMessage = '';
      });
    }
  }

  /* ---------------- DELETE ---------------- */

  void _toggleSelect(int id) {
    setState(() {
      _selectedVideoIds.contains(id)
          ? _selectedVideoIds.remove(id)
          : _selectedVideoIds.add(id);

      _isSelectionMode = _selectedVideoIds.isNotEmpty;
    });
  }

  Future<void> _deleteSelected() async {
    if (_selectedVideoIds.isEmpty) return;

    final shouldDelete = await _showDeleteDialog();
    if (!shouldDelete) return;

    final token = await StorageUtil.getToken('artist');

    final uri = Uri.parse(
      '${ApiConstants.baseUrl}${ApiConstants.delete_video}',
    );

    debugPrint('DELETE URL => $uri');
    debugPrint('VIDEO IDS => $_selectedVideoIds');

    try {
      final response = await http.delete(
        uri,
        headers: {
          'Authorization': 'Token $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'video_ids': _selectedVideoIds,
        }),
      );

      debugPrint('Status Code: ${response.statusCode}');
      debugPrint('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        _selectedVideoIds.clear();
        _isSelectionMode = false;

        showCustomSnackBar(context, "Videos deleted successfully");

        await _loadVideos();
      } else {
        throw Exception(response.body);
      }
    } catch (e) {
      debugPrint('Delete error: $e');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to delete videos')),
      );
    }
  }

  Future<bool> _showDeleteDialog() async {
    return await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (context) {
            return AlertDialog(
              title: const Text('Delete Videos'),
              content: const Text(
                'Are you sure you want to delete the selected videos?',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.pop(context, true),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                  ),
                  child: const Text('Delete'),
                ),
              ],
            );
          },
        ) ??
        false;
  }

  // Future<void> _deleteSelected() async {
  //   final token = await StorageUtil.getToken('artist');

  //   for (final id in _selectedVideoIds) {
  //     await http.delete(
  //       Uri.parse('${ApiConstants.baseUrl}${ApiConstants.delete_video}$video_ids'),
  //       headers: {'Authorization': 'Token $token'},
  //     );
  //   }

  //   _selectedVideoIds.clear();
  //   _isSelectionMode = false;
  //   await _loadVideos();
  // }

  /* ---------------- UI ---------------- */

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromRGBO(208, 170, 43, 1),
        title: const Text('My Videos',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        actions: _isSelectionMode
            ? [
                IconButton(
                    icon: const Icon(Icons.delete), onPressed: _deleteSelected),
                IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      setState(() {
                        _isSelectionMode = false;
                        _selectedVideoIds.clear();
                      });
                    }),
              ]
            : null,
      ),
      body: Stack(
        children: [
          if (_isLoading)
            _buildShimmer()
          else if (_chewieControllers.isEmpty)
            const Center(child: Text('No videos available'))
          else
            GridView.builder(
              padding: const EdgeInsets.only(bottom: 80),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 1,
                childAspectRatio: 14 / 7,
              ),
              itemCount: _chewieControllers.length,
              itemBuilder: (_, i) {
                final selected = _selectedVideoIds.contains(_videoIds[i]);

                return GestureDetector(
                  onLongPress: () => _toggleSelect(_videoIds[i]),
                  onTap: _isSelectionMode
                      ? () => _toggleSelect(_videoIds[i])
                      : () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  VideoPlayerScreen(videoUrl: _videoUrls[i]),
                            ),
                          ),
                  child: Stack(
                    children: [
                      Card(
                        margin: const EdgeInsets.all(12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              // Full card video thumbnail
                              FittedBox(
                                fit: BoxFit
                                    .cover, // 🔥 fill entire card horizontally & vertically
                                clipBehavior: Clip.hardEdge,
                                child: SizedBox(
                                  width: _videoControllers[i].value.size.width,
                                  height:
                                      _videoControllers[i].value.size.height,
                                  child:
                                      Chewie(controller: _chewieControllers[i]),
                                ),
                              ),

                              // Play icon overlay
                              const Center(
                                child: Icon(Icons.play_circle_fill,
                                    size: 60, color: Colors.white70),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Card(
                      //   margin: const EdgeInsets.all(12),
                      //   shape: RoundedRectangleBorder(
                      //       borderRadius: BorderRadius.circular(10)),
                      //   child: ClipRRect(
                      //     borderRadius: BorderRadius.circular(10),
                      //     child: Stack(
                      //       fit: StackFit.expand,
                      //       children: [
                      //         Chewie(controller: _chewieControllers[i]),
                      //         const Center(
                      //           child: Icon(Icons.play_circle_fill,
                      //               size: 60, color: Colors.white70),
                      //         ),
                      //       ],
                      //     ),
                      //   ),
                      // ),
                      if (selected)
                        const Positioned(
                          top: 8,
                          right: 8,
                          child: Icon(Icons.check_circle, color: Colors.blue),
                        ),
                    ],
                  ),
                );
              },
            ),
          if (_isUploading)
            Positioned.fill(
              child: Container(
                color: Colors.black54, // semi-transparent overlay
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Responsive width
                    SizedBox(
                      width: MediaQuery.of(context).size.width *
                          0.6, // 60% of screen width
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8), // rounded edges
                        child: LinearProgressIndicator(
                          value: _uploadProgress,
                          color: const Color.fromRGBO(208, 170, 43, 1),
                          backgroundColor: Colors.white24,
                          minHeight: 8, // optional thickness
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _uploadMessage,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Positioned.fill(
          //   child: Container(
          //     color: Colors.black54,
          //     child: Column(
          //       mainAxisAlignment: MainAxisAlignment.center,
          //       children: [
          //         LinearProgressIndicator(
          //           value: _uploadProgress,
          //           color: const Color.fromRGBO(208, 170, 43, 1),
          //         ),
          //         const SizedBox(height: 12),
          //         Text(_uploadMessage,
          //             style: const TextStyle(color: Colors.white)),
          //       ],
          //     ),
          //   ),
          // ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color.fromRGBO(208, 170, 43, 1),
        onPressed: _pickVideo,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: ListView.builder(
        itemCount: 4,
        itemBuilder: (_, __) => Container(
          margin: const EdgeInsets.all(12),
          height: 150,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      ),
    );
  }
}

// class MyVideos extends StatefulWidget {
//   const MyVideos({Key? key}) : super(key: key);

//   @override
//   State<MyVideos> createState() => _MyVideosState();
// }

// class _MyVideosState extends State<MyVideos> {
//   late Future<GetVideoData?> futureVideoData;
//   final List<VideoPlayerController> _controllers = [];
//   final List<ChewieController> _chewieControllers = [];
//   List<String> _videoUrls = [];
//   List<int> _videoIds = [];
//   List<int> _selectedVideoIds = [];
//   bool _isSelectionMode = false;
//   bool _isLoading = true;
//   bool _isUploading = false;
//   double _uploadProgress = 0.0;
//   String _uploadMessage = '';

//   @override
//   void initState() {
//     super.initState();
//     loadVideos();
//   }

//   @override
//   void dispose() {
//     for (var controller in _controllers) {
//       controller.dispose();
//     }
//     for (var chewieController in _chewieControllers) {
//       chewieController.dispose();
//     }
//     super.dispose();
//   }

//   Future<void> loadVideos() async {
//     setState(() {
//       _isLoading = true;
//     });

//     final artistToken = await StorageUtil.getToken('artist');
//     final apiService = ApiServicesArtist();

//     try {
//       _videoUrls.clear();
//       _videoIds.clear();

//       final videoData = await apiService.getVideo('Token $artistToken');
//       if (videoData != null && videoData.data != null) {
//         _videoUrls = videoData.data!.map((e) => e.video!).toList();
//         _videoIds = videoData.data!
//             .map((e) => e.id)
//             .where((id) => id != null)
//             .cast<int>()
//             .toList();
//         await initializeVideoControllers(_videoUrls);
//       }
//     } catch (e) {
//       print('Error loading videos: $e');
//     } finally {
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }

//   Future<void> uploadVideo(XFile file) async {
//     setState(() {
//       _isUploading = true;
//       _uploadProgress = 0.0;
//       _uploadMessage = 'Uploading video...'; // Show uploading message
//     });

//     try {
//       // Compress the video
//       final compressedVideo = await VideoCompress.compressVideo(
//         file.path,
//         quality: VideoQuality.MediumQuality,
//         deleteOrigin: true,
//       );

//       if (compressedVideo == null || compressedVideo.path == null) {
//         throw Exception('Video compression failed');
//       }

//       final videoFile = File(compressedVideo.path!);
//       final controller = VideoPlayerController.file(videoFile);

//       await controller.initialize();

//       // Check video duration
//       final duration = controller.value.duration;
//       if (duration.inSeconds > 60) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text(
//                 'Video is too long. Please upload a video shorter than 1 minute.'),
//           ),
//         );
//         controller.dispose();
//         setState(() {
//           _isUploading = false;
//           _uploadProgress = 0.0;
//         });
//         return;
//       }

//       // Proceed with the upload
//       final artistToken = await StorageUtil.getToken('artist');
//       final apiService = ApiServicesArtist();

//       // Mock API upload with delay
//       await Future.delayed(const Duration(seconds: 2));
//       await apiService.addVideo('Token $artistToken', videoFile.path);

//       // Show success message briefly and reset states
//       setState(() {
//         _uploadMessage = 'Upload Complete!';
//         _uploadProgress = 1.0;
//       });

//       // Delay for showing success message
//       await Future.delayed(const Duration(seconds: 1));

//       setState(() {
//         _uploadMessage = '';
//         _uploadProgress = 0.0;
//         _isUploading = false; // Reset uploading state
//       });

//       print('Video uploaded successfully');
//       await loadVideos(); // Refresh the video list
//     } catch (e) {
//       setState(() {
//         _uploadMessage = 'Upload failed. Error: $e';
//         _isUploading = false;
//       });
//       print('Error uploading video: $e');
//       throw Exception('Video compression failed: $e');
//     } finally {
//       VideoCompress.deleteAllCache();
//     }
//   }

//   Future<void> _getVideoFromGallery() async {
//     final pickedFile =
//         await ImagePicker().pickVideo(source: ImageSource.gallery);
//     if (pickedFile != null) {
//       await uploadVideo(pickedFile);
//     }
//   }

//   Future<void> initializeVideoControllers(List<String> videoUrls) async {
//     for (var controller in _controllers) {
//       controller.dispose();
//     }
//     _controllers.clear();
//     _chewieControllers.clear();

//     for (var url in videoUrls) {
//       try {
//         final controller = VideoPlayerController.network(url);
//         await controller.initialize();

//         final chewieController = ChewieController(
//           videoPlayerController: controller,
//           autoPlay: false,
//           looping: false,
//           showControls: false,
//         );

//         _controllers.add(controller);
//         _chewieControllers.add(chewieController);
//       } catch (e) {
//         print('Error initializing video controller for $url: $e');
//       }
//     }

//     setState(() {});
//   }

//   void _onVideoLongPress(int videoId) {
//     setState(() {
//       _isSelectionMode = true;
//       _selectedVideoIds.add(videoId);
//     });
//   }

//   // Method to handle video tap
//   void _onVideoTap(int videoId) {
//     setState(() {
//       if (_selectedVideoIds.contains(videoId)) {
//         _selectedVideoIds.remove(videoId); // Deselect if already selected
//       } else {
//         _selectedVideoIds.add(videoId); // Select video
//       }
//       // Update selection mode based on the current selection
//       _isSelectionMode = _selectedVideoIds.isNotEmpty;
//     });
//   }

//   void _cancelSelection() {
//     setState(() {
//       _isSelectionMode = false;
//       _selectedVideoIds.clear();
//     });
//   }

//   Future<void> _confirmDeletion() async {
//     final shouldDelete = await showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Delete Videos'),
//         content:
//             const Text('Are you sure you want to delete the selected videos?'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.of(context).pop(false),
//             child: const Text('Cancel'),
//           ),
//           TextButton(
//             onPressed: () => Navigator.of(context).pop(true),
//             child: const Text('Delete'),
//           ),
//         ],
//       ),
//     );

//     if (shouldDelete == true) {
//       await deleteSelectedVideos();
//     }
//   }

//   Future<void> deleteSelectedVideos() async {
//     if (_selectedVideoIds.isEmpty) return;

//     final artistToken = await StorageUtil.getToken('artist');
//     try {
//       setState(() {
//         _isLoading = true;
//       });

//       for (var videoId in _selectedVideoIds) {
//         final url = Uri.parse(
//             '${ApiConstants.baseUrl}${ApiConstants.delete_video}$videoId/');
//         final response = await http.delete(
//           url,
//           headers: {
//             'Authorization': 'Token $artistToken',
//           },
//         );

//         if (response.statusCode == 200) {
//           print('Successfully deleted video ID: $videoId');
//         } else {
//           print(
//               'Failed to delete video ID $videoId. Status code: ${response.statusCode}');
//         }
//       }
//       await loadVideos();
//     } catch (e) {
//       print('Error deleting videos: $e');
//     } finally {
//       setState(() {
//         _isLoading = false;
//         _selectedVideoIds.clear();
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         backgroundColor: const Color.fromRGBO(208, 170, 43, 1),
//         title: const Text(
//           'My Videos',
//           style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//         ),
//         centerTitle: false,
//         actions: _isSelectionMode
//             ? [
//                 IconButton(
//                   icon: const Icon(Icons.delete),
//                   onPressed: _confirmDeletion,
//                 ),
//                 IconButton(
//                   icon: const Icon(Icons.close),
//                   onPressed: _cancelSelection,
//                 ),
//               ]
//             : null,
//       ),
//       // body: Stack(children: [
//       //   _isLoading
//       //       ? Center(
//       //       child: Image.asset(
//       //         'assets/images/progressbar.gif', // Your GIF path
//       //         width: 100, // Adjust the width
//       //         height: 100, // Adjust the height
//       //       ),
//       //     )
//       //       :

//       body: Stack(children: [
//         // Show shimmer while loading
//         if (_isLoading)
//           buildShimmerEffect()

//         // Show GIF loader if uploading the first video
//         else if (_isUploading && _chewieControllers.isEmpty)
//           Center(
//             child: Column(
//                 // mainAxisSize: MainAxisSize.min,
//                 // children: [
//                 //   Image.asset(
//                 //     'assets/images/progressbar.gif', // GIF loader
//                 //     width: 100,
//                 //     height: 100,
//                 //   ),
//                 //   const SizedBox(height: 10),
//                 //   Text(
//                 //     _uploadMessage,
//                 //     style: const TextStyle(fontSize: 16),
//                 //   ),
//                 // ],
//                 ),
//           )

//         // Show "No videos available" when no videos exist and not uploading
//         else if (_chewieControllers.isEmpty)
//           const Center(
//             child: Text('No videos available'),
//           )

//         // Show video grid when videos are available
//         else
//           _chewieControllers.isEmpty
//               ? const Center(child: Text('No videos available'))
//               : GridView.builder(
//                   gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//                     crossAxisCount: 1,
//                     crossAxisSpacing: 4.0,
//                     mainAxisSpacing: 2.0,
//                     childAspectRatio: 14 / 7,
//                   ),
//                   itemCount: _chewieControllers.length,
//                   itemBuilder: (context, index) {
//                     final chewieController = _chewieControllers[index];
//                     final videoId = _videoIds[index];
//                     final isSelected = _selectedVideoIds.contains(videoId);

//                     return GestureDetector(
//                       onLongPress: () => _onVideoLongPress(videoId),
//                       onTap: _isSelectionMode
//                           ? () => _onVideoTap(videoId)
//                           : () {
//                               Navigator.push(
//                                 context,
//                                 MaterialPageRoute(
//                                   builder: (context) => VideoPlayerScreen(
//                                     videoUrl: _videoUrls[index],
//                                   ),
//                                 ),
//                               );
//                             },
//                       child: Stack(
//                         children: [
//                           Card(
//                             color: Colors.white,
//                             elevation: 4.0,
//                             margin: const EdgeInsets.symmetric(
//                                 horizontal: 30, vertical: 10),
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(10.0),
//                             ),
//                             child: ClipRRect(
//                               borderRadius: BorderRadius.circular(10.0),
//                               child: Stack(
//                                 fit: StackFit.expand,
//                                 children: [
//                                   FittedBox(
//                                     fit: BoxFit.cover,
//                                     alignment: Alignment.center,
//                                     child: SizedBox(
//                                       width: chewieController
//                                               .videoPlayerController
//                                               .value
//                                               .size
//                                               .width ??
//                                           1,
//                                       height: chewieController
//                                               .videoPlayerController
//                                               .value
//                                               .size
//                                               .height ??
//                                           1,
//                                       child:
//                                           Chewie(controller: chewieController),
//                                     ),
//                                   ),
//                                   Center(
//                                     child: Icon(
//                                       Icons.play_circle_fill,
//                                       size: 60.0,
//                                       color: Colors.white.withOpacity(0.8),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ),
//                           if (isSelected)
//                             Positioned(
//                               top: 0,
//                               right: 0,
//                               child:
//                                   Icon(Icons.check_circle, color: Colors.blue),
//                             ),
//                         ],
//                       ),
//                     );
//                   },
//                 ),
//         if (_isUploading)
//           Positioned.fill(
//             child: Container(
//               color: Colors.black.withOpacity(0.7),
//               child: Center(
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     SizedBox(
//                       width: 250,
//                       child: LinearProgressIndicator(
//                           value: _uploadProgress,
//                           minHeight: 15,
//                           backgroundColor: Colors.grey,
//                           valueColor: const AlwaysStoppedAnimation<Color>(
//                               const Color.fromRGBO(208, 170, 43, 1))),
//                     ),
//                     const SizedBox(height: 15),
//                     Text(_uploadMessage,
//                         style:
//                             const TextStyle(color: Colors.white, fontSize: 16)),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//       ]),
//       floatingActionButton: FloatingActionButton(
//         onPressed: () => _getVideoFromGallery(),
//         child: const Icon(Icons.add),
//         splashColor: Colors.cyan,
//         focusColor: Colors.blue,
//         backgroundColor: const Color.fromRGBO(208, 170, 43, 1),
//       ),
//     );
//   }

//   Widget buildShimmerEffect() {
//     return Shimmer.fromColors(
//       baseColor: Colors.grey[300]!,
//       highlightColor: Colors.grey[100]!,
//       child: GridView.builder(
//         gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//           crossAxisCount: 1,
//           crossAxisSpacing: 4.0,
//           mainAxisSpacing: 2.0,
//           childAspectRatio: 14 / 7,
//         ),
//         itemCount: 6,
//         itemBuilder: (context, index) {
//           return Card(
//             color: Colors.white,
//             elevation: 4.0,
//             margin: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(10.0),
//             ),
//             child: Center(
//               child: Container(
//                 color: Colors.grey,
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
// }
