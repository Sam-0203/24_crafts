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
import 'package:flutter/services.dart';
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

  Future<void> _checkAndRequestPermissions(ImageSource source) async {
    // ✅ iOS FIX: Let ImagePicker handle permissions
    if (Platform.isIOS) {
      _getImage(source);
      return;
    }

    // -------- ANDROID ONLY BELOW --------

    List<Permission> permissions = [];
    int sdkVersion = await getAndroidSdkVersion();

    if (source == ImageSource.camera) {
      permissions.add(Permission.camera);
    } else {
      if (sdkVersion >= 33) {
        permissions.add(Permission.photos);
      } else {
        permissions.add(Permission.storage);
      }
    }

    final statuses = await permissions.request();

    if (source == ImageSource.camera) {
      final status = statuses[Permission.camera];

      if (status == null) return;

      if (status.isPermanentlyDenied) {
        _showGoToAppSettingsDialog(context);
        return;
      }

      if (!status.isGranted) {
        return;
      }
    }

    _getImage(source);
  }

// Get the Android SDK version
  Future<int> getAndroidSdkVersion() async {
    if (Platform.isAndroid) {
      var androidInfo = await DeviceInfoPlugin().androidInfo;
      return androidInfo.version.sdkInt;
    }
    return 0;
  }

  Future<void> _getImage(ImageSource source) async {
    try {
      // final pickedFile = await ImagePicker().pickImage(
      //   source: source,
      //   imageQuality: 80,
      // );

      final pickedFile = await ImagePicker().pickImage(
        source: source,
        imageQuality: 60, // compress
        maxWidth: 1080, // resize
        maxHeight: 1080,
      );

      if (pickedFile != null) {
        setState(() {
          _selectedImage = pickedFile;
        });
      }
    } on PlatformException catch (e) {
      if (e.code == 'camera_access_denied' || e.code == 'photo_access_denied') {
        _showGoToAppSettingsDialog(context);
      }
    } catch (e) {
      print('Error picking image: $e');
    }
  }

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
                  await _checkAndRequestPermissions(ImageSource.gallery);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Camera'),
                onTap: () async {
                  Navigator.of(context).pop();
                  await _checkAndRequestPermissions(ImageSource.camera);
                },
              ),
            ],
          ),
        );
      },
    );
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
            child: const Text('OK'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              openAppSettings();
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
      builder: (_) => AlertDialog(
        title: const Text('Permission Required'),
        content: const Text(
          'Camera access is denied. Please enable it from Settings.',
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
    final loginType = await StorageUtil.getLoginType();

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
        "$loginType",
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

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => CreateArtistViewModel(),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: const Color.fromRGBO(208, 170, 43, 1),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.pop(context);
            },
          ),
          titleSpacing: 0,
          title: const Text(
            'Register Profile',
            style: TextStyle(fontSize: 18),
          ),
        ),
        body: Consumer<CreateArtistViewModel>(
          builder: (context, viewModel, child) {
            return SingleChildScrollView(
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
                                                'assets/icons/user_icon.svg',
                                                height: 50,
                                                width: 50,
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
                                fontSize: 14, fontWeight: FontWeight.normal),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(3, (index) {
                              return Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 8.0),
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
                                      child:
                                          SvgPicture.asset(imagePaths[index]),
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
                          padding: const EdgeInsets.symmetric(horizontal: 12),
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
                      maxLength: 100,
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
                          activeThumbColor:
                              Colors.white, // Color of the switch when it's on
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
                            maxLength: 30,
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(
                                hintText: 'Email *',
                                hintStyle: TextStyle(fontSize: 14)),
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
                            maxLength: 10,
                            controller: _mobileController,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.done,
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
                        padding: EdgeInsets.symmetric(
                            horizontal: 16.0), // Adjust padding as needed
                        child: SizedBox(
                          width: double
                              .infinity, // Makes the button take the full width
                          child: ElevatedButton(
                            onPressed: () {
                              _submitData();

                              print('Selected Languages: $selectedLanguages');
                              print('Selected Interests: $selectedInterests');
                            },
                            child: Padding(
                              padding: EdgeInsets.only(
                                bottom: MediaQuery.of(context)
                                    .viewPadding
                                    .bottom, // 🔥 Android safe area
                              ),
                              child: Text(
                                'Save',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            );
          },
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
