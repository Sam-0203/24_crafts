import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:casting/pages/apiservice/apiservices_artist.dart';
import 'package:casting/pages/apiservice/apiservices_categories.dart';
import 'package:casting/pages/artistscreens/home_screen.dart';
import 'package:casting/pages/model/intrest_category_data.dart';
import 'package:casting/pages/model/languages_data.dart';
import 'package:casting/utils/snackbar.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:casting/viewmodel/artist_view_model.dart';
import 'package:casting/widgets/tripplr_slider_post.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

class AddDetailsArtist extends StatefulWidget {
  const AddDetailsArtist({Key? key}) : super(key: key);

  @override
  State<AddDetailsArtist> createState() => _AddDetailsArtistState();
}

class _AddDetailsArtistState extends State<AddDetailsArtist> {
  final TextEditingController _fullnameController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _certificatesController = TextEditingController();
  final TextEditingController _referenceController = TextEditingController();
  int selectedIndex = -1;
  String selectedGender = '';
  bool _isSwitched = false;

  List<Intrests> intrestList = [];
  List<Language> languageList = [];
  List<String> selectedInterests = [];
  List<String> selectedLanguages = [];

  final ImagePicker _picker = ImagePicker();
  XFile? _selectedImage;

  static const List<String> genders = ['male', 'female', 'other'];
  static const List<String> imagePaths = [
    'assets/icons/male.svg',
    'assets/icons/female.svg',
    'assets/icons/other.svg',
  ];

  double _age = 0;
  double _height = 0;
  double _weight = 0;

  @override
  void initState() {
    super.initState();
    fetchList();
    _checkreg();
  }

  void _checkreg() async {
    final artistToken = await StorageUtil.getToken('artist');
    print(' artoke $artistToken');

    final profileData =
        await ApiServicesArtist().getProfile("Token $artistToken");

    print(profileData.isRegistered);

    if (profileData.isRegistered == true) {
      Navigator.push(
          context, MaterialPageRoute(builder: (context) => const HomeScreen()));
    }
  }

  // void _checkPermissionStatus() async {
  //   PermissionStatus cameraPermissionStatus = await Permission.camera.status;
  //   PermissionStatus storagePermissionStatus = await Permission.storage.status;

  //   if (cameraPermissionStatus.isGranted && storagePermissionStatus.isGranted) {
  //     _showImagePickerDialog();
  //   } else {
  //     _requestPermissions();
  //   }
  // }

  // void _requestPermissions() async {
  //   await Permission.camera.request();
  //   await Permission.storage.request();

  //   _checkPermissionStatus();
  // }

  // void _showImagePickerDialog() async {
  //   showModalBottomSheet(
  //     context: context,
  //     builder: (BuildContext context) {
  //       return SafeArea(
  //         child: Wrap(
  //           children: <Widget>[
  //             ListTile(
  //               leading: const Icon(Icons.photo_library),
  //               title: const Text('Gallery'),
  //               onTap: () async {
  //                 Navigator.of(context).pop();
  //                 final pickedFile =
  //                     await _picker.pickImage(source: ImageSource.gallery);
  //                 setState(() {
  //                   _selectedImage = pickedFile;
  //                 });
  //               },
  //             ),
  //             ListTile(
  //               leading: const Icon(Icons.photo_camera),
  //               title: const Text('Camera'),
  //               onTap: () async {
  //                 Navigator.of(context).pop();
  //                 final pickedFile =
  //                     await _picker.pickImage(source: ImageSource.camera);
  //                 setState(() {
  //                   _selectedImage = pickedFile;
  //                 });
  //               },
  //             ),
  //           ],
  //         ),
  //       );
  //     },
  //   );
  // }

  // void _checkPermissionStatus() async {
  //   PermissionStatus cameraPermissionStatus = await Permission.camera.status;
  //   PermissionStatus galleryPermissionStatus = await Permission.photos.status;

