import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:casting/service/apiservice/apiconstants.dart';
import 'package:casting/service/apiservice/apiservices_artist.dart';
import 'package:casting/pages/screens/artistscreens/VideoPlayerScreen.dart';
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
    _clearControllers();
    super.dispose();
  }

  /* ---------------- LOAD VIDEOS ---------------- */

  Future<void> _loadVideos() async {
    // FIX 2: set loading true and clear old data BEFORE async gap
    if (mounted) setState(() => _isLoading = true);

    try {
      final token = await StorageUtil.getToken('artist');
      if (token == null || token.isEmpty) {
        if (!mounted) return;
        showCustomSnackBar(context, "Please login again to load videos");
        _clearControllers();
        if (mounted) {
          setState(() {
            _videoUrls = [];
            _videoIds = [];
          });
        }
        return;
      }

      final res = await ApiServicesArtist().getVideo('Token $token');

      // Dispose old controllers before replacing
      _clearControllers();

      if (res?.data != null && res!.data!.isNotEmpty) {
        _videoUrls = res.data!.map((e) => e.video!).toList();
        _videoIds = res.data!.map((e) => e.id!).toList();

        // FIX 2: initialize controllers one-by-one and skip failed ones
        await _initControllers();
      } else {
        _videoUrls = [];
        _videoIds = [];
      }
    } catch (e) {
      debugPrint('Load video error: $e');
    } finally {
      // FIX 2: setState AFTER controllers are fully ready so grid rebuilds
      if (mounted) setState(() => _isLoading = false);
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
      // FIX 2: wrap each controller init individually so one failure
      // doesn't skip the rest of the videos
      try {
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
      } catch (e) {
        debugPrint('Failed to init video controller for $url: $e');
        // Skip this video — do NOT add a broken controller to the list
      }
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

    // Step 1: quick duration check before upload
    final tempController = VideoPlayerController.file(File(file.path));
    try {
      await tempController.initialize();
      final durationInSeconds = tempController.value.duration.inSeconds;
      if (durationInSeconds > 60) {
        showCustomSnackBar(context, "Video must be under 1 minute");
        return;
      }
    } catch (_) {
      showCustomSnackBar(context, "Unable to read selected video");
      return;
    } finally {
      tempController.dispose();
    }

    // Step 2: size check
    final uploadSize = await File(file.path).length();
    if (uploadSize > _maxUploadBytes) {
      final currentMb = (uploadSize / (1024 * 1024)).toStringAsFixed(1);
      final maxMb = (_maxUploadBytes / (1024 * 1024)).toStringAsFixed(0);
      showCustomSnackBar(
        context,
        'Video is too large ($currentMb MB). Please keep it under $maxMb MB.',
      );
      return;
    }

    setState(() {
      _isUploading = true;
      _uploadMessage = 'Preparing video...';
      _uploadProgress = 0.05;
    });

    try {
      final token = await StorageUtil.getToken('artist');
      if (token == null || token.isEmpty) {
        throw Exception('Missing artist token');
      }

      final multipartFile =
          await http.MultipartFile.fromPath('video', file.path);
      final totalBytes = multipartFile.length;
      final uri =
          Uri.parse('${ApiConstants.baseUrl}${ApiConstants.add_videos}');

      final request = http.MultipartRequest('POST', uri)
        ..headers['Authorization'] = 'Token $token'
        ..files.add(multipartFile);

      // Wrap the send stream to track byte progress
      final streamedResponse = await _sendWithProgress(
        request,
        totalBytes,
        onProgress: (sent, total) {
          if (!mounted) return;
          setState(() {
            _uploadMessage = 'Uploading video...';
            _uploadProgress = 0.1 + (sent / total) * 0.85; // 10% → 95%
          });
        },
      );

      final responseBody = await streamedResponse.stream.bytesToString();
      debugPrint('Upload status: ${streamedResponse.statusCode}');
      debugPrint('Upload response: $responseBody');

      if (streamedResponse.statusCode == 200 ||
          streamedResponse.statusCode == 201) {
        if (!mounted) return;
        setState(() {
          _uploadProgress = 1.0;
          _uploadMessage = 'Upload complete';
        });
        showCustomSnackBar(context, "Video uploaded successfully");

        // FIX 2: small delay so the snackbar is visible, then reload
        await Future.delayed(const Duration(milliseconds: 500));
        await _loadVideos();
      } else if (streamedResponse.statusCode == 413) {
        throw Exception(
          'Upload blocked by server limit. Please ask backend to increase upload size.',
        );
      } else {
        throw Exception('Upload failed: $responseBody');
      }
    } catch (e) {
      debugPrint('Upload error: $e');
      if (!mounted) return;
      final message =
          e.toString().replaceFirst('Exception: ', '').trim().isEmpty
              ? 'Failed to upload video'
              : e.toString().replaceFirst('Exception: ', '').trim();
      showCustomSnackBar(context, message);
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
          _uploadProgress = 0;
          _uploadMessage = '';
        });
      }
    }
  }

  /// Sends a [MultipartRequest] and reports byte-level progress via [onProgress].
  Future<http.StreamedResponse> _sendWithProgress(
    http.MultipartRequest request,
    int totalBytes, {
    required void Function(int sent, int total) onProgress,
  }) async {
    final byteStream = request.finalize();
    int bytesSent = 0;

    final wrappedStream = byteStream.transform(
      StreamTransformer<List<int>, List<int>>.fromHandlers(
        handleData: (data, sink) {
          bytesSent += data.length;
          onProgress(bytesSent, totalBytes);
          sink.add(data);
        },
      ),
    );

    final streamedRequest = http.StreamedRequest(request.method, request.url)
      ..headers.addAll(request.headers)
      ..contentLength = request.contentLength;

    wrappedStream.listen(
      streamedRequest.sink.add,
      onDone: streamedRequest.sink.close,
      onError: streamedRequest.sink.addError,
      cancelOnError: true,
    );

    return await http.Client().send(streamedRequest);
  }

  /* ---------------- DELETE ---------------- */

  void _toggleSelect(int id) {
    setState(() {
      if (_selectedVideoIds.contains(id)) {
        _selectedVideoIds.remove(id);
      } else {
        _selectedVideoIds.add(id);
      }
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

    final token = await StorageUtil.getToken('artist');

    final uri = Uri.parse(
      '${ApiConstants.baseUrl}${ApiConstants.delete_video}',
    );

    // FIX 1: capture the IDs to delete BEFORE clearing the list
    final idsToDelete = List<int>.from(_selectedVideoIds);

    debugPrint('DELETE URL => $uri');
    debugPrint('VIDEO IDS => $idsToDelete');

    try {
      final response = await http.delete(
        uri,
        headers: {
          'Authorization': 'Token $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'video_ids': idsToDelete}),
      );

      debugPrint('Status Code: ${response.statusCode}');
      debugPrint('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        if (!mounted) return;

        // FIX 1: remove only the deleted videos from local lists
        // so UI is consistent even if _loadVideos() is slow
        final deletedIndices = _videoIds
            .asMap()
            .entries
            .where((e) => idsToDelete.contains(e.value))
            .map((e) => e.key)
            .toList()
          ..sort((a, b) => b.compareTo(a)); // reverse order to remove safely

        for (final idx in deletedIndices) {
          _chewieControllers[idx].dispose();
          _videoControllers[idx].dispose();
          _chewieControllers.removeAt(idx);
          _videoControllers.removeAt(idx);
          _videoUrls.removeAt(idx);
          _videoIds.removeAt(idx);
        }

        setState(() {
          _selectedVideoIds.clear();
          _isSelectionMode = false;
        });

        showCustomSnackBar(context, "Videos deleted successfully");

        // Reload in background to sync with server
        _loadVideos();
      } else {
        throw Exception(response.body);
      }
    } catch (e) {
      debugPrint('Delete error: $e');
      if (!mounted) return;
      showCustomSnackBar(context, 'Failed to delete videos');
    }
  }

  /* ---------------- UI ---------------- */

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromRGBO(208, 170, 43, 1),
        title: const Text(
          'My Videos',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        actions: _isSelectionMode
            ? [
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: _deleteSelected,
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    setState(() {
                      _isSelectionMode = false;
                      _selectedVideoIds.clear();
                    });
                  },
                ),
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
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              FittedBox(
                                fit: BoxFit.cover,
                                clipBehavior: Clip.hardEdge,
                                child: SizedBox(
                                  width: _videoControllers[i].value.size.width,
                                  height:
                                      _videoControllers[i].value.size.height,
                                  child: Chewie(
                                    controller: _chewieControllers[i],
                                  ),
                                ),
                              ),
                              const Center(
                                child: Icon(
                                  Icons.play_circle_fill,
                                  size: 60,
                                  color: Colors.white70,
                                ),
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

          // Upload overlay
          if (_isUploading)
            Positioned.fill(
              child: Container(
                color: Colors.black54,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.6,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: _uploadProgress,
                          color: const Color.fromRGBO(208, 170, 43, 1),
                          backgroundColor: Colors.white24,
                          minHeight: 8,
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
                    const SizedBox(height: 8),
                    Text(
                      '${(_uploadProgress * 100).toStringAsFixed(0)}%',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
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
        onPressed: _isUploading ? null : _pickVideo,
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
