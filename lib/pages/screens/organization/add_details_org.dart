import 'dart:io';

import 'package:casting/service/apiservice/apiservices_categories.dart';
import 'package:casting/service/apiservice/apiservices_org.dart';
import 'package:casting/model/coremodel/languages_data.dart';
import 'package:casting/model/coremodel/platforms_org_data.dart';
import 'package:casting/pages/screens/organization/edit_atributes_org.dart';
import 'package:casting/pages/screens/organization/home_screen_org.dart';
import 'package:casting/utils/app_strings.dart';
import 'package:casting/utils/snackbar.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:keyboard_actions/keyboard_actions.dart';
import 'package:permission_handler/permission_handler.dart';

class AddDetailsOrg extends StatefulWidget {
  final String? initialEmail;

  const AddDetailsOrg({Key? key, this.initialEmail}) : super(key: key);

  @override
  State<AddDetailsOrg> createState() => _AddDetailsOrgState();
}

class _AddDetailsOrgState extends State<AddDetailsOrg> {
  TextEditingController _orgNmaeController = TextEditingController();
  TextEditingController _orgBioController = TextEditingController();
  TextEditingController _emailController = TextEditingController();
  TextEditingController _mobileNumberController = TextEditingController();
  TextEditingController _mentionOtherController = TextEditingController();
  TextEditingController _locationController = TextEditingController();
  TextEditingController _referenceController = TextEditingController();

  List<String> selectedLanguages = [];
  List<String> selectedPerformances = [];
  List<PlatformData> platformList = [];
  List<Language> languageList = [];

  XFile? _selectedImage;
  bool _hasShownInfoDialog = false;
  late final FocusNode _mobileNumberFocus;
  late final FocusNode _bioFocusNode;
  late final FocusNode _nameFocusNode;
  late final FocusNode _locationFocusNode;
  bool _isEmailLocked = false;
  bool _isSubmitting = false;

