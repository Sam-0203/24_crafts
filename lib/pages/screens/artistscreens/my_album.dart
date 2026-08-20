import 'package:cached_network_image/cached_network_image.dart';
import 'package:casting/service/apiservice/apiconstants.dart';
import 'package:casting/service/apiservice/apiservices_artist.dart';
import 'package:casting/model/artistmodel/get_album_data.dart';
import 'package:casting/utils/app_loadbar.dart';
import 'package:casting/utils/appdialog.dart';
import 'package:casting/utils/shimmer.dart';
import 'package:casting/utils/snackbar.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:photo_view/photo_view.dart';
import 'package:http/http.dart' as http;
import 'package:photo_view/photo_view_gallery.dart';

class MyAlbum extends StatefulWidget {
  const MyAlbum({Key? key}) : super(key: key);

  @override
  State<MyAlbum> createState() => _MyAlbumState();
}

class _MyAlbumState extends State<MyAlbum> {
  late Future<GetAlbumData?> futureData = Future.value(null);
  bool _isUploading = false;
  List<int> _selectedAlbumIds = []; // Track selected photo IDs
  bool _isSelectionMode = false; // Track if selection mode is active

  @override
  void initState() {
    super.initState();
    fetchAlbum();
  }

  void _showUploadOptions(BuildContext context) {
    showModalBottomSheet(
      backgroundColor: Colors.white,
      context: context,
      builder: (BuildContext context) {
        return SizedBox(
          height: 150,
          child: Column(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Camera'),
                onTap: () {
                  Navigator.pop(context);
                  _getImageFromCamera();
                },
              ),
              ListTile(
                leading: const Icon(Icons.image),
                title: const Text('Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  _getImageFromGallery();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // Future<void> _getImageFromCamera() async {
  //   try {
  //     final pickedFile = await ImagePicker().pickImage(
  //       source: ImageSource.camera,
  //       imageQuality: 70,
  //       maxWidth: 1280,
  //       maxHeight: 1280,
  //     );

  //     if (pickedFile != null) {
  //       setState(() => _isUploading = true);
  //       await uploadAlbum(pickedFile);
  //     }
  //   } catch (e) {
  //     showCustomSnackBar(context, 'Unable to capture image');
  //   } finally {
  //     setState(() => _isUploading = false);
  //   }
  // }

  Future<void> _getImageFromCamera() async {
    try {
      // final pickedFile = await ImagePicker().pickImage(
      //   source: ImageSource.camera,
      //   imageQuality: 70,
      //   maxWidth: 1280,
      //   maxHeight: 1280,
      // );

      final pickedFile = await ImagePicker().pickImage(
        source: ImageSource.camera,
      );

      if (pickedFile != null) {
        setState(() => _isUploading = true);

        await uploadAlbum(pickedFile);

        // ✅ only once
        if (!mounted) return;
        showCustomSnackBar(context, 'Image uploaded successfully');
      }
    } catch (e) {
      showCustomSnackBar(context, 'Unable to capture image');
    } finally {
      setState(() => _isUploading = false);
    }
  }

  Future<void> _getImageFromGallery() async {
    try {
      // final pickedFiles = await ImagePicker().pickMultiImage(
      //   imageQuality: 70,
      //   maxWidth: 1280,
      //   maxHeight: 1280,
      // );

      final pickedFiles = await ImagePicker().pickMultiImage();

      if (pickedFiles.isNotEmpty) {
        setState(() => _isUploading = true);

        for (var file in pickedFiles) {
          await uploadAlbum(file);
        }

        // ✅ SHOW ONLY ONCE HERE
        if (!mounted) return;
        showCustomSnackBar(context, 'Images uploaded successfully');
      }
    } catch (e) {
      showCustomSnackBar(context, 'Unable to pick images');
    } finally {
      setState(() => _isUploading = false);
    }
  }

  // Future<void> _getImageFromGallery() async {
  //   try {
  //     final pickedFiles = await ImagePicker().pickMultiImage(
  //       imageQuality: 70,
  //       maxWidth: 1280,
  //       maxHeight: 1280,
  //     );

  //     if (pickedFiles.isNotEmpty) {
  //       setState(() => _isUploading = true);

  //       // Loop through all selected images
  //       for (var file in pickedFiles) {
  //         await uploadAlbum(file);
  //       }
  //     }
  //   } catch (e) {
  //     showCustomSnackBar(context, 'Unable to pick images');
  //   } finally {
  //     setState(() => _isUploading = false);
  //   }
  // }

  // void _showPermissionDeniedDialog(BuildContext context, VoidCallback onRetry) {
  //   print("_showPermissionDeniedDialog called"); //Add this line
  //   showDialog(
  //     context: context,
  //     builder: (context) => AlertDialog(
  //       backgroundColor: Colors.white,
  //       title: const Text('Permission Needed'),
  //       content: const Text(
  //           'This app requires permission to access this feature. Please grant permission.'),
  //       actions: [
  //         TextButton(
  //           onPressed: () {
  //             Navigator.of(context).pop();
  //             onRetry();
  //             print("OK button in dialog pressed"); //Add this line
  //           },
  //           child: const Text('OK'),
  //         ),
  //         TextButton(
  //           onPressed: () {
  //             Navigator.of(context).pop();
  //             openAppSettings();
  //             print("Go to settings button in dialog pressed"); //Add this line
  //           },
  //           child: const Text('Go to Settings'),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  // void _showGoToAppSettingsDialog(BuildContext context) {
  //   showDialog(
  //     context: context,
  //     builder: (context) => AlertDialog(
  //       backgroundColor: Colors.white,
  //       title: const Text('Permission Required'),
  //       content: const Text(
  //           'Please grant the necessary permission in the app settings.'),
  //       actions: [
  //         TextButton(
  //           onPressed: () => Navigator.pop(context),
  //           child: const Text('Cancel'),
  //         ),
  //         TextButton(
  //           onPressed: () {
  //             Navigator.pop(context);
  //             openAppSettings();
  //           },
  //           child: const Text('Open Settings'),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Future<void> fetchAlbum() async {
    final artistToken = await StorageUtil.getToken('artist');
    if (artistToken == null || artistToken.isEmpty) {
      if (!mounted) return;
      setState(() => futureData = Future.value(null));
      showCustomSnackBar(context, 'Please login again to load album');
      return;
    }

    final apiService = ApiServicesArtist();
    final albumData = await apiService.getAlbum('Token $artistToken');
    if (!mounted) return;

    setState(() {
      futureData = Future.value(albumData);
    });
  }

  // Future<void> uploadAlbum(XFile file) async {
  //   final artistToken = await StorageUtil.getToken('artist');
  //   if (artistToken == null || artistToken.isEmpty) {
  //     showCustomSnackBar(context, 'Please login again to upload image');
  //     return;
  //   }

  //   final apiService = ApiServicesArtist();
  //   setState(() {
  //     _isUploading = true; // Set uploading state to true
  //   });
  //   try {
  //     await apiService.addAlbum('Token $artistToken', file.path);
  //     if (!mounted) return;
  //     showCustomSnackBar(context, 'Image uploaded successfully');
  //     await fetchAlbum(); // Refresh album after upload
  //   } catch (e) {
  //     if (!mounted) return;
  //     showCustomSnackBar(context, 'Failed to upload image');
  //   } finally {
  //     setState(() {
  //       _isUploading = false; // Reset uploading state
  //     });
  //   }
  // }

  Future<void> uploadAlbum(XFile file) async {
    final artistToken = await StorageUtil.getToken('artist');

    if (artistToken == null || artistToken.isEmpty) {
      return;
    }

    final apiService = ApiServicesArtist();

    try {
      await apiService.addAlbum('Token $artistToken', file.path);
      await fetchAlbum();
    } catch (e) {
      throw Exception('Upload failed');
    }
  }

  Future<void> deleteAlbum(List<int> albumIds) async {
    final artistToken = await StorageUtil.getToken('artist');

    if (albumIds.isEmpty) return;

    // Convert ids to query params
    final query = albumIds.map((e) => 'album_ids=$e').join('&');

    final uri = Uri.parse(
      '${ApiConstants.baseUrl}${ApiConstants.album_delete}?$query',
    );

    print("DELETE URL: $uri");

    try {
      final response = await http.delete(
        uri,
        headers: {
          'Authorization': 'Token $artistToken',
        },
      );

      print('Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 204) {
        print('Albums deleted successfully');
        await fetchAlbum();
      } else {
        throw Exception('Delete failed: ${response.body}');
      }
    } catch (e) {
      print('Error occurred: $e');
    }
  }

  void _showFullPhoto(
      BuildContext context, List<String> images, int initialIndex) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new),
              onPressed: () => Navigator.pop(context),
            ),
            backgroundColor: const Color.fromRGBO(208, 170, 43, 1),
          ),
          body: PhotoViewGallery.builder(
            itemCount: images.length,
            pageController: PageController(initialPage: initialIndex),
            builder: (context, index) {
              return PhotoViewGalleryPageOptions(
                imageProvider: NetworkImage(images[index]),
                minScale: PhotoViewComputedScale.contained,
                maxScale: PhotoViewComputedScale.covered * 2,
              );
            },
            loadingBuilder: (context, event) => const Center(
              child: CircularProgressIndicator(),
            ),
            backgroundDecoration: const BoxDecoration(color: Colors.black),
          ),
        ),
      ),
    );
  }

  void _onPhotoLongPress(int albumId) {
    setState(() {
      _isSelectionMode = true;
      _selectedAlbumIds.add(albumId); // Start selection with this photo
    });
  }

  void _onPhotoTap(int albumId) {
    setState(() {
      if (_selectedAlbumIds.contains(albumId)) {
        _selectedAlbumIds.remove(albumId); // Deselect if already selected
      } else {
        _selectedAlbumIds.add(albumId); // Select photo
      }
      // Check if any photos are selected to update selection mode
      _isSelectionMode = _selectedAlbumIds.isNotEmpty;
    });

    // void _onPhotoTap(int albumId) {
    //   setState(() {
    //     if (_selectedAlbumIds.contains(albumId)) {
    //       _selectedAlbumIds.remove(albumId); // Deselect if already selected
    //     } else {
    //       _selectedAlbumIds.add(albumId); // Select photo
    //     }
    //   });
  }

  void _cancelSelection() {
    setState(() {
      _isSelectionMode = false;
      _selectedAlbumIds.clear(); // Clear selection
    });
  }

  // Future<void> _confirmDeletion() async {
  //   if (_selectedAlbumIds.isEmpty) return;

  //   final shouldDelete = await showDialog(
  //     context: context,
  //     builder: (context) => AlertDialog(
  //       title: const Text('Delete Photos'),
  //       content:
  //           const Text('Are you sure you want to delete the selected photos?'),
  //       actions: [
  //         TextButton(
  //           onPressed: () => Navigator.of(context).pop(false),
  //           child: const Text('Cancel'),
  //         ),
  //         TextButton(
  //           onPressed: () => Navigator.of(context).pop(true),
  //           child: const Text('Delete', ),
  //         ),
  //       ],
  //     ),
  //   );

  //   if (shouldDelete == true) {
  //     await deleteAlbum(_selectedAlbumIds);
  //     _cancelSelection(); // Exit selection mode after deletion
  //   }
  // }

  Future<void> _confirmDeletion() async {
    if (_selectedAlbumIds.isEmpty) return;

    final confirmed = await AppDialog.confirm(
      context: context,
      title: 'Delete Photos',
      message: 'Are you sure you want to delete the selected photos?',
      confirmText: 'Delete',
      confirmColor: Colors.red,
      confirmTextColor: Colors.white,
      cancelText: 'Cancel',
    );

    if (confirmed == true) {
      await deleteAlbum(_selectedAlbumIds);
      _cancelSelection(); // Exit selection mode after deletion
    }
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
      body: Stack(
        children: [
          FutureBuilder<GetAlbumData?>(
            future: futureData,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: const AppLoadbar());
              } else if (snapshot.hasData) {
                final albumData = snapshot.data;
                if (albumData != null && albumData.data.isNotEmpty) {
                  // Display actual album items in the same layout as shimmer
                  return Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 5.0,
                        mainAxisSpacing: 5.0,
                      ),
                      itemCount: albumData.data.length,
                      itemBuilder: (context, index) {
                        final albumItem = albumData.data[index];
                        final imageUrl = albumItem.image;
                        final isSelected =
                            _selectedAlbumIds.contains(albumItem.id);

                        return GestureDetector(
                          onLongPress: () => _onPhotoLongPress(albumItem.id),
                          onTap: _isSelectionMode
                              ? () => _onPhotoTap(albumItem.id)
                              : () => _showFullPhoto(
                                    context,
                                    albumData.data.map((e) => e.image).toList(),
                                    index,
                                  ),
                          child: Stack(
                            children: [
                              Card(
                                elevation: 2,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: AspectRatio(
                                    aspectRatio: 1.0,
                                    child: CachedNetworkImage(
                                      imageUrl: imageUrl,
                                      fit: BoxFit.cover,
                                      placeholder: (context, url) =>
                                          ShimmerGridItem(), // Consistent shimmer while loading
                                      errorWidget: (context, url, error) =>
                                          const Icon(Icons.error),
                                    ),
                                  ),
                                ),
                              ),
                              if (isSelected)
                                Positioned(
                                  top: 0,
                                  right: 0,
                                  child: Icon(Icons.check_circle,
                                      color: Colors.blue),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  );
                } else {
                  // Show the "No images available" message only if not uploading
                  if (!_isUploading) {
                    return const Center(child: Text('No images available'));
                  } else {
                    return Container(); // Return an empty container if uploading
                  }
                }
              } else {
                return const Center(child: Text(''));
              }
            },
          ),
          if (_isUploading)
            const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(
                      height:
                          10), // Add some space between the indicator and the text
                  Text(
                    'Uploading, please wait...',
                    style: TextStyle(
                        fontSize: 14), // Adjust the text style as needed
                  ),
                ],
              ),
            ),
        ],
      ),
      floatingActionButton: !_isSelectionMode
          ? FloatingActionButton(
              onPressed: () {
                _showUploadOptions(context);
              },
              child: const Icon(Icons.add),
              backgroundColor: const Color.fromRGBO(208, 170, 43, 1),
            )
          : null,
    );
  }
}
