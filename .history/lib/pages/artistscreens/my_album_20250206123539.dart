import 'package:cached_network_image/cached_network_image.dart';
import 'package:casting/pages/apiservice/apiconstants.dart';
import 'package:casting/pages/apiservice/apiservices_artist.dart';
import 'package:casting/pages/model/artistmodel/get_album_data.dart';
import 'package:casting/utils/shimmer.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:photo_view/photo_view.dart';
import 'package:http/http.dart' as http;

class MyAlbum extends StatefulWidget {
  const MyAlbum({Key? key}) : super(key: key);

  @override
  State<MyAlbum> createState() => _MyAlbumState();
}

class _MyAlbumState extends State<MyAlbum> {
  late Future<GetAlbumData?> futureData = Future.value(null);
  bool _isLoading = false; // Track if upload is in progress
  bool _isUploading = false;
  List<int> _selectedAlbumIds = []; // Track selected photo IDs
  bool _isSelectionMode = false; // Track if selection mode is active
   XFile? _image;

  @override
  void initState() {
    super.initState();
    fetchAlbum();
  }

  

  // void _showUploadOptions(BuildContext context) {
  //   showModalBottomSheet(
  //     context: context,
  //     builder: (BuildContext context) {
  //       return Container(
  //         height: 150,
  //         child: Column(
  //           children: <Widget>[
  //             ListTile(
  //               leading: const Icon(Icons.camera_alt),
  //               title: const Text('Camera'),
  //               onTap: () {
  //                 Navigator.pop(context);
  //                 _getImageFromCamera();
  //               },
  //             ),
  //             ListTile(
  //               leading: const Icon(Icons.browse_gallery),
  //               title: const Text('Gallery'),
  //               onTap: () {
  //                 Navigator.pop(context);
  //                 _getImageFromGallery();
  //               },
  //             ),
  //           ],
  //         ),
  //       );
  //     },
  //   );
  // }

  //  Future<void> _getImageFromCamera() async {
  //   final status = await Permission.camera.request();
    
  //   if (status.isGranted) {
  //     // If permission is granted, proceed to access the camera
  //     try {
  //       print('Attempting to pick an image from the camera...');
  //       final pickedFile = await ImagePicker().pickImage(source: ImageSource.camera);
  //       if (pickedFile != null) {
  //         print('Image picked: ${pickedFile.path}');
  //         setState(() {
  //           _isUploading = true; // Start uploading
  //         });
  //         await uploadAlbum(pickedFile); // Your upload logic here
  //         print('Upload completed.');
  //       } else {
  //         print('No image selected.');
  //       }
  //     } catch (e, stackTrace) {
  //       print('Error while accessing camera: $e');
  //       print('Stack Trace: $stackTrace');
  //       setState(() {
  //         _isUploading = false; // Stop uploading in case of error
  //       });
  //     }
  //   } else if (status.isDenied) {
  //     // Show a dialog if permission is denied
  //     _showPermissionDeniedDialog();
  //   } else if (status.isPermanentlyDenied) {
  //     // Open app settings if permission is permanently denied
  //     openAppSettings();
  //   }
  // }

  // void _showPermissionDeniedDialog() {
  //   showDialog(
  //     context: context,
  //     builder: (context) => AlertDialog(
  //       title: const Text('Camera Permission Needed'),
  //       content: const Text('This app requires camera access to take photos.'),
  //       actions: [
  //         TextButton(
  //           onPressed: () {
  //             Navigator.of(context).pop();
  //             // Optionally, re-request permission
  //             _getImageFromCamera();
  //           },
  //           child: const Text('OK'),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  // Future<void> requestCameraPermission() async {
  //   final status = await Permission.camera.request();
  //   if (status.isDenied) {
  //     // Show a dialog explaining why the permission is necessary
  //     showDialog(
  //       context: context,
  //       builder: (context) => AlertDialog(
  //         title: const Text('Camera Permission Needed'),
  //         content:
  //             const Text('This app requires camera access to take photos.'),
  //         actions: [
  //           TextButton(
  //             onPressed: () => Navigator.of(context).pop(),
  //             child: const Text('OK'),
  //           ),
  //         ],
  //       ),
  //     );
  //   } else if (status.isPermanentlyDenied) {
  //     // Open app settings if permission is permanently denied
  //     openAppSettings();
  //   }
  // }

