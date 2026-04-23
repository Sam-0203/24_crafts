import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:casting/pages/apiservice/apiconstants.dart';
import 'package:casting/pages/apiservice/apiservices_artist.dart';
import 'package:casting/pages/artistscreens/VideoPlayerScreen.dart';
import 'package:casting/utils/appdialog.dart';
import 'package:casting/utils/snackbar.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shimmer/shimmer.dart';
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
  static const int _maxUploadBytes = 25 * 1024 * 1024;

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
      if (token == null || token.isEmpty) {
        if (!mounted) return;
        showCustomSnackBar(context, "Please login again to load videos");
        _clearControllers();
        _videoUrls = [];
        _videoIds = [];
        return;
      }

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
      final vc = VideoPlayerController.networkUrl(Uri.parse(url));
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

  Future<void> _pickVideo() async {
    if (_videoUrls.length >= 4) {
      showCustomSnackBar(context, "You can upload a maximum of 4 videos");
      return;
    }

    final file = await ImagePicker().pickVideo(source: ImageSource.gallery);
    if (file == null) return;

    // Step 1: quick duration check before upload.
    final controller = VideoPlayerController.file(File(file.path));
    try {
      await controller.initialize();
      final durationInSeconds = controller.value.duration.inSeconds;
      if (durationInSeconds > 60) {
        showCustomSnackBar(context, "Video must be under 1 minute");
        return;
      }
    } catch (_) {
      showCustomSnackBar(context, "Unable to read selected video");
      return;
    } finally {
      controller.dispose();
    }

    // Step 2: start upload flow.
    setState(() {
      _isUploading = true;
      _uploadMessage = 'Preparing video...';
      _uploadProgress = 0.15;
    });

    try {
      final uploadPath = file.path;

      final token = await StorageUtil.getToken('artist');
      if (token == null || token.isEmpty) {
        throw Exception('Missing artist token');
      }

      final uploadSize = await File(uploadPath).length();
      if (uploadSize > _maxUploadBytes) {
        final currentMb = (uploadSize / (1024 * 1024)).toStringAsFixed(1);
        final maxMb = (_maxUploadBytes / (1024 * 1024)).toStringAsFixed(0);
        throw Exception(
          'Video is too large ($currentMb MB). Please keep it under $maxMb MB.',
        );
      }

      setState(() {
        _uploadMessage = 'Uploading video...';
        _uploadProgress = 0.75;
      });

      await ApiServicesArtist().addVideo('Token $token', uploadPath);

      if (!mounted) return;
      setState(() {
        _uploadProgress = 1;
        _uploadMessage = 'Upload complete';
      });
      showCustomSnackBar(context, "Video uploaded successfully");

      await _loadVideos();
    } catch (e) {
      debugPrint('Upload error: $e');
      if (!mounted) return;
      final errorText = e.toString();
      final message = errorText.contains('413')
          ? 'Upload blocked by server limit. Please ask backend to increase upload size.'
          : (errorText.replaceFirst('Exception: ', '').trim().isEmpty
              ? 'Failed to upload video'
              : errorText.replaceFirst('Exception: ', '').trim());
      showCustomSnackBar(context, message);
    } finally {
      if (!mounted) return;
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

    final confirmed = await AppDialog.confirm(
      context: context,
      title: 'Delete Videos',
      message: 'Are you sure you want to delete the selected videos?',
      confirmText: 'Delete',
      confirmColor: Colors.red,
      confirmTextColor: Colors.white,
      cancelText: 'Cancel',
    );

    if (confirmed != true) return;

    // final shouldDelete = await _showDeleteDialog();
    // if (!shouldDelete) return;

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

  // Future<bool> _showDeleteDialog() async {
  //   return await showDialog<bool>(
  //         context: context,
  //         barrierDismissible: false,
  //         builder: (context) {
  //           return AlertDialog(
  //             title: const Text('Delete Videos'),
  //             content: const Text(
  //               'Are you sure you want to delete the selected videos?',
  //             ),
  //             actions: [
  //               TextButton(
  //                 onPressed: () => Navigator.pop(context, false),
  //                 child: const Text('Cancel'),
  //               ),
  //               ElevatedButton(
  //                 onPressed: () => Navigator.pop(context, true),
  //                 style: ElevatedButton.styleFrom(
  //                   backgroundColor: Colors.red,
  //                 ),
  //                 child: const Text('Delete'),
  //               ),
  //             ],
  //           );
  //         },
  //       ) ??
  //       false;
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
