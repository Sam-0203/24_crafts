import 'dart:async';
import 'dart:io';

import 'package:casting/pages/apiservice/apiconstants.dart';
import 'package:casting/pages/apiservice/apiservices_artist.dart';
import 'package:casting/pages/artistscreens/VideoPlayerScreen.dart';
import 'package:casting/pages/model/artistmodel/get_video_data.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shimmer/shimmer.dart';
import 'package:video_compress/video_compress.dart';
import 'package:video_compress_plus/video_compress_plus.dart';
// import 'package:video_compress/video_compress.dart';
import 'package:video_player/video_player.dart';
import 'package:http/http.dart' as http;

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
//   List<int> _videoIds = []; // List to store video IDs
//   List<int> _selectedVideoIds = []; // List to track selected video IDs
//   bool _isSelectionMode = false; // Flag to indicate selection mode
//   bool _isLoading = true;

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
//       // Clear previous video lists before loading new ones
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

//   // Future<void> uploadVideo(XFile file) async {
//   //   setState(() {
//   //     _isLoading = true; // Show shimmer while uploading and refreshing
//   //   });

//   //   final videoFile = File(file.path);
//   //   final controller = VideoPlayerController.file(videoFile);

//   //   try {
//   //     await controller.initialize();

//   //     // Check if the video duration is longer than 1 minute (60 seconds)
//   //     final duration = controller.value.duration;
//   //     if (duration.inSeconds > 60) {
//   //       ScaffoldMessenger.of(context).showSnackBar(
//   //         const SnackBar(
//   //           content: Text('Video is too long. Please upload a video shorter than 1 minute.'),
//   //         ),
//   //       );
//   //       controller.dispose();
//   //       return;
//   //     }

//   //     final artistToken = await StorageUtil.getToken('artist');
//   //     final apiService = ApiServicesArtist();

//   //     await apiService.addVideo('Token $artistToken', videoFile.path);
//   //     print('Video uploaded successfully');
//   //     await loadVideos(); // Refresh video list after upload
//   //   } catch (e) {
//   //     print('Error uploading video: $e');
//   //   } finally {
//   //     controller.dispose();
//   //     setState(() {
//   //       _isLoading = false; // Hide shimmer after upload and refresh
//   //     });
//   //   }
//   // }

//   Future<void> uploadVideo(XFile file) async {
//     setState(() {
//       _isLoading = true; // Show shimmer while uploading and refreshing
//     });

//     try {
//       // Compress the video
//       final compressedVideo = await VideoCompress.compressVideo(
//         file.path,
//         quality: VideoQuality.LowQuality,
//         deleteOrigin:
//             true, // Set to true to delete the original file after compression
//       );

//       if (compressedVideo == null || compressedVideo.path == null) {
//         throw Exception('Video compression failed');
//       }

//       final videoFile = File(compressedVideo.path!);
//       final controller = VideoPlayerController.file(videoFile);

//       await controller.initialize();

//       // Check if the video duration is longer than 1 minute (60 seconds)
//       final duration = controller.value.duration;
//       if (duration.inSeconds > 60) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text(
//                 'Video is too long. Please upload a video shorter than 1 minute.'),
//           ),
//         );
//         controller.dispose();
//         return;
//       }

//       final artistToken = await StorageUtil.getToken('artist');
//       final apiService = ApiServicesArtist();

//       await apiService.addVideo('Token $artistToken', videoFile.path);
//       print('Video uploaded successfully');
//       await loadVideos(); // Refresh video list after upload
//     } catch (e) {
//       print('Error uploading video: $e');
//     } finally {
//       VideoCompress.deleteAllCache(); // Clean up cache after compression
//       setState(() {
//         _isLoading = false; // Hide shimmer after upload and refresh
//       });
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
//     // Clear previous controllers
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

//   // Handle long press to enable selection mode
//   void _onVideoLongPress(int videoId) {
//     setState(() {
//       _isSelectionMode = true;
//       _selectedVideoIds.add(videoId); // Start selection with this video
//     });
//   }