  //   if (cameraPermissionStatus.isGranted && galleryPermissionStatus.isGranted) {
  //     _showImagePickerDialog();
  //   } else {
  //     _requestPermissions();
  //   }
  // }

  // Future<void> _requestPermissions() async {
  //   final cameraStatus = await Permission.camera.request();
  //   final galleryStatus = await Permission.photos.request();

  //   if (cameraStatus.isPermanentlyDenied || galleryStatus.isPermanentlyDenied) {
  //     _showGoToAppSettingsDialog(context);
  //   } else if (cameraStatus.isDenied || galleryStatus.isDenied) {
  //     _showPermissionDeniedDialog(context, () => _requestPermissions());
  //   } else {
  //     _checkPermissionStatus();
  //   }
  // }

  // void _showImagePickerDialog() async {
  //   showModalBottomSheet(
  //     context: context,
  //     builder: (BuildContext context) {
  //       return SafeArea(
  //         child: Wrap(
  //           children: <Widget>[
  //             ListTile(
  //               leading: const Icon(Icons.photo_library),
  //               title: const Text('Gallery'),
  //               onTap: () async {
  //                 Navigator.of(context).pop();
  //                 _getImage(ImageSource.gallery); // Call _getImage for Gallery
  //               },
  //             ),
  //             ListTile(
  //               leading: const Icon(Icons.photo_camera),
  //               title: const Text('Camera'),
  //               onTap: () async {
  //                 Navigator.of(context).pop();
  //                 _getImage(ImageSource.camera);  // Call _getImage for Camera
  //               },
  //             ),
  //           ],
  //         ),
  //       );
  //     },
  //   );
  // }

  //  Future<void> _getImage(ImageSource source) async {
  //   PermissionStatus permissionStatus;

  //   if (source == ImageSource.camera) {
  //     permissionStatus = await Permission.camera.request();
  //   } else {
  //     permissionStatus = await Permission.photos.request();
  //   }

  //   if (permissionStatus.isGranted) {
  //     try {
  //       final pickedFile = await _picker.pickImage(source: source);
  //       if (pickedFile != null) {
  //         setState(() {
  //           _selectedImage = pickedFile;
  //         });
  //       }
  //     } catch (e) {
  //       print("Error picking image: $e");
  //     }
  //   } else if (permissionStatus.isPermanentlyDenied) {
  //     _showGoToAppSettingsDialog(context);
  //   } else {
  //     if(source == ImageSource.camera) {
  //             _showPermissionDeniedDialog(context, () => _getImage(ImageSource.camera));
  //           } else {
  //             _showPermissionDeniedDialog(context, () => _getImage(ImageSource.gallery));
  //           }

  //   }
  // }

  // // New function to show the rationale dialog
  // void _showRationaleDialog() {
  //   showDialog(
  //     context: context,
  //     builder: (context) => AlertDialog(
  //       title: const Text('Permissions Required'),
  //       content: const Text(
  //           'This app needs camera and gallery permissions to pick images.  We will ask for these now.'),
  //       actions: [
  //         TextButton(
  //           onPressed: () {
  //             Navigator.of(context).pop(); // Close the dialog
  //           },
  //           child: const Text('Cancel'),
  //         ),
  //         TextButton(
  //           onPressed: () {
  //             Navigator.of(context).pop(); // Close the dialog
  //             _checkPermissionStatus(); // Then check and request permissions
  //           },
  //           child: const Text('Proceed'),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  // // Custom dialog for permission denied
  // void _showPermissionDeniedDialog(BuildContext context, VoidCallback onRetry) {
  //   showDialog(
  //     context: context,
  //     builder: (context) => AlertDialog(
  //       title: const Text('Permission Needed'),
  //       content: const Text(
  //           'This app requires permission to access this feature. Please grant permission.'),
  //       actions: [
  //         TextButton(
  //           onPressed: () {
  //             Navigator.of(context).pop();
  //             onRetry();
  //           },
  //           child: const Text('OK'),
  //         ),
  //         TextButton(
  //           onPressed: () {
  //             Navigator.of(context).pop();
  //             openAppSettings();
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

