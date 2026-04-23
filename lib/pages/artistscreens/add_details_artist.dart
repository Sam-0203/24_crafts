import 'dart:io';

import 'package:casting/pages/apiservice/apiservices_artist.dart';
import 'package:casting/pages/apiservice/apiservices_categories.dart';
import 'package:casting/pages/artistscreens/home_screen.dart';
import 'package:casting/pages/model/intrest_category_data.dart';
import 'package:casting/pages/model/languages_data.dart';
import 'package:casting/pages/organization/edit_atributes_org.dart';
import 'package:casting/utils/snackbar.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:casting/viewmodel/artist_view_model.dart';
import 'package:casting/widgets/tripplr_slider_post.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:keyboard_actions/keyboard_actions.dart';
import 'package:permission_handler/permission_handler.dart';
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
  bool _hasShownInfoDialog = false;

  List<Intrests> intrestList = [];
  List<Language> languageList = [];
  List<String> selectedInterests = [];
  List<String> selectedLanguages = [];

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
  late final FocusNode _mobileFocus;

  @override
  void initState() {
    super.initState();
    _mobileFocus = FocusNode();
    fetchList();
    _checkreg();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_hasShownInfoDialog) {
        _showMandatoryInfoDialog();
        _hasShownInfoDialog = true;
      }
    });
  }

  @override
  void dispose() {
    _mobileFocus.dispose();
    _fullnameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _bioController.dispose();
    _locationController.dispose();
    _certificatesController.dispose();
    _referenceController.dispose();
    super.dispose();
  }

  void _showMandatoryInfoDialog() {
    showDialog(
      context: context,
      barrierDismissible: false, // 👈 user must read
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Why we need your details',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          content: const Text(
            'To maintain a genuine and high-quality platform, all profile fields are mandatory.\n\n'
            'We collect basic information to:\n'
            '• Create a complete and trustworthy profile\n'
            '• Eliminate incomplete or unnecessary profiles\n'
            '• Improve transparency and user experience\n\n'
            'Your information is used only within this application and is accessed solely for '
            'profile verification and platform operations.\n\n'
            'We follow strict security practices to protect your data and do not share it with third parties.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('I Understand'),
            ),
          ],
        );
      },
    );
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

  // Future<void> _checkAndRequestPermissions(ImageSource source) async {
  //   // ✅ iOS FIX: Let ImagePicker handle permissions
  //   // if (Platform.isIOS) {
  //   //   _getImage(source);
  //   //   return;
  //   // }

  //   // -------- ANDROID ONLY BELOW --------

  //   List<Permission> permissions = [];
  //   int sdkVersion = await getAndroidSdkVersion();

  //   if (source == ImageSource.camera) {
  //     permissions.add(Permission.camera);
  //   } else {
  //     if (sdkVersion >= 33) {
  //       permissions.add(Permission.photos);
  //     } else {
  //       permissions.add(Permission.storage);
  //     }
  //   }

  //   final statuses = await permissions.request();

  //   if (source == ImageSource.camera) {
  //     final status = statuses[Permission.camera];

  //     if (status == null) return;

  //     if (status.isPermanentlyDenied) {
  //       _showGoToAppSettingsDialog(context);
  //       return;
  //     }

  //     if (!status.isGranted) {
  //       return;
  //     }
  //   }

  //   _getImage(source);
  // }

// Future<void> _checkAndRequestPermissions(ImageSource source) async {
//   List<Permission> permissions = [
//     source == ImageSource.camera ? Permission.camera : Permission.photos
//   ];

//   final status = await permissions.first.request();

//   if (!status.isGranted && !status.isLimited) {
//     // Permission denied, show settings dialog
//     _showGoToAppSettingsDialog(context);
//     return;
//   }

//   // Permission granted → open camera/gallery
//   _pickImage(source);
// }

// Get the Android SDK version
  Future<int> getAndroidSdkVersion() async {
    if (Platform.isAndroid) {
      var androidInfo = await DeviceInfoPlugin().androidInfo;
      return androidInfo.version.sdkInt;
    }
    return 0;
  }
//   Future<void> _pickImage(ImageSource source) async {
//   if (Platform.isIOS) {
//     try {
//       final pickedFile = await ImagePicker().pickImage(
//         source: source,
//         imageQuality: 60,
//         maxWidth: 1080,
//         maxHeight: 1080,
//       );
//       if (pickedFile != null) {
//         final processedImage = await HeicImageHandler.handleHeicImage(pickedFile);
//         setState(() {
//           _selectedImage = processedImage;
//         });
//       }
//     } on PlatformException catch (e) {
//       if (e.code == 'photo_access_denied' || e.code == 'camera_access_denied') {
//         _showGoToAppSettingsDialog(context);
//       }
//     }
//     return;
//   }