//   // Handle video tap in selection mode
//   void _onVideoTap(int videoId) {
//     setState(() {
//       if (_selectedVideoIds.contains(videoId)) {
//         _selectedVideoIds.remove(videoId); // Deselect if already selected
//       } else {
//         _selectedVideoIds.add(videoId); // Select video
//       }
//     });
//   }

//   // Cancel selection mode
//   void _cancelSelection() {
//     setState(() {
//       _isSelectionMode = false;
//       _selectedVideoIds.clear(); // Clear selection
//     });
//   }

//   // Confirm deletion before proceeding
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
//             '${ApiConstants.baseUrl}${ApiConstants.delete_video}$videoId/'); // Assuming delete video endpoint
//         final response = await http.delete(
//           url,
//           headers: {
//             'Authorization': 'Token $artistToken',
//           },
//         );

//         if (response.statusCode == 200) {
//           // Check for successful deletion
//           print('Successfully deleted video ID: $videoId');
//         } else {
//           print(
//               'Failed to delete video ID $videoId. Status code: ${response.statusCode}');
//         }
//       }
//       // Refresh the video list after deletion
//       await loadVideos();
//     } catch (e) {
//       print('Error deleting videos: $e');
//     } finally {
//       setState(() {
//         _isLoading = false;
//         _selectedVideoIds.clear(); // Clear selection after deletion
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('My Videos'),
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
//       body: _isLoading
//           ? buildShimmerEffect() // Show shimmer while loading
//           : _chewieControllers.isEmpty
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
//                     final videoId =
//                         _videoIds[index]; // Get the video ID for each video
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
//       floatingActionButton: FloatingActionButton(
//         onPressed: () => _getVideoFromGallery(),
//         child: const Icon(Icons.add),
//         splashColor: Colors.cyan,
//         focusColor: Colors.blue,
//         backgroundColor: Colors.amber,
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
//         itemCount: 6, // Number of shimmer items to display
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
class MyVideos extends StatefulWidget {
  const MyVideos({Key? key}) : super(key: key);

  @override
  State<MyVideos> createState() => _MyVideosState();
}

class _MyVideosState extends State<MyVideos> {
  late Future<GetVideoData?> futureVideoData;
  final List<VideoPlayerController> _controllers = [];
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

    final artistToken = await StorageUtil.getToken('artist');
    final apiService = ApiServicesArtist();