  // Corrected Function
  // Future<void> _getImage(ImageSource source) async {
  //   PermissionStatus permissionStatus;

  //   if (source == ImageSource.camera) {
  //     permissionStatus = await Permission.camera.request();
  //   } else {
  //     permissionStatus = await Permission.photos.request();
  //   }

  //   if (permissionStatus.isGranted) {
  //     try {
  //       final pickedFile = await _picker.pickImage(source: source);
  //       if (pickedFile != null) {
  //         setState(() {
  //           _selectedImage = pickedFile;
  //         });
  //       }
  //     } catch (e) {
  //       print("Error picking image: $e");
  //     }
  //   } else if (permissionStatus.isPermanentlyDenied) {
  //     _showGoToAppSettingsDialog(context);
  //   } else {
  //     if (source == ImageSource.camera) {
  //       _showPermissionDeniedDialog(context, () => _getImage(ImageSource.camera));
  //     } else {
  //       _showPermissionDeniedDialog(context, () => _getImage(ImageSource.gallery));
  //     }
  //   }
  // }

// // Request camera and gallery permissions
// Future<void> _checkAndRequestPermissions(ImageSource source) async {
//   // Request camera permission and store the result
//   final cameraStatus = await Permission.camera.request();

//   // Request gallery permission and store the result
//   final photosStatus = await Permission.photos.request();
//     if (source == ImageSource.camera && cameraStatus.isDenied) {
//       print("Camera permission is denied");
//       _showPermissionDeniedDialog(context, () => _checkAndRequestPermissions(ImageSource.camera));

//     } else if (source == ImageSource.gallery && photosStatus.isDenied) {
//       print("Gallery permission is denied");
//        _showPermissionDeniedDialog(context, () => _checkAndRequestPermissions(ImageSource.gallery));

//     }
//     else{
//       _getImage(source);
//     }

// }

//   Future<void> _getImage(ImageSource source) async {
//     Permission permission = source == ImageSource.camera
//         ? Permission.camera
//         : Permission.photos;

//     final status = await permission.request(); // Request permission
//     if(status.isGranted) {
//       try {
//         final pickedFile = await _picker.pickImage(source: source);
//         if (pickedFile != null) {
//           setState(() {
//             _selectedImage = pickedFile;
//           });
//         }
//       } catch (e) {
//         print("Error picking image: $e");
//       }
//     }

//     else if (status.isPermanentlyDenied) {
//       print('the permission is denied');
//       _showGoToAppSettingsDialog(context);
//     } else {
//       print('permission is being denied');
//       _showPermissionDeniedDialog(context, () => _getImage(source));
//     }
//   }

//   void _showImagePickerDialog() async {
//     showModalBottomSheet(
//       context: context,
//       builder: (BuildContext context) {
//         return SafeArea(
//           child: Wrap(
//             children: <Widget>[
//               ListTile(
//                 leading: const Icon(Icons.photo_library),
//                 title: const Text('Gallery'),
//                 onTap: () async {
//                   Navigator.of(context).pop();
//                   _checkAndRequestPermissions(ImageSource.gallery);
//                   // _getImage(ImageSource.gallery); // Now calls getImage
//                 },
//               ),
//               ListTile(
//                 leading: const Icon(Icons.photo_camera),
//                 title: const Text('Camera'),
//                 onTap: () async {
//                   Navigator.of(context).pop();
//                   _checkAndRequestPermissions(ImageSource.camera);
//                   // _getImage(ImageSource.camera); // Now calls getImage
//                 },
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   // Custom dialog for permission denied
//   void _showPermissionDeniedDialog(BuildContext context, VoidCallback onRetry) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Permission Needed'),
//         backgroundColor: Colors.white,
//         content: const Text(
//             'This app requires permission to access this feature. Please grant permission.'),
//         actions: [
//           TextButton(
//             onPressed: () {
//               Navigator.of(context).pop();
//               onRetry();
//             },
//             child: const Text('OK'),
//           ),
//           TextButton(
//             onPressed: () {
//               Navigator.of(context).pop();
//               openAppSettings();
//             },
//             child: const Text('Go to Settings'),
//           ),
//         ],
//       ),
//     );
//   }

//   void _showGoToAppSettingsDialog(BuildContext context) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Permission Required'),
//         backgroundColor: Colors.white,
//         content: const Text(
//             'Please grant the necessary permission in the app settings.'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Cancel'),
//           ),
//           TextButton(
//             onPressed: () {
//               Navigator.pop(context);
//               openAppSettings();
//             },
//             child: const Text('Open Settings'),
//           ),
//         ],
//       ),
//     );
//   }