//   // Android flow remains the same
//   Permission permission =
//       source == ImageSource.camera ? Permission.camera : Permission.photos;

//   PermissionStatus status = await permission.status;
//   if (status.isDenied) status = await permission.request();

//   if (status.isGranted || status.isLimited) {
//     final pickedFile = await ImagePicker().pickImage(
//       source: source,
//       imageQuality: 60,
//       maxWidth: 1080,
//       maxHeight: 1080,
//     );
//     if (pickedFile != null) {
//       final processedImage = await HeicImageHandler.handleHeicImage(pickedFile);
//       setState(() {
//         _selectedImage = processedImage;
//       });
//     }
//   } else if (status.isPermanentlyDenied) {
//     _showGoToAppSettingsDialog(context);
//   } else {
//     _showPermissionDeniedDialog(context, () => _pickImage(source));
//   }
// }

  Future<void> _pickImage(ImageSource source) async {
    if (Platform.isIOS) {
      // On iOS, ImagePicker handles permissions internally
      try {
        final pickedFile = await ImagePicker().pickImage(
          source: source,
          imageQuality: 60,
          maxWidth: 1080,
          maxHeight: 1080,
        );

        if (pickedFile != null) {
          final processedImage =
              await HeicImageHandler.handleHeicImage(pickedFile);
          setState(() {
            _selectedImage = processedImage;
          });
        }
      } on PlatformException catch (e) {
        if (e.code == 'photo_access_denied' ||
            e.code == 'camera_access_denied') {
          _showGoToAppSettingsDialog(context);
        }
      }
      return;
    }

    // Android / camera on both platforms
    Permission permission =
        source == ImageSource.camera ? Permission.camera : Permission.photos;

    PermissionStatus status = await permission.status;

    if (status.isDenied) {
      status = await permission.request();
    }

    if (status.isGranted || status.isLimited) {
      final pickedFile = await ImagePicker().pickImage(
        source: source,
        imageQuality: 60,
        maxWidth: 1080,
        maxHeight: 1080,
      );

      if (pickedFile != null) {
        final processedImage =
            await HeicImageHandler.handleHeicImage(pickedFile);
        setState(() {
          _selectedImage = processedImage;
        });
      }
    } else if (status.isPermanentlyDenied) {
      _showGoToAppSettingsDialog(context);
    } else {
      _showPermissionDeniedDialog(context, () => _pickImage(source));
    }
  }

  void _showPermissionDeniedDialog(BuildContext context, VoidCallback onRetry) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Permission Needed'),
        content: const Text(
            'This app requires permission to access this feature. Please grant permission.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              onRetry();
            },
            child: const Text('Retry'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              openAppSettings(); // Opens the system settings
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  void _showGoToAppSettingsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Permission Required'),
        content: const Text(
          'Camera or Gallery access is denied. Please enable it from Settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              openAppSettings();
              Navigator.pop(context);
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  // Future<void> _getImage(ImageSource source) async {

  //   try {
  //     // final pickedFile = await ImagePicker().pickImage(
  //     //   source: source,
  //     //   imageQuality: 80,
  //     // );

  //     final pickedFile = await ImagePicker().pickImage(
  //       source: source,
  //       imageQuality: 60, // compress
  //       maxWidth: 1080, // resize
  //       maxHeight: 1080,
  //     );

  //     // if (pickedFile != null) {
  //     //   setState(() {
  //     //     _selectedImage = pickedFile;
  //     //   });
  //     // }
  //     if (pickedFile != null) {
  //       final processedImage =
  //           await HeicImageHandler.handleHeicImage(pickedFile);

  //       setState(() {
  //         _selectedImage = processedImage;
  //       });
  //     }
  //   } on PlatformException catch (e) {
  //     if (e.code == 'camera_access_denied' || e.code == 'photo_access_denied') {
  //       _showGoToAppSettingsDialog(context);
  //     }
  //   } catch (e) {
  //     print('Error picking image: $e');
  //   }
  // }

//   Future<void> _pickImage(ImageSource source) async {
//   Permission permission =
//       source == ImageSource.camera ? Permission.camera : Permission.photos;

//   PermissionStatus status = await permission.status;

//   if (status.isDenied) {
//     // Ask permission
//     status = await permission.request();
//   }

//   if (status.isGranted || status.isLimited) {
//     // Permission OK → open picker
//     final pickedFile = await ImagePicker().pickImage(
//       source: source,
//       imageQuality: 60,
//       maxWidth: 1080,
//       maxHeight: 1080,
//     );

//     if (pickedFile != null) {
//       final processedImage =
//           await HeicImageHandler.handleHeicImage(pickedFile);

//       setState(() {
//         _selectedImage = processedImage;
//       });
//     }
//   } else if (status.isPermanentlyDenied) {
//     // User denied → open settings dialog
//     _showGoToAppSettingsDialog(context);
//   }
// }

  // Future<bool> checkPermission(ImageSource source) async {
  //   final permission =
  //       source == ImageSource.camera ? Permission.camera : Permission.photos;

  //   var status = await permission.status;

  //   if (status.isGranted || status.isLimited) {
  //     return true;
  //   }

  //   status = await permission.request();

  //   return status.isGranted || status.isLimited;
  // }

  void _showImagePickerDialog() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Gallery'),
                onTap: () async {
                  Navigator.of(context).pop();
                  await _pickImage(ImageSource.gallery); // handles permission
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Camera'),
                onTap: () async {
                  Navigator.of(context).pop();
                  await _pickImage(ImageSource.camera); // handles permission
                },
              ),
            ],
          ),
        );
      },
    );
  }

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
  //     builder: (_) => AlertDialog(
  //       title: const Text('Permission Required'),
  //       content: const Text(
  //         'Camera access is denied. Please enable it from Settings.',
  //       ),
  //       actions: [
  //         TextButton(
  //           onPressed: () => Navigator.pop(context),
  //           child: const Text('Cancel'),
  //         ),
  //         TextButton(
  //           onPressed: () {
  //             openAppSettings();
  //             Navigator.pop(context);
  //           },
  //           child: const Text('Open Settings'),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  void fetchList() async {
    try {
      List<Intrests> interests = await ApiServicesCategories().fetchIntrests();
      List<Language> languages = await ApiServicesCategories().fetchLanguage();
      setState(() {
        intrestList = interests;
        languageList = languages;
      });
    } catch (e) {
      print("Error fetching interests: $e");
    }
  }

  void selectGender(int index) {
    setState(() {
      selectedIndex = index;
      selectedGender = genders[index];
    });
  }

  void toggleSelection(List<String> list, String item) {
    setState(() {
      list.contains(item) ? list.remove(item) : list.add(item);
    });
  }

  void _submitData() async {
    print("Submitting Data: Age: $_age, Height: $_height, Weight: $_weight");

    // Converting the values to integers or formatted strings as needed
    String ageStr = _age.toStringAsFixed(1);
    String heightStr = _height.toStringAsFixed(1);
    String weightStr = _weight.toStringAsFixed(1);

    final artistToken = await StorageUtil.getToken('artist');
    // final loginType = await StorageUtil.getLoginType();

    print("token $artistToken");

    if (artistToken == null) {
      print('Token not found');
      return;
    }

    // Convert image file to bytes if necessary (example assumes API accepts image path)
    String imagePath = _selectedImage?.path ?? '';

    print(imagePath);

    bool isRegistered = true;

    print('Submitting Data: $ageStr, $heightStr, $weightStr, $imagePath');

    // Debug print statements for all fields
    print('Fullname: ${_fullnameController.text}');
    print('Mobile: ${_mobileController.text}');
    print('Email: ${_emailController.text}');
    print('Gender: $selectedGender');
    print('Age: $ageStr');
    print('Height: $heightStr');
    print('Weight: $weightStr');
    print('Bio: ${_bioController.text}');
    print('Location: ${_locationController.text}');
    print('Certificates: ${_certificatesController.text}');
    print('Reference: ${_referenceController.text}');
    print('memebrisip: ${_isSwitched}');

    await StorageUtil.saveArtistName(_fullnameController.text);

    if (imagePath.isEmpty) {
      showCustomSnackBar(context, 'Profile pic is required');
      return;
    }

    if (_fullnameController.text.isEmpty) {
      showCustomSnackBar(context, 'Name is required');
      return;
    }

    if (selectedGender.isEmpty) {
      showCustomSnackBar(context, 'Please select gender');
      return;
    }

    if (_age <= 0 || _age > 100) {
      showCustomSnackBar(context, 'Please enter a valid age');
      return;
    }

    if (_height <= 0) {
      showCustomSnackBar(context, 'Please enter a valid height');
      return;
    }

    if (_weight <= 0) {
      showCustomSnackBar(context, 'Please enter a valid weight');
      return;
    }

    if (_bioController.text.isEmpty) {
      showCustomSnackBar(context, 'About you is required');
      return;
    }

    if (_locationController.text.isEmpty) {
      showCustomSnackBar(context, 'Location is required');
      return;
    }

    // Email format validation only (no empty check)
    if (!RegExp(r'^[\w-]+(\.[\w-]+)*@[\w-]+(\.[\w-]+)+$')
        .hasMatch(_emailController.text)) {
      showCustomSnackBar(context, 'Please enter a valid email');
      return;
    }
    if (_mobileController.text.length != 10) {
      showCustomSnackBar(context, 'Please enter valid mobile number');
      return;
    }

    _showProgressDialog(context);

    try {
      await ApiServicesArtist().createArtist(
        context,
        "Token $artistToken",
        "mobile",
        "artist",
        _fullnameController.text,
        _mobileController.text,
        _emailController.text,
        selectedGender,
        ageStr,
        heightStr,
        weightStr,
        _bioController.text,
        _isSwitched.toString(),
        _locationController.text,
        _certificatesController.text,
        _referenceController.text,
        isRegistered,
        imagePath,
      );
      _dismissProgressDialog(context);
      print('Artist details submitted successfully');
    } catch (e) {
      print('Failed to submit artist details: $e');
    }
  }

  void _toggleSwitch(bool value) {
    setState(() {
      _isSwitched = value;
    });
  }

  KeyboardActionsConfig _buildKeyboardConfig() {
    return KeyboardActionsConfig(
      keyboardActionsPlatform: KeyboardActionsPlatform.ALL,
      keyboardBarColor: Colors.grey[200],
      nextFocus: true,
      actions: [
        KeyboardActionsItem(
          focusNode: _mobileFocus,
          toolbarButtons: [(node) => _doneButton(node)],
        ),
      ],
    );
  }

  Widget _doneButton(FocusNode node) {
    return GestureDetector(
      onTap: () => node.unfocus(),
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: Text(
          'Done',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Colors.blue,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => CreateArtistViewModel(),
      child: WillPopScope(
        onWillPop: () async {
          return false;
        },
        child: Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            backgroundColor: const Color.fromRGBO(208, 170, 43, 1),
            titleSpacing: 0,
            centerTitle: true, // 👈 THIS is the key
            title: const Text(
              'Register Profile',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),

          // AppBar(
          //   backgroundColor: const Color.fromRGBO(208, 170, 43, 1),
          //   leading: IconButton(
          //     icon: const Icon(Icons.arrow_back),
          //     onPressed: () {
          //       Navigator.pop(context);
          //     },
          //   ),
          //   titleSpacing: 0,
          //   title: const Text(
          //     'Register Profile',
          //     style: TextStyle(fontSize: 18),
          //   ),
          // ),
          body: Consumer<CreateArtistViewModel>(
            builder: (context, viewModel, child) {
              return KeyboardActions(
                config: _buildKeyboardConfig(),
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),
                        Center(
                          child: Column(
                            children: [
                              Stack(
                                children: [
                                  GestureDetector(
                                    onTap: _showImagePickerDialog,
                                    child: SizedBox(
                                      width: 120,
                                      height: 120,
                                      child: ClipOval(
                                        child: _selectedImage != null
                                            ? Image.file(
                                                File(_selectedImage!.path),
                                                fit: BoxFit.cover,
                                              )
                                            : Container(
                                                color: Colors.grey
                                                    .shade200, // 👈 Round background
                                                child: Center(
                                                  child: SvgPicture.asset(
                                                    'assets/images/user_icon.svg',
                                                    height: 140,
                                                    width: 140,
                                                    color: Colors.grey.shade600,
                                                  ),
                                                ),
                                              ),
                                      ),
                                    ),
                                  ),

                                  // Camera icon
                                  Positioned(
                                    bottom: 0,
                                    right: 0,
                                    child: GestureDetector(
                                      onTap: _showImagePickerDialog,
                                      child: Container(
                                        height: 30,
                                        width: 30,
                                        decoration: const BoxDecoration(
                                          color: Colors.blue,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.camera_alt,
                                          color: Colors.white,
                                          size: 18,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: TextField(
                                  controller: _fullnameController,
                                  maxLength: 30,
                                  decoration: const InputDecoration(
                                      hintText: 'Enter Name *',
                                      counterText: '',
                                      hintStyle: const TextStyle(fontSize: 14)),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                              vertical: 10.0, horizontal: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Gender *',
                                style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.normal),
                              ),
                              const SizedBox(height: 20),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: List.generate(3, (index) {
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8.0),
                                    child: GestureDetector(
                                      onTap: () {
                                        selectGender(index);
                                      },
                                      child: CircleAvatar(
                                        radius: 30,
                                        backgroundColor: selectedIndex == index
                                            ? Colors.amber
                                            : Colors.white,
                                        child: CircleAvatar(
                                          backgroundColor: Colors.white,
                                          foregroundColor: Colors.white,
                                          child: SvgPicture.asset(
                                              imagePaths[index]),
                                          // AssetImage(imagePaths[index]),
                                          radius: 24,
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        Column(
                          children: [
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 12),
                              child: TripleSliderPost(
                                onValuesChanged: (age, height, weight) {
                                  setState(() {
                                    _age = age;
                                    _height = height;
                                    _weight = weight;
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        TextField(
                          keyboardType: TextInputType.text,
                          controller: _bioController,
                          maxLines: 2,
                          maxLength: 300,
                          decoration: const InputDecoration(
                            hintText: 'About you *',
                            hintStyle: TextStyle(fontSize: 14),
                            border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.all(Radius.elliptical(10, 10)),
                            ),
                            contentPadding: EdgeInsets.fromLTRB(20, 20, 20, 20),
                          ),
                        ),
                        const SizedBox(height: 15),
                        Row(
                          children: [
                            const Text(
                              'MAA Association Member',
                              style: TextStyle(fontSize: 14),
                            ),
                            const Spacer(),
                            Switch(
                              value: _isSwitched,
                              onChanged: _toggleSwitch,
                              activeColor: Colors
                                  .white, // Color of the switch when it's on
                              inactiveThumbColor: Colors
                                  .grey, // Color of the switch thumb when it's off
                              inactiveTrackColor: Colors.grey
                                  .shade400, // Color of the switch track when it's off
                              activeTrackColor: Colors
                                  .amber, // Color of the switch track when it's on
                              focusColor:
                                  Colors.amber, // Color of the focus highlight
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            const Icon(Icons.email),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: _emailController,
                                maxLength: 40,
                                keyboardType: TextInputType.emailAddress,
                                decoration: const InputDecoration(
                                    hintText: 'Email *',
                                    hintStyle: TextStyle(fontSize: 14),
                                    counterText: ''),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Icon(Icons.contact_phone),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                focusNode: _mobileFocus,
                                maxLength: 10,
                                controller: _mobileController,
                                keyboardType: TextInputType.number,
                                textInputAction: TextInputAction.done,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                decoration: const InputDecoration(
                                    hintText: 'Contact Number *',
                                    hintStyle: TextStyle(fontSize: 14),
                                    counterText: ''),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            const Icon(Icons.my_location),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                maxLength: 15,
                                controller: _locationController,
                                decoration: const InputDecoration(
                                    hintText: 'Location *',
                                    hintStyle: TextStyle(fontSize: 14),
                                    counterText: ''),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Center(
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              16,
                              0,
                              16,
                              MediaQuery.of(context).viewPadding.bottom +
                                  16, // 🔥 adds Android safe area
                            ),
                            child: SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () {
                                  _submitData();
                                  print(
                                      'Selected Languages: $selectedLanguages');
                                  print(
                                      'Selected Interests: $selectedInterests');
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.black,
                                ),
                                child: const Text(
                                  'Save',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

void _dismissProgressDialog(BuildContext context) {
  Navigator.of(context).pop();
}

void _showProgressDialog(BuildContext context) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) {
      return const Dialog(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(),
              SizedBox(width: 16),
              Text("Saving..."),
            ],
          ),
        ),
      );
    },
  );
}

class LanguageSelectionWidget extends StatelessWidget {
  final List<String> items;
  final List<String> selectedList;
  final Function(String) onSelectionChanged;

  const LanguageSelectionWidget({
    Key? key,
    required this.items,
    required this.selectedList,
    required this.onSelectionChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8.0,
      children: items.map((item) {
        final isSelected = selectedList.contains(item);
        return GestureDetector(
          onTap: () => onSelectionChanged(item),
          child: Chip(
            label: Text(
              item,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.black,
              ),
            ),
            backgroundColor: isSelected ? Colors.blue : Colors.grey[300],
          ),
        );
      }).toList(),
    );
  }
}