    try {
      _videoUrls.clear();
      _videoIds.clear();

      final videoData = await apiService.getVideo('Token $artistToken');
      if (videoData != null && videoData.data != null) {
        _videoUrls = videoData.data!.map((e) => e.video!).toList();
        _videoIds = videoData.data!
            .map((e) => e.id)
            .where((id) => id != null)
            .cast<int>()
            .toList();
        await initializeVideoControllers(_videoUrls);
      }
    } catch (e) {
      print('Error loading videos: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

//   Future<void> uploadVideo(XFile file) async {
//   setState(() {
//     _isUploading = true;
//     _uploadProgress = 0.0;
//     _uploadMessage = 'Compressing video...';
//   });

//   try {
//     // Start the compression
//     final compressedVideo = await VideoCompress.compressVideo(
//       file.path,
//       quality: VideoQuality.LowQuality,
//       deleteOrigin: true,
//       // You might also need to adjust the parameters as needed
//     );

//     if (compressedVideo == null || compressedVideo.path == null) {
//       throw Exception('Video compression failed');
//     }

//     final videoFile = File(compressedVideo.path!);
//     final controller = VideoPlayerController.file(videoFile);
//     await controller.initialize();

//     // Check the video duration
//     final duration = controller.value.duration;
//     if (duration.inSeconds > 60) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Video is too long. Please upload a video shorter than 1 minute.'),
//         ),
//       );
//       controller.dispose();
//       return;
//     }

//     // Proceed with the upload logic
//     setState(() {
//       _uploadMessage = 'Uploading...';
//       _uploadProgress = 0.5; // Just an example
//     });

//     final artistToken = await StorageUtil.getToken('artist');
//     final apiService = ApiServicesArtist();

//     // Mock API upload with delay
//     await Future.delayed(const Duration(seconds: 2));
//     await apiService.addVideo('Token $artistToken', videoFile.path);

//     setState(() {
//       _uploadMessage = 'Upload Complete!';
//       _uploadProgress = 1.0;
//     });
//     await Future.delayed(const Duration(seconds: 1));
//     print('Video uploaded successfully');
//     await loadVideos();

//   } catch (e) {
//     setState(() {
//       _uploadMessage = 'Upload failed. Error: $e';
//     });
//     print('Error uploading video: $e');

//   } finally {
//     // Clean up resources
//     VideoCompress.deleteAllCache();
//     setState(() {
//       _isUploading = false;
//       _uploadMessage = '';
//       _uploadProgress = 0.0;
//     });
//   }
// }

  // Future<void> uploadVideo(XFile file) async {
  //   setState(() {
  //     _isUploading = true;
  //     _uploadProgress = 0.0;
  //     _uploadMessage = 'Uploading video...'; // Show uploading message
  //   });

  //   try {
  //     // Compress the video
  //     final compressedVideo = await VideoCompress.compressVideo(
  //       file.path,
  //       quality: VideoQuality.MediumQuality,
  //       deleteOrigin: true,
  //     );

  //     if (compressedVideo == null || compressedVideo.path == null) {
  //       throw Exception('Video compression failed');
  //     }

  //     final videoFile = File(compressedVideo.path!);
  //     final controller = VideoPlayerController.file(videoFile);

  //     await controller.initialize();

  //     // Check video duration
  //     final duration = controller.value.duration;
  //     if (duration.inSeconds > 60) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         const SnackBar(
  //           content: Text(
  //               'Video is too long. Please upload a video shorter than 1 minute.'),
  //         ),
  //       );
  //       controller.dispose();
  //       return;
  //     }

  //     // Proceed with the upload
  //     final artistToken = await StorageUtil.getToken('artist');
  //     final apiService = ApiServicesArtist();

  //     // Mock API upload with delay
  //     await Future.delayed(const Duration(seconds: 2));
  //     await apiService.addVideo('Token $artistToken', videoFile.path);
  //     setState(() {
  //       _uploadMessage = 'Upload Complete!';
  //       _uploadProgress = 1.0;
  //     });

  //     // Delay to allow the message to be visible
  //     await Future.delayed(
  //         const Duration(seconds: 2)); // Adjust duration as needed

  //     // Reset the upload message
  //     setState(() {
  //       _uploadMessage = '';
  //       _uploadProgress = 0.0;
  //     });

  //     print('Video uploaded successfully');
  //     await loadVideos(); // Refresh the video list
  //   } catch (e) {
  //     setState(() {
  //       _uploadMessage = 'Upload failed. Error: $e';
  //     });
  //     print('Error uploading video: $e');
  //     throw Exception('Video compression failed: $e');
  //   } finally {
  //     VideoCompress.deleteAllCache();
  //     setState(() {
  //       _isUploading = false;
  //       _uploadProgress = 0.0;
  //     });
  //   }
  // }

  Future<void> uploadVideo(XFile file) async {
    setState(() {
      _isUploading = true;
      _uploadProgress = 0.0;
      _uploadMessage = 'Uploading video...'; // Show uploading message
    });

    try {
      // Compress the video
      final compressedVideo = await VideoCompress.compressVideo(
        file.path,
        quality: VideoQuality.MediumQuality,
        deleteOrigin: true,
      );

      if (compressedVideo == null || compressedVideo.path == null) {
        throw Exception('Video compression failed');
      }

      final videoFile = File(compressedVideo.path!);
      final controller = VideoPlayerController.file(videoFile);

      await controller.initialize();

      // Check video duration
      final duration = controller.value.duration;
      if (duration.inSeconds > 60) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
                'Video is too long. Please upload a video shorter than 1 minute.'),
          ),
        );
        controller.dispose();
        setState(() {
          _isUploading = false;
          _uploadProgress = 0.0;
        });
        return;
      }