  // Request camera and gallery permissions
  // Future<void> _checkAndRequestPermissions(ImageSource source) async {
  //   Permission permission = source == ImageSource.camera ? Permission.camera : Permission.photos;

  //   final status = await permission.status;
  //   if (!status.isGranted) {
  //     final result = await permission.request();
  //     if (result.isDenied) {
  //       print("${source == ImageSource.camera ? 'Camera' : 'Gallery'} permission is denied");
  //       _showPermissionDeniedDialog(context, () => _checkAndRequestPermissions(source));
  //       return;
  //     } else if (result.isPermanentlyDenied) {
  //       print("${source == ImageSource.camera ? 'Camera' : 'Gallery'} permission is permanently denied");
  //       _showGoToAppSettingsDialog(context);
  //       return;
  //     }
  //   }

  //   _getImage(source);
  // }

  // Future<bool> isAndroid13OrAbove() async {
  //   return Platform.isAndroid &&
  //       (await Permission.photos.status.isGranted ||
  //           await Permission.videos.status.isGranted);
  // }

  // Future<void> _checkAndRequestPermissions(ImageSource source) async {
  //   Permission permission;

  //   if (source == ImageSource.camera) {
  //     permission = Permission.camera;
  //   } else {
  //     if (Platform.isAndroid) {
  //       if (await isAndroid13OrAbove()) {
  //         permission = Permission.photos; // READ_MEDIA_IMAGES
  //       } else {
  //         permission =
  //             Permission.storage; // READ_EXTERNAL_STORAGE for Android <13
  //       }
  //     } else {
  //       permission = Permission.photos; // iOS
  //     }
  //   }

  //   final status = await permission.status;
  //   if (!status.isGranted) {
  //     final result = await permission.request();
  //     if (result.isDenied) {
  //       print(
  //           "${source == ImageSource.camera ? 'Camera' : 'Gallery'} permission is denied");
  //       _showPermissionDeniedDialog(
  //           context, () => _checkAndRequestPermissions(source));
  //       return;
  //     } else if (result.isPermanentlyDenied) {
  //       print(
  //           "${source == ImageSource.camera ? 'Camera' : 'Gallery'} permission is permanently denied");
  //       _showGoToAppSettingsDialog(context);
  //       return;
  //     }
  //   }