  Future<void> _prefillEmailFromProfile() async {
    try {
      final orgToken = await StorageUtil.getToken('organization');
      if (orgToken == null || orgToken.isEmpty) return;

      final profileData =
          await ApiServiceOrg().getOrgProfile("Token $orgToken");
      final profileEmail = profileData.data.email.trim();
      if (!mounted || profileEmail.isEmpty) return;

      setState(() {
        _emailController.text = profileEmail;
        _isEmailLocked = true;
      });
    } catch (_) {
      // Keep email editable if profile lookup fails.
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    if (Platform.isIOS) {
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

    /// ANDROID - IMPROVED FOR SDK < 12
    int sdkVersion = await getAndroidSdkVersion();

    Permission permission;

    if (source == ImageSource.camera) {
      permission = Permission.camera;
    } else {
      if (sdkVersion >= 33) {
        permission = Permission.photos; // Android 13+
      } else {
        permission =
            Permission.storage; // Android 12 and below (includes Realme)
      }
    }

    PermissionStatus status = await permission.status;

    if (status.isDenied) {
      status = await permission.request();
    }

    if (status.isGranted || status.isLimited) {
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
      } catch (e) {
        print('Error picking image: $e');
        _showPermissionDeniedDialog(context, () => _pickImage(source));
      }
    } else if (status.isPermanentlyDenied) {
      _showNoPermissionDialog(context);
    } else if (status.isDenied) {
      // For older Android versions, retry with explicit permission request
      if (sdkVersion < 31) {
        await Future.delayed(const Duration(milliseconds: 500));
        _pickImage(source);
      } else {
        _showPermissionDeniedDialog(context, () => _pickImage(source));
      }
    }
  }

  // Get the Android SDK version
  Future<int> getAndroidSdkVersion() async {
    if (Platform.isAndroid) {
      var androidInfo = await DeviceInfoPlugin().androidInfo;
      return androidInfo.version.sdkInt;
    }
    return 0;
  }

  void _showPermissionDeniedDialog(BuildContext context, VoidCallback onRetry) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Permission Needed'),
        content: const Text(
          'This app requires permission to access this feature. '
          'Please grant permission.',
        ),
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
              openAppSettings();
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
          'Camera or Gallery access is denied. '
          'Please enable it from Settings.',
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

  void _showNoPermissionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Permission Permanently Denied'),
        content: const Text(
            'Camera/Gallery access has been permanently denied. Please enable it in app settings to continue.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              openAppSettings();
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  void _showImagePickerDialog() {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Camera'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  // void _checkPermissionStatus() async {
  //   // Check if camera and storage permissions are granted
  //   PermissionStatus cameraPermissionStatus = await Permission.camera.status;
  //   PermissionStatus storagePermissionStatus = await Permission.storage.status;

  //   if (cameraPermissionStatus.isGranted && storagePermissionStatus.isGranted) {
  //     // Permissions are already granted
  //     // _showImagePickerDialog();
  //   } else {
  //     // Permissions are not granted
  //     _requestPermissions();
  //   }
  // }

  //  Future<bool> _checkCameraPermission() async {
  //   final status = await Permission.camera.status;

  //   if (status.isGranted) return true;

  //   if (status.isDenied) {
  //     final result = await Permission.camera.request();
  //     return result.isGranted;
  //   }

  //   if (status.isPermanentlyDenied) {
  //     _showOpenSettingsDialog();
  //     return false;
  //   }

  //   return false;
  // }

  // void _requestPermissions() async {
  //   // Request camera and storage permissions
  //   await Permission.camera.request();
  //   await Permission.storage.request();

  //   // Check permission status again after requesting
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
  //                 final pickedFile = await _picker.pickImage(
  //                   source: ImageSource.gallery,
  //                   imageQuality: 60, // compress
  //                   maxWidth: 1080, // resize
  //                   maxHeight: 1080,
  //                 );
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
  //                 final pickedFile = await _picker.pickImage(
  //                   source: ImageSource.camera,
  //                   imageQuality: 60, // compress
  //                   maxWidth: 1080, // resize
  //                   maxHeight: 1080,
  //                 );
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

  // void _showOpenSettingsDialog() {
  //   showDialog(
  //     context: context,
  //     builder: (_) => AlertDialog(
  //       title: const Text("Permission Required"),
  //       content: const Text(
  //         "Camera permission is required to take photos. "
  //         "Please enable it from app settings.",
  //       ),
  //       actions: [
  //         TextButton(
  //           onPressed: () => Navigator.pop(context),
  //           child: const Text("Cancel"),
  //         ),
  //         TextButton(
  //           onPressed: () {
  //             openAppSettings();
  //             Navigator.pop(context);
  //           },
  //           child: const Text("Open Settings"),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  // /* ------------------------------------------------------------
  //  * IMAGE PICKER BOTTOM SHEET
  //  * ------------------------------------------------------------ */
  // void _showImagePickerDialog() {
  //   showModalBottomSheet(
  //     context: context,
  //     builder: (_) {
  //       return SafeArea(
  //         child: Wrap(
  //           children: [
  //             /// GALLERY (NO PERMISSION REQUIRED)
  //             ListTile(
  //               leading: const Icon(Icons.photo_library),
  //               title: const Text('Gallery'),
  //               onTap: () async {
  //                 Navigator.pop(context);

  //                 final pickedFile = await _picker.pickImage(
  //                   source: ImageSource.gallery,
  //                   imageQuality: 60,
  //                   maxWidth: 1080,
  //                   maxHeight: 1080,
  //                 );

  //                 if (pickedFile != null) {
  //                   setState(() => _selectedImage = pickedFile);
  //                 }
  //               },
  //             ),

  //             /// CAMERA (PERMISSION REQUIRED)
  //             ListTile(
  //               leading: const Icon(Icons.photo_camera),
  //               title: const Text('Camera'),
  //               onTap: () async {
  //                 Navigator.pop(context);

  //                 final hasPermission = await _checkCameraPermission();
  //                 if (!hasPermission) return;

  //                 final pickedFile = await _picker.pickImage(
  //                   source: ImageSource.camera,
  //                   imageQuality: 60,
  //                   maxWidth: 1080,
  //                   maxHeight: 1080,
  //                 );

  //                 if (pickedFile != null) {
  //                   setState(() => _selectedImage = pickedFile);
  //                 }
  //               },
  //             ),
  //           ],
  //         ),
  //       );
  //     },
  //   );
  // }

  @override
  void initState() {
    super.initState();
    _mobileNumberFocus = FocusNode();
    _bioFocusNode = FocusNode();
    _nameFocusNode = FocusNode();
    _locationFocusNode = FocusNode();
    final loginEmail = (widget.initialEmail ?? '').trim();
    if (loginEmail.isNotEmpty) {
      _emailController.text = loginEmail;
      _isEmailLocked = true;
    } else {
      _prefillEmailFromProfile();
    }
    setState(() {
      fetchList();
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_hasShownInfoDialog) {
        _showMandatoryInfoDialog();
        _hasShownInfoDialog = true;
      }
    });
  }

  @override
  void dispose() {
    _mobileNumberFocus.dispose();
    _orgNmaeController.dispose();
    _orgBioController.dispose();
    _emailController.dispose();
    _mobileNumberController.dispose();
    _mentionOtherController.dispose();
    _locationController.dispose();
    _referenceController.dispose();
    _bioFocusNode.dispose();
    _nameFocusNode.dispose();
    _locationFocusNode.dispose();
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

  void fetchList() async {
    List<PlatformData> platform =
        await ApiServicesCategories().fetchPlatformsList();
    List<Language> languages = await ApiServicesCategories().fetchLanguage();

    setState(() {
      platformList = platform;
      languageList = languages;
    });
  }

  void toggleSelection(List<String> list, String item) {
    setState(() {
      if (list.contains(item)) {
        list.remove(item);
      } else {
        list.add(item);
      }
    });
  }

  void _submitData() async {
    if (_isSubmitting) return;

    final orgToken = await StorageUtil.getToken('organization');

    print("Token: $orgToken");

    if (orgToken == null) {
      print('Token not found');
      return;
    }

    // Convert image file to bytes if necessary (example assumes API accepts image path)
    String imagePath = _selectedImage?.path ?? '';

    bool isRegistered = true;

    print('Submitting Data: $imagePath');

    // Log the payload data
    print('Submitting Data:');
    print('Token: $orgToken');
    print('Organization Name: ${_orgNmaeController.text}');
    print('Mobile Number: ${_mobileNumberController.text}');
    print('Email: ${_emailController.text}');
    print('Description: ${_mentionOtherController.text}');
    print('Bio: ${_orgBioController.text}');
    print('Location: ${_locationController.text}');
    print('Reference: ${_referenceController.text}');
    print('Image Path: $imagePath');

    await StorageUtil.saveOrgName(_orgNmaeController.text);

    if (imagePath.isEmpty) {
      showCustomSnackBar(context, AppStrings.profilePicRequired);
      return;
    }

    if (_orgNmaeController.text.isEmpty) {
      showCustomSnackBar(context, AppStrings.organizationNameRequired);
      return;
    }

    if (_orgBioController.text.isEmpty) {
      showCustomSnackBar(context, AppStrings.organizationBioRequiredd);
      return;
    }

    if (_mobileNumberController.text.isEmpty ||
        _mobileNumberController.text.length != 10) {
      showCustomSnackBar(context, AppStrings.enterMobileNumber);
      return;
    }

    if (_locationController.text.isEmpty) {
      showCustomSnackBar(context, AppStrings.organizationLocationRequired);
      return;
    }

    if (_emailController.text.trim().isEmpty) {
      showCustomSnackBar(context, 'Email is required');
      return;
    }

    _showProgressDialog(context);
    if (mounted) {
      setState(() => _isSubmitting = true);
    }

    try {
      await ApiServiceOrg().registerOrg(
        "Token $orgToken",
        "email",
        _orgNmaeController.text,
        _mobileNumberController.text,
        _emailController.text,
        _orgBioController.text,
        _locationController.text,
        isRegistered,
        imagePath,
      );
      print('org details submitted successfully');
      if (mounted) {
        showCustomSnackBar(context, 'Registered successfully');
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreenOrg()),
          (_) => false,
        );
      }
    } catch (e) {
      print('Failed to submit org details: $e');
      if (mounted) {
        showCustomSnackBar(context, 'Failed to register organization');
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
        _dismissProgressDialog(context);
      }
    }
  }

  // Widget for selecting languages
  Widget buildLanguageSelectionWidget(List<String> languages) {
    return Wrap(
      spacing: 8.0,
      runSpacing: 8.0,
      children: languages.map((language) {
        bool isSelected = selectedLanguages.contains(language);
        return GestureDetector(
          onTap: () {
            setState(() {
              if (isSelected) {
                selectedLanguages.remove(language);
              } else {
                selectedLanguages.add(language);
              }
            });
          },
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
            decoration: BoxDecoration(
              color: isSelected ? Colors.amber : null,
              border: Border.all(
                color: Colors.black,
                width: 1.0,
              ),
              borderRadius: BorderRadius.circular(20.0),
            ),
            child: Text(
              language,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.black,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  // Widget for selecting performances
  Widget buildPerformanceSelectionWidget(List<String> performances) {
    return Wrap(
      spacing: 8.0,
      runSpacing: 8.0,
      children: performances.map((performance) {
        bool isSelected = selectedPerformances.contains(performance);
        return GestureDetector(
          onTap: () {
            setState(() {
              if (isSelected) {
                selectedPerformances.remove(performance);
              } else {
                selectedPerformances.add(performance);
              }
            });
          },
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
            decoration: BoxDecoration(
              color: isSelected ? Colors.amber : null,
              border: Border.all(
                color: Colors.black,
                width: 1.0,
              ),
              borderRadius: BorderRadius.circular(20.0),
            ),
            child: Text(
              performance,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.black,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  KeyboardActionsConfig _buildKeyboardConfig() {
    return KeyboardActionsConfig(
      keyboardActionsPlatform: KeyboardActionsPlatform.ALL,
      keyboardBarColor: Colors.grey[200],
      nextFocus: true,
      actions: [
        KeyboardActionsItem(
          focusNode: _bioFocusNode,
          toolbarButtons: [(node) => _doneButton(node)],
        ),
        KeyboardActionsItem(
          focusNode: _mobileNumberFocus,
          toolbarButtons: [(node) => _doneButton(node)],
        ),
        KeyboardActionsItem(
          focusNode: _nameFocusNode,
          toolbarButtons: [(node) => _doneButton(node)],
        ),
        KeyboardActionsItem(
          focusNode: _locationFocusNode,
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
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromRGBO(208, 170, 43, 1),
        titleSpacing: 0,
        centerTitle: true, // 👈 THIS is the key
        title: const Text(
          'Register Profile',
          style: TextStyle(fontSize: 18),
        ),
      ),
      body: KeyboardActions(
        config: _buildKeyboardConfig(),
        child: SingleChildScrollView(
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
                        SizedBox(
                          width: 120,
                          height: 120,
                          child: GestureDetector(
                            onTap: _showImagePickerDialog,
                            child: ClipOval(
                              child: _selectedImage != null
                                  ? Image.file(
                                      File(_selectedImage!.path),
                                      fit: BoxFit.cover,
                                    )
                                  : SvgPicture.asset(
                                      'assets/images/user_icon.svg',
                                      color: Colors.grey.shade600,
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
                                color: Colors.black,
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
                    const SizedBox(height: 12.0),
                    TextField(
                      maxLength: 25,
                      controller: _orgNmaeController,
                      focusNode: _nameFocusNode,
                      decoration: const InputDecoration(
                          hintText: 'Organization Name *', counterText: ''),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      maxLines: 3,
                      maxLength: 300,
                      focusNode: _bioFocusNode,
                      controller: _orgBioController,
                      decoration: const InputDecoration(
                        hintText: 'Organization Bio *',
                        counterText: '',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                        ),
                        contentPadding: EdgeInsets.fromLTRB(15, 10, 15, 40),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  const Icon(Icons.email),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _emailController,
                      maxLength: 35,
                      readOnly: _isEmailLocked,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        hintText: 'Email *',
                        counterText: '',
                        suffixIcon: _isEmailLocked
                            ? const Icon(Icons.lock_outline, size: 18)
                            : null,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  SvgPicture.asset('assets/icons/contact.svg'),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      focusNode: _mobileNumberFocus,
                      maxLength: 10,
                      controller: _mobileNumberController,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      decoration: const InputDecoration(
                          hintText: 'Contact Number *', counterText: ''),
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
                      maxLength: 30,
                      focusNode: _locationFocusNode,
                      controller: _locationController,
                      decoration: const InputDecoration(
                          hintText: 'Location *', counterText: ''),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              Center(
                child: ElevatedButton(
                  onPressed: _isSubmitting
                      ? null
                      : () {
                          _submitData();
                          // Navigator.push(context,
                          //     MaterialPageRoute(builder: (context) => HomeScreenOrg()));
                          print('Selected Languages: $selectedLanguages');
                          print('Selected Performances: $selectedPerformances');
                        },
                  child: Text(
                    _isSubmitting ? 'Saving...' : 'Save',
                    style: TextStyle(color: Colors.white),
                  ),
                  style:
                      ElevatedButton.styleFrom(backgroundColor: Colors.black),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

void _showProgressDialog(BuildContext context) {
  print('Showing progress dialog...');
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

void _dismissProgressDialog(BuildContext context) {
  final navigator = Navigator.of(context, rootNavigator: true);
  if (navigator.canPop()) {
    navigator.pop();
  }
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