      // Proceed with the upload
      final artistToken = await StorageUtil.getToken('artist');
      final apiService = ApiServicesArtist();

      // Mock API upload with delay
      await Future.delayed(const Duration(seconds: 2));
      await apiService.addVideo('Token $artistToken', videoFile.path);

      // Show success message briefly and reset states
      setState(() {
        _uploadMessage = 'Upload Complete!';
        _uploadProgress = 1.0;
      });

      // Delay for showing success message
      await Future.delayed(const Duration(seconds: 1));

      setState(() {
        _uploadMessage = '';
        _uploadProgress = 0.0;
        _isUploading = false; // Reset uploading state
      });

      print('Video uploaded successfully');
      await loadVideos(); // Refresh the video list
    } catch (e) {
      setState(() {
        _uploadMessage = 'Upload failed. Error: $e';
        _isUploading = false;
      });
      print('Error uploading video: $e');
      throw Exception('Video compression failed: $e');
    } finally {
      VideoCompress.deleteAllCache();
    }
  }

  Future<void> _getVideoFromGallery() async {
    final pickedFile =
        await ImagePicker().pickVideo(source: ImageSource.gallery);
    if (pickedFile != null) {
      await uploadVideo(pickedFile);
    }
  }

  Future<void> initializeVideoControllers(List<String> videoUrls) async {
    for (var controller in _controllers) {
      controller.dispose();
    }
    _controllers.clear();
    _chewieControllers.clear();

    for (var url in videoUrls) {
      try {
        final controller = VideoPlayerController.network(url);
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
        print('Error initializing video controller for $url: $e');
      }
    }

    setState(() {});
  }

  void _onVideoLongPress(int videoId) {
    setState(() {
      _isSelectionMode = true;
      _selectedVideoIds.add(videoId);
    });
  }

  // Method to handle video tap
  void _onVideoTap(int videoId) {
    setState(() {
      if (_selectedVideoIds.contains(videoId)) {
        _selectedVideoIds.remove(videoId); // Deselect if already selected
      } else {
        _selectedVideoIds.add(videoId); // Select video
      }
      // Update selection mode based on the current selection
      _isSelectionMode = _selectedVideoIds.isNotEmpty;
    });
  }

  // void _onVideoTap(int videoId) {
  //   setState(() {
  //     if (_selectedVideoIds.contains(videoId)) {
  //       _selectedVideoIds.remove(videoId);
  //     } else {
  //       _selectedVideoIds.add(videoId);
  //     }
  //   });
  // }

  void _cancelSelection() {
    setState(() {
      _isSelectionMode = false;
      _selectedVideoIds.clear();
    });
  }

  Future<void> _confirmDeletion() async {
    final shouldDelete = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Videos'),
        content:
            const Text('Are you sure you want to delete the selected videos?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (shouldDelete == true) {
      await deleteSelectedVideos();
    }
  }

  Future<void> deleteSelectedVideos() async {
    if (_selectedVideoIds.isEmpty) return;

    final artistToken = await StorageUtil.getToken('artist');
    try {
      setState(() {
        _isLoading = true;
      });

      for (var videoId in _selectedVideoIds) {
        final url = Uri.parse(
            '${ApiConstants.baseUrl}${ApiConstants.delete_video}$videoId/');
        final response = await http.delete(
          url,
          headers: {
            'Authorization': 'Token $artistToken',
          },
        );

        if (response.statusCode == 200) {
          print('Successfully deleted video ID: $videoId');
        } else {
          print(
              'Failed to delete video ID $videoId. Status code: ${response.statusCode}');
        }
      }
      await loadVideos();
    } catch (e) {
      print('Error deleting videos: $e');
    } finally {
      setState(() {
        _isLoading = false;
        _selectedVideoIds.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromRGBO(208, 170, 43, 1),
        title: const Text(
          'My Videos',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
        actions: _isSelectionMode
            ? [
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: _confirmDeletion,
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: _cancelSelection,
                ),
              ]
            : null,
      ),
      // body: Stack(children: [
      //   _isLoading
      //       ? Center(
      //       child: Image.asset(
      //         'assets/images/progressbar.gif', // Your GIF path
      //         width: 100, // Adjust the width
      //         height: 100, // Adjust the height
      //       ),
      //     )
      //       :

      body: Stack(children: [
        // Show shimmer while loading
        if (_isLoading)
          buildShimmerEffect()

        // Show GIF loader if uploading the first video
        else if (_isUploading && _chewieControllers.isEmpty)
          Center(
            child: Column(
                // mainAxisSize: MainAxisSize.min,
                // children: [
                //   Image.asset(
                //     'assets/images/progressbar.gif', // GIF loader
                //     width: 100,
                //     height: 100,
                //   ),
                //   const SizedBox(height: 10),
                //   Text(
                //     _uploadMessage,
                //     style: const TextStyle(fontSize: 16),
                //   ),
                // ],
                ),
          )

        // Show "No videos available" when no videos exist and not uploading
        else if (_chewieControllers.isEmpty)
          const Center(
            child: Text('No videos available'),
          )

        // Show video grid when videos are available
        else
          _chewieControllers.isEmpty
              ? const Center(child: Text('No videos available'))
              : GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 1,
                    crossAxisSpacing: 4.0,
                    mainAxisSpacing: 2.0,
                    childAspectRatio: 14 / 7,
                  ),
                  itemCount: _chewieControllers.length,
                  itemBuilder: (context, index) {
                    final chewieController = _chewieControllers[index];
                    final videoId = _videoIds[index];
                    final isSelected = _selectedVideoIds.contains(videoId);

                    return GestureDetector(
                      onLongPress: () => _onVideoLongPress(videoId),
                      onTap: _isSelectionMode
                          ? () => _onVideoTap(videoId)
                          : () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => VideoPlayerScreen(
                                    videoUrl: _videoUrls[index],
                                  ),
                                ),
                              );
                            },
                      child: Stack(
                        children: [
                          Card(
                            color: Colors.white,
                            elevation: 4.0,
                            margin: const EdgeInsets.symmetric(
                                horizontal: 30, vertical: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10.0),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10.0),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  FittedBox(
                                    fit: BoxFit.cover,
                                    alignment: Alignment.center,
                                    child: SizedBox(
                                      width: chewieController
                                              .videoPlayerController
                                              .value
                                              .size
                                              .width ??
                                          1,
                                      height: chewieController
                                              .videoPlayerController
                                              .value
                                              .size
                                              .height ??
                                          1,
                                      child:
                                          Chewie(controller: chewieController),
                                    ),
                                  ),
                                  Center(
                                    child: Icon(
                                      Icons.play_circle_fill,
                                      size: 60.0,
                                      color: Colors.white.withOpacity(0.8),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          if (isSelected)
                            Positioned(
                              top: 0,
                              right: 0,
                              child:
                                  Icon(Icons.check_circle, color: Colors.blue),
                            ),
                        ],
                      ),
                    );
                  },
                ),
        if (_isUploading)
          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.7),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 250,
                      child: LinearProgressIndicator(
                          value: _uploadProgress,
                          minHeight: 15,
                          backgroundColor: Colors.grey,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                              const Color.fromRGBO(208, 170, 43, 1))),
                    ),
                    const SizedBox(height: 15),
                    Text(_uploadMessage,
                        style:
                            const TextStyle(color: Colors.white, fontSize: 16)),
                  ],
                ),
              ),
            ),
          ),
      ]),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _getVideoFromGallery(),
        child: const Icon(Icons.add),
        splashColor: Colors.cyan,
        focusColor: Colors.blue,
        backgroundColor: const Color.fromRGBO(208, 170, 43, 1),
      ),
    );
  }

  Widget buildShimmerEffect() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: GridView.builder(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 1,
          crossAxisSpacing: 4.0,
          mainAxisSpacing: 2.0,
          childAspectRatio: 14 / 7,
        ),
        itemCount: 6,
        itemBuilder: (context, index) {
          return Card(
            color: Colors.white,
            elevation: 4.0,
            margin: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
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