  // Future<void> _getImageFromCamera() async {
  //   await requestCameraPermission();
  //   try {
  //     print('Attempting to pick an image from the camera...');
  //     final pickedFile =
  //         await ImagePicker().pickImage(source: ImageSource.camera);
  //     if (pickedFile != null) {
  //       print('Image picked: ${pickedFile.path}');
  //       setState(() {
  //         _isUploading = true; // Start uploading
  //       });
  //       await uploadAlbum(pickedFile);
  //       print('Upload completed.');
  //     } else {
  //       print('No image selected.');
  //     }
  //   } catch (e, stackTrace) {
  //     print('Error while accessing camera: $e');
  //     print('Stack Trace: $stackTrace');
  //     setState(() {
  //       _isUploading = false; // Stop uploading in case of error
  //     });
  //   }
  // }

  // Future<void> _getImageFromCamera() async {
  //   final pickedFile =
  //       await ImagePicker().pickImage(source: ImageSource.camera);
  //   if (pickedFile != null) {
  //     await uploadAlbum(pickedFile);
  //   }
  // }

  // Future<void> _getImageFromGallery() async {
  //   final pickedFile =
  //       await ImagePicker().pickImage(source: ImageSource.gallery);
  //   if (pickedFile != null) {
  //     await uploadAlbum(pickedFile);
  //   }
  // }
  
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
                leading: const Icon(Icons.browse_gallery),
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

  Future<void> _getImageFromCamera() async {
    final status = await Permission.camera.request();

    if (status.isGranted) {
      try {
        print('Attempting to pick an image from the camera...');
        final pickedFile = await ImagePicker().pickImage(source: ImageSource.camera);
        if (pickedFile != null) {
          print('Image picked: ${pickedFile.path}');
          setState(() {
            _image = pickedFile;
            _isUploading = true;
          });
          await uploadAlbum(pickedFile);
          print('Upload completed.');
          setState(() {
            _isUploading = false;
          });
        } else {
          print('No image selected.');
          setState(() {
            _isUploading = false;
          });
        }
      } catch (e, stackTrace) {
        print('Error while accessing camera: $e');
        print('Stack Trace: $stackTrace');
        setState(() {
          _isUploading = false;
        });
      }
    } else if (status.isDenied) {
      //Show dialog with option to retry
      _showPermissionDeniedDialog(context, () => _getImageFromCamera());
    } else if (status.isPermanentlyDenied) {
      _showGoToAppSettingsDialog(context);
    }
  }

  

  Future<void> _getImageFromGallery() async {
  print("_getImageFromGallery called");  // Debugging

  final status = await Permission.photos.request(); // or Permission.storage
  print("Permission status after request: $status"); // Debugging

  if (status.isGranted) {
    print("Permission granted"); // Debugging
    try {
      final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        setState(() {
          _image = pickedFile;
          _isUploading = true;
        });
        await uploadAlbum(pickedFile);
        setState(() {
          _isUploading = false;
        });
      } else {
        setState(() {
          _isUploading = false;
        });
      }
    } catch (e) {
      print("Error picking image: $e");
      setState(() {
        _isUploading = false;
      });
    }
  } else if (status.isDenied) {
    print("Permission denied"); // Debugging
    _showPermissionDeniedDialog(context, () => _getImageFromGallery());
  } else if (status.isPermanentlyDenied) {
    print("Permission permanently denied"); // Debugging
    _showGoToAppSettingsDialog(context);
  }
}