  //   _getImage(source);
  // }

//   Future<void> _checkAndRequestPermissions(ImageSource source) async {
//   List<Permission> permissions = [];

//   if (source == ImageSource.camera) {
//     permissions.add(Permission.camera);
//   } else {
//     if (Platform.isAndroid) {
//       int sdkVersion = await getAndroidSdkVersion();

//       if (sdkVersion >= 34) { // Android 14+
//         permissions.addAll([Permission.photos, Permission.mediaLibrary]);
//       } else if (sdkVersion == 33) { // Android 13
//         permissions.add(Permission.photos);
//       } else { // Android 12 and below
//         permissions.add(Permission.storage);
//       }
//     } else {
//       permissions.add(Permission.photos); // iOS
//     }
//   }

//   final statuses = await permissions.request();

//   // Check if any permission was denied or permanently denied
//   if (statuses.values.any((status) => status.isDenied)) {
//     print("${source == ImageSource.camera ? 'Camera' : 'Gallery'} permission is denied");
//     _showPermissionDeniedDialog(context, () => _checkAndRequestPermissions(source));
//     return;
//   } else if (statuses.values.any((status) => status.isPermanentlyDenied)) {
//     print("${source == ImageSource.camera ? 'Camera' : 'Gallery'} permission is permanently denied");
//     _showGoToAppSettingsDialog(context);
//     return;
//   }

//   _getImage(source);
// }

// // Get the Android SDK version
// Future<int> getAndroidSdkVersion() async {
//   if (Platform.isAndroid) {
//     var androidInfo = await DeviceInfoPlugin().androidInfo;
//     return androidInfo.version.sdkInt;
//   }
//   return 0;
// }

// Future<void> _checkAndRequestPermissions(ImageSource source) async {
//   List<Permission> permissions = [];

//   if (source == ImageSource.camera) {
//     permissions.add(Permission.camera);
//   } else {
//     if (Platform.isAndroid) {
//       int sdkVersion = await getAndroidSdkVersion();

//       if (sdkVersion >= 34) { // Android 14+
//         permissions.addAll([Permission.photos, Permission.mediaLibrary]);
//       } else if (sdkVersion == 33) { // Android 13
//         permissions.add(Permission.photos);
//       } else { // Android 12 and below
//         permissions.add(Permission.storage);
//       }
//     } else {
//       permissions.add(Permission.photos); // iOS
//     }
//   }

//   // Request permissions
//   final statuses = await permissions.request();

//   // Log the status of permissions
//   for (var permission in permissions) {
//     print('${permission.toString()}: ${statuses[permission]}');
//   }

//   // Handle permission statuses
//   if (source == ImageSource.camera) {
//     if (statuses[Permission.camera]!.isDenied) {
//       _showPermissionDeniedDialog(context, () => _checkAndRequestPermissions(source));
//       return;
//     } else if (statuses[Permission.camera]!.isPermanentlyDenied) {
//       _showGoToAppSettingsDialog(context);
//       return;
//     }
//   } else {
//     if (Platform.isAndroid) {
//       if (statuses[Permission.photos]?.isDenied == true || statuses[Permission.storage]?.isDenied == true) {
//         _showPermissionDeniedDialog(context, () => _checkAndRequestPermissions(source));
//         return;
//       } else if (statuses[Permission.photos]?.isPermanentlyDenied == true || statuses[Permission.storage]?.isPermanentlyDenied == true) {
//         _showGoToAppSettingsDialog(context);
//         return;
//       }
//     }
//   }

//   // If all permissions are granted, proceed to get the image
//   _getImage(source);
// }

// Future<void> _checkAndRequestPermissions(ImageSource source) async {
//   List<Permission> permissions = [];

//   if (source == ImageSource.camera) {
//     permissions.add(Permission.camera);
//   } else { // ImageSource.gallery
//     if (Platform.isAndroid) {
//       int sdkVersion = await getAndroidSdkVersion();

//       if (sdkVersion >= 34) { // Android 14+
//         permissions.addAll([Permission.photos, Permission.mediaLibrary]);
//       } else if (sdkVersion == 33) { // Android 13
//         permissions.add(Permission.photos);
//       } else { // Android 12 and below
//         permissions.addAll([Permission.photos, Permission.storage]);
//       }
//     } else {
//       permissions.add(Permission.photos); // iOS
//     }
//   }

//   // Request permissions
//   final statuses = await permissions.request();

//   // Log the status of permissions
//   for (var permission in permissions) {
//     print('${permission.toString()}: ${statuses[permission]}');
//   }

//   // Handle permission statuses
//   if (source == ImageSource.camera) {
//     if (statuses[Permission.camera]?.isDenied == true) {
//       _showPermissionDeniedDialog(context, () => _checkAndRequestPermissions(source));
//       return;
//     } else if (statuses[Permission.camera]?.isPermanentlyDenied == true) {
//       _showGoToAppSettingsDialog(context);
//       return;
//     }
//   } else { // Gallery permissions handling
//     if (Platform.isAndroid) {
//       if (statuses[Permission.photos]?.isDenied == true || statuses[Permission.storage]?.isDenied == true) {
//         _showPermissionDeniedDialog(context, () => _checkAndRequestPermissions(source));
//         return;
//       } else if (statuses[Permission.photos]?.isPermanentlyDenied == true || statuses[Permission.storage]?.isPermanentlyDenied == true) {
//         _showGoToAppSettingsDialog(context);
//         return;
//       }
//     }
//   }

//   // If all permissions are granted, proceed to get the image
//   _getImage(source);
// }

// // Get the Android SDK version
// Future<int> getAndroidSdkVersion() async {
//   if (Platform.isAndroid) {
//     var androidInfo = await DeviceInfoPlugin().androidInfo;
//     return androidInfo.version.sdkInt;
//   }
//   return 0;
// }

// //  / Function to get the image from the selected source
//   Future<void> _getImage(ImageSource source) async {
//     Permission permission =
//         source == ImageSource.camera ? Permission.camera : Permission.photos;

//     final status = await permission.request();
//     if (status.isGranted) {
//       try {
//         final pickedFile = await _picker.pickImage(source: source);
//         if (pickedFile != null) {
//           setState(() {
//             _selectedImage = pickedFile;
//           });
//         }
//       } catch (e) {
//         print("Error picking image: $e");
//       }
//     } else if (status.isDenied) {
//       _showPermissionDeniedDialog(context, () => _getImage(source));
//     } else if (status.isPermanentlyDenied) {
//       _showGoToAppSettingsDialog(context);
//     }
//   }

//   void _showImagePickerDialog() {
//     showModalBottomSheet(
//       context: context,
//       builder: (BuildContext context) {
//         return SafeArea(
//           child: Wrap(
//             children: <Widget>[
//               ListTile(
//                 leading: const Icon(Icons.photo_library),
//                 title: const Text('Gallery'),
//                 onTap: () async {
//                   Navigator.of(context).pop();
//                   await _checkAndRequestPermissions(ImageSource.gallery);
//                 },
//               ),
//               ListTile(
//                 leading: const Icon(Icons.photo_camera),
//                 title: const Text('Camera'),
//                 onTap: () async {
//                   Navigator.of(context).pop();
//                   await _checkAndRequestPermissions(ImageSource.camera);
//                 },
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   void _showPermissionDeniedDialog(BuildContext context, VoidCallback onRetry) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Permission Needed'),
//         content: const Text(
//             'This app requires permission to access this feature. Please grant permission.'),
//         actions: [
//           TextButton(
//             onPressed: () {
//               Navigator.of(context).pop();
//               onRetry();
//             },
//             child: const Text('OK'),
//           ),
//           TextButton(
//             onPressed: () {
//               Navigator.of(context).pop();
//               openAppSettings();
//             },
//             child: const Text('Go to Settings'),
//           ),
//         ],
//       ),
//     );
//   }

//   void _showGoToAppSettingsDialog(BuildContext context) {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: const Text('Permission Required'),
//         content: const Text(
//             'Please grant the necessary permission in the app settings.'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: const Text('Cancel'),
//           ),
//           TextButton(
//             onPressed: () {
//               Navigator.pop(context);
//               openAppSettings();
//             },
//             child: const Text('Open Settings'),
//           ),
//         ],
//       ),
//     );
//   }
  