void _showPermissionDeniedDialog(BuildContext context, VoidCallback onRetry) {
  print("_showPermissionDeniedDialog called"); //Add this line
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: Colors.white,
      title: const Text('Permission Needed'),
      content: const Text('This app requires permission to access this feature. Please grant permission.'),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
            onRetry();
            print("OK button in dialog pressed"); //Add this line
          },
          child: const Text('OK'),
        ),
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
            openAppSettings();
            print("Go to settings button in dialog pressed"); //Add this line
          },
          child: const Text('Go to Settings'),
        ),
      ],
    ),
  );
}

  void _showGoToAppSettingsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('Permission Required'),
        content: const Text('Please grant the necessary permission in the app settings.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }


  Future<void> fetchAlbum() async {
    final artistToken = await StorageUtil.getToken('artist');
    final apiService = ApiServicesArtist();
    final albumData = await apiService.getAlbum('Token $artistToken');
    print('Album data fetched: ${albumData!.data.length} items');
    setState(() {
      futureData = Future.value(albumData);
    });
  }

  Future<void> uploadAlbum(XFile file) async {
    final artistToken = await StorageUtil.getToken('artist');
    final apiService = ApiServicesArtist();
    setState(() {
      _isUploading = true; // Set uploading state to true
    });
    try {
      await apiService.addAlbum('Token $artistToken', file.path);
      print('Image uploaded successfully');
      await fetchAlbum(); // Refresh album after upload
    } catch (e) {
      print('Error uploading image: $e');
    } finally {
      setState(() {
        _isUploading = false; // Reset uploading state
      });
    }
  }

  // Future<void> uploadAlbum(XFile file) async {
  //   final artistToken = await StorageUtil.getToken('artist');
  //   final apiService = ApiServicesArtist();
  //   setState(() {
  //     _isLoading = true;
  //   });
  //   try {
  //     await apiService.addAlbum('Token $artistToken', file.path);
  //     print('Image uploaded successfully');
  //     await fetchAlbum();
  //   } catch (e) {
  //     print('Error uploading image: $e');
  //   } finally {
  //     setState(() {
  //       _isLoading = false;
  //     });
  //   }
  // }

  Future<void> deleteAlbum(List<int> albumIds) async {
    final artistToken = await StorageUtil.getToken('artist');

    try {
      for (int albumId in albumIds) {
        final url = Uri.parse(
            '${ApiConstants.baseUrl}${ApiConstants.album_delete}$albumId/');

        // Print the full URL for debugging
        print('Deleting album with URL: $url');

        // Ensure token is valid and correctly formatted
        final headers = {
          'Authorization': 'Token $artistToken',
        };
        print('Request headers: $headers'); // Print the headers for debugging

        // Send DELETE request as per the Postman working request
        final response = await http.delete(
          url,
          headers: headers,
        );

        // Print the full response from the API
        print('API Response for Album ID $albumId: ${response.body}');

        if (response.statusCode == 200) {
          print('Album ID $albumId deleted successfully');
        } else {
          print(
              'Failed to delete album ID $albumId. Status code: ${response.statusCode}');
          print('API Response Body: ${response.body}');
        }
      }

      // After deleting, refresh the album data
      await fetchAlbum();
    } catch (e) {
      print('Error occurred: $e');
    }
  }

  void _showFullPhoto(BuildContext context, String imageUrl) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          appBar: AppBar(
            backgroundColor: const Color.fromRGBO(208, 170, 43, 1),
          ),
          body: Center(
            child: PhotoView(
              imageProvider: CachedNetworkImageProvider(imageUrl),
              loadingBuilder: (context, event) => const Center(
                child: CircularProgressIndicator(),
              ),
              backgroundDecoration: const BoxDecoration(color: Colors.black),
            ),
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

  Future<void> _confirmDeletion() async {
    if (_selectedAlbumIds.isEmpty) return;

    final shouldDelete = await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Photos'),
        content:
            const Text('Are you sure you want to delete the selected photos?'),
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
      await deleteAlbum(_selectedAlbumIds);
      _cancelSelection(); // Exit selection mode after deletion
    }
  }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('My Album'),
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
//       body: Stack(
//         children: [
//           FutureBuilder<GetAlbumData?>(
//             future: futureData,
//             builder: (context, snapshot) {
//               if (snapshot.connectionState == ConnectionState.waiting) {
//                 // Display shimmer effect while loading
//                 return Padding(
//                   padding: const EdgeInsets.all(10.0),
//                   child: GridView.builder(
//                     gridDelegate:
//                         const SliverGridDelegateWithFixedCrossAxisCount(
//                       crossAxisCount: 3,
//                       crossAxisSpacing: 5.0,
//                       mainAxisSpacing: 5.0,
//                     ),
//                     itemCount: 9, // Show 9 shimmer items while loading
//                     itemBuilder: (context, index) {
//                       return ShimmerGridItem(); // Shimmer item placeholder
//                     },
//                   ),
//                 );
//               } else if (snapshot.hasError) {
//                 return Center(child: Text('Error: ${snapshot.error}'));
//               } else if (snapshot.hasData) {
//                 final albumData = snapshot.data;
//                 if (albumData != null && albumData.data.isNotEmpty) {
//                   // Display actual album items in the same layout as shimmer
//                   return Padding(
//                     padding: const EdgeInsets.all(10.0),
//                     child: GridView.builder(
//                       gridDelegate:
//                           const SliverGridDelegateWithFixedCrossAxisCount(
//                         crossAxisCount: 3,
//                         crossAxisSpacing: 5.0,
//                         mainAxisSpacing: 5.0,
//                       ),
//                       itemCount: albumData.data.length,
//                       itemBuilder: (context, index) {
//                         final albumItem = albumData.data[index];
//                         final imageUrl = albumItem.image;
//                         final isSelected =
//                             _selectedAlbumIds.contains(albumItem.id);

//                         return GestureDetector(
//                           onLongPress: () => _onPhotoLongPress(albumItem.id),
//                           onTap: _isSelectionMode
//                               ? () => _onPhotoTap(albumItem.id)
//                               : () => _showFullPhoto(context, imageUrl),
//                           child: Stack(
//                             children: [
//                               Card(
//                                 elevation: 2,
//                                 shape: RoundedRectangleBorder(
//                                   borderRadius: BorderRadius.circular(10),
//                                 ),
//                                 child: ClipRRect(
//                                   borderRadius: BorderRadius.circular(10),
//                                   child: AspectRatio(
//                                     aspectRatio:
//                                         1.0, // Keep a square aspect ratio
//                                     child: CachedNetworkImage(
//                                       imageUrl: imageUrl,
//                                       fit: BoxFit.cover,
//                                       placeholder: (context, url) =>
//                                           ShimmerGridItem(), // Consistent shimmer while loading
//                                       errorWidget: (context, url, error) =>
//                                           const Icon(Icons.error),
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                               if (isSelected)
//                                 Positioned(
//                                   top: 0,
//                                   right: 0,
//                                   child: Icon(Icons.check_circle,
//                                       color: Colors.blue),
//                                 ),
//                             ],
//                           ),
//                         );
//                       },
//                     ),
//                   );
//                 } else {
//                   return const Center(child: Text('No images available'));
//                 }
//               } else {
//                 return const Center(child: Text(''));
//               }
//             },
//           ),
//           if (_isLoading)
//             const Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   CircularProgressIndicator(),
//                   SizedBox(
//                       height:
//                           10), // Add some space between the indicator and the text
//                   Text(
//                     'Uploading  please wait...',
//                     style: TextStyle(
//                         fontSize: 16), // Adjust the text style as needed
//                   ),
//                 ],
//               ),
//             ),
//         ],
//       ),
//       floatingActionButton: !_isSelectionMode
//           ? FloatingActionButton(
//               onPressed: () {
//                 _showUploadOptions(context);
//               },
//               child: const Icon(Icons.add),
//               backgroundColor: Colors.amber,
//             )
//           : null,
//     );
//   }
// }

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
                return Center(
                  child: Image.asset(
                    '', // Your GIF path
                    width: 100, // Adjust size as needed
                    height: 100,
                  ),
                );

                // Display shimmer effect while loading
                // return Padding(
                //   padding: const EdgeInsets.all(10.0),
                //   child: GridView.builder(
                //     gridDelegate:
                //         const SliverGridDelegateWithFixedCrossAxisCount(
                //       crossAxisCount: 3,
                //       crossAxisSpacing: 5.0,
                //       mainAxisSpacing: 5.0,
                //     ),
                //     itemCount: 9, // Show 9 shimmer items while loading
                //     itemBuilder: (context, index) {
                //       return ShimmerGridItem(); // Shimmer item placeholder
                //     },
                //   ),
                // );
              } else if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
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
                              : () => _showFullPhoto(context, imageUrl),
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
