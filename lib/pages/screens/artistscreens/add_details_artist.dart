import 'dart:io';

import 'package:casting/service/apiservice/apiservices_artist.dart';
import 'package:casting/service/apiservice/apiservices_categories.dart';
import 'package:casting/pages/screens/artistscreens/home_screen.dart';
import 'package:casting/model/coremodel/intrest_category_data.dart';
import 'package:casting/model/coremodel/languages_data.dart';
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
  const AddDetailsArtist({
    Key? key,
    this.artistToken,
    this.loginMobile,
  }) : super(key: key);

  final String? artistToken;
  final String? loginMobile;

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
  bool _isSubmitting = false;

  List<Intrests> intrestList = [];
  List<Language> languageList = [];

  List<int> selectedLanguages = [];
  List<int> selectedInterests = [];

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
  String _LoginType = 'mobile';
  String _AccountType = 'artist';
  String _resolvedMobile = '';
  String? _sessionArtistToken;

  String? selectedLanguage;
  String? selectedInterest;

  String _normalizeLoginType(String value) {
    final loginType = value.trim().toLowerCase();
    if (loginType == 'mobile' ||
        loginType == 'email' ||
        loginType == 'google' ||
        loginType == 'facebook') {
      return loginType;
    }
    return 'mobile';
  }

  String _normalizeAccountType(String value) {
    final accountType = value.trim().toLowerCase();
    if (accountType == 'artist' || accountType == 'organization') {
      return accountType;
    }
    return 'artist';
  }

  String _normalizeMobile(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 10) {
      return digits.substring(digits.length - 10);
    }
    return digits;
  }

  @override
  void initState() {
    super.initState();
    _mobileFocus = FocusNode();
    _sessionArtistToken = widget.artistToken;
    if ((widget.loginMobile ?? '').trim().isNotEmpty) {
      _resolvedMobile = _normalizeMobile(widget.loginMobile!);
      _mobileController.text = _resolvedMobile;
    }
    fetchList();
    _loadLoginContext();
    _checkreg();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_hasShownInfoDialog) {
        _showMandatoryInfoDialog();
        _hasShownInfoDialog = true;
      }
    });
  }

  Future<void> _loadLoginContext() async {
    final storedLoginType = await StorageUtil.getLoginType();
    final storedLoginMobile = await StorageUtil.getLoginMobile();
    if (!mounted) return;
    setState(() {
      if (storedLoginType != null && storedLoginType.trim().isNotEmpty) {
        _LoginType = _normalizeLoginType(storedLoginType);
      }
      if (storedLoginMobile != null && storedLoginMobile.trim().isNotEmpty) {
        _resolvedMobile = _normalizeMobile(storedLoginMobile);
        _mobileController.text = _resolvedMobile;
      }
    });
  }

  bool get isFormValid {
    return _selectedImage != null &&
        _fullnameController.text.trim().isNotEmpty &&
        selectedGender.isNotEmpty &&
        _age > 0 &&
        _height > 0 &&
        _weight > 0 &&
        _bioController.text.trim().isNotEmpty &&
        _emailController.text.trim().isNotEmpty &&
        _locationController.text.trim().isNotEmpty &&
        selectedLanguages.isNotEmpty &&
        selectedInterests.isNotEmpty;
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
      barrierDismissible: false,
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
    final artistToken =
        _sessionArtistToken ?? await StorageUtil.getToken('artist');
    if (artistToken == null || artistToken.trim().isEmpty) return;

    _sessionArtistToken = artistToken;
    print('artoke $artistToken');

    try {
      final profileData =
          await ApiServicesArtist().getProfile("Token $artistToken");

      if (mounted) {
        setState(() {
          if (profileData.loginType.trim().isNotEmpty) {
            _LoginType = _normalizeLoginType(profileData.loginType);
          }
          if (profileData.accountType.trim().isNotEmpty) {
            _AccountType = _normalizeAccountType(profileData.accountType);
          }
          if (_resolvedMobile.isEmpty && profileData.mobile.trim().isNotEmpty) {
            _resolvedMobile = _normalizeMobile(profileData.mobile);
            _mobileController.text = _resolvedMobile;
          }
        });
      }

      print(profileData.isRegistered);

      if (profileData.isRegistered == true) {
        if (!mounted) return;
        Navigator.push(context,
            MaterialPageRoute(builder: (context) => const HomeScreen()));
      }
    } catch (e) {
      print('checkreg profile fetch failed: $e');
    }
  }

  Future<int> getAndroidSdkVersion() async {
    if (Platform.isAndroid) {
      var androidInfo = await DeviceInfoPlugin().androidInfo;
      return androidInfo.version.sdkInt;
    }
    return 0;
  }

  // ✅ FIX: Removed recursive call on permission denial.
  // Uses addPostFrameCallback to ensure bottom sheet is fully dismissed
  // before the image picker is opened, preventing the double-open bug.
  Future<void> _pickImage(ImageSource source) async {
    // ✅ iOS — direct pick, no permission needed
    if (Platform.isIOS) {
      final pickedFile = await ImagePicker().pickImage(
        source: source,
        imageQuality: 60,
        maxWidth: 1080,
        maxHeight: 1080,
      );
      if (pickedFile != null) {
        setState(() => _selectedImage = pickedFile);
      }
      return;
    }

    // ✅ Android flow
    if (source == ImageSource.camera) {
      // Camera permission
      final status = await Permission.camera.request();

      if (status.isGranted) {
        final pickedFile = await ImagePicker().pickImage(
          source: ImageSource.camera,
          imageQuality: 60,
          maxWidth: 1080,
          maxHeight: 1080,
        );
        if (pickedFile != null && mounted) {
          setState(() => _selectedImage = pickedFile);
        }
      } else if (status.isPermanentlyDenied) {
        if (mounted) _showNoPermissionDialog(context);
      } else {
        if (mounted) {
          _showPermissionDeniedDialog(context, () => _showImagePickerDialog());
        }
      }
    } else {
      // ✅ Gallery — Android 13+ కి media permission అక్కర్లేదు
      // ImagePicker directly access చేయగలదు
      try {
        final pickedFile = await ImagePicker().pickImage(
          source: ImageSource.gallery,
          imageQuality: 60,
          maxWidth: 1080,
          maxHeight: 1080,
        );
        if (pickedFile != null && mounted) {
          setState(() => _selectedImage = pickedFile);
        }
      } catch (e) {
        debugPrint('Gallery pick error: $e');
        // ✅ Fallback — manual permission request
        final sdkVersion = await getAndroidSdkVersion();
        final permission =
            sdkVersion >= 33 ? Permission.photos : Permission.storage;

        final status = await permission.request();
        if (status.isGranted || status.isLimited) {
          final pickedFile = await ImagePicker().pickImage(
            source: ImageSource.gallery,
            maxWidth: 1080,
            maxHeight: 1080,
          );
          if (pickedFile != null && mounted) {
            setState(() => _selectedImage = pickedFile);
          }
        } else if (status.isPermanentlyDenied) {
          if (mounted) _showNoPermissionDialog(context);
        }
      }
    }
  }

  // ✅ FIX: Uses addPostFrameCallback so the bottom sheet is fully dismissed
  // before _pickImage() is called, preventing automatic re-open of the picker.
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
                onTap: () {
                  Navigator.of(context).pop();
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    _pickImage(ImageSource.gallery);
                  });
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Camera'),
                onTap: () {
                  Navigator.of(context).pop();
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    _pickImage(ImageSource.camera);
                  });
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
    if (_isSubmitting) return;

    String ageStr = _age.round().toString();
    String heightStr = _height.round().toString();
    String weightStr = _weight.round().toString();

    // ✅ ALL VALIDATIONS FIRST — before setting _isSubmitting
    if (_selectedImage == null) {
      showCustomSnackBar(context, 'Profile pic is required');
      return;
    }

    if (_fullnameController.text.trim().isEmpty) {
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

    if (_bioController.text.trim().isEmpty) {
      showCustomSnackBar(context, 'About you is required');
      return;
    }

    if (_locationController.text.trim().isEmpty) {
      showCustomSnackBar(context, 'Location is required');
      return;
    }

    if (!RegExp(r'^[\w-]+(\.[\w-]+)*@[\w-]+(\.[\w-]+)+$')
        .hasMatch(_emailController.text)) {
      showCustomSnackBar(context, 'Please enter a valid email');
      return;
    }

    final submitMobile = _normalizeMobile(_mobileController.text.trim());
    if (submitMobile.length != 10) {
      showCustomSnackBar(context, 'Please enter valid mobile number');
      return;
    }

    if (selectedLanguages.isEmpty) {
      showCustomSnackBar(context, 'Please select languages');
      return;
    }

    if (selectedInterests.isEmpty) {
      showCustomSnackBar(context, 'Please select interests');
      return;
    }

    // ✅ Validation passed — NOW get token & set submitting
    final artistToken =
        _sessionArtistToken ?? await StorageUtil.getToken('artist');

    if (artistToken == null || artistToken.trim().isEmpty) {
      showCustomSnackBar(context, 'Session expired. Please login again.');
      return;
    }
    _sessionArtistToken = artistToken;

    // ✅ NOW set submitting — all validations passed
    if (mounted) setState(() => _isSubmitting = true);

    try {
      final latestProfile =
          await ApiServicesArtist().getProfile("Token $artistToken");
      _LoginType = _normalizeLoginType(latestProfile.loginType);
      _AccountType = _normalizeAccountType(latestProfile.accountType);
    } catch (e) {
      debugPrint('Unable to refresh login/account type: $e');
    }

    final String imagePath = _selectedImage!.path;

    await StorageUtil.saveArtistName(_fullnameController.text);

    _showProgressDialog(context);
    bool progressDismissed = false;

    try {
      await ApiServicesArtist().createArtist(
        context,
        "Token $artistToken",
        _fullnameController.text,
        submitMobile,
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
        true,
        imagePath,
        selectedLanguages,
        selectedInterests,
      );

      if (mounted) {
        _dismissProgressDialog(context);
        progressDismissed = true;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
          (route) => false,
        );
      }
    } catch (e) {
      debugPrint('Failed to submit: $e');
      if (mounted) {
        showCustomSnackBar(context, 'Failed to register. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _isSubmitting = false); // ✅ always resets
      if (mounted && !progressDismissed) _dismissProgressDialog(context);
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
            centerTitle: true,
            title: const Text(
              'Register Profile',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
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
                                                color: Colors.grey.shade200,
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
                                  onChanged: (_) => setState(() {}),
                                  decoration: const InputDecoration(
                                    hintText: 'Enter Name *',
                                    counterText: '',
                                    hintStyle: TextStyle(fontSize: 14),
                                  ),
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
                          maxLines: 5,
                          onChanged: (_) => setState(() {}),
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
                        const Text(
                          'Language *',
                          style: TextStyle(
                              fontSize: 14, fontWeight: FontWeight.normal),
                        ),
                        SizedBox(height: 10),
                        GestureDetector(
                          onTap: () async {
                            final result = await showDialog<List<int>>(
                              context: context,
                              builder: (context) {
                                List<int> tempSelected =
                                    List.from(selectedLanguages);

                                return Dialog(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(25),
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.all(20),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(25),
                                    ),
                                    child: StatefulBuilder(
                                      builder: (context, setStateDialog) {
                                        return Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            /// Title
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                // Container(
                                                //   padding:
                                                //       const EdgeInsets.all(10),
                                                //   decoration: BoxDecoration(
                                                //     // color: Colors.blue.shade100,
                                                //     shape: BoxShape.circle,
                                                //   ),
                                                //   child: const Icon(
                                                //     Icons.language,
                                                //     color: Color.fromRGBO(
                                                //         208, 170, 43, 1),
                                                //   ),
                                                // ),
                                                // const SizedBox(width: 12),
                                                const Text(
                                                  'Select Languages',
                                                  style: TextStyle(
                                                    fontSize: 20,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ],
                                            ),

                                            const SizedBox(height: 20),

                                            /// Language List
                                            SizedBox(
                                              height: 300,
                                              child: ListView.builder(
                                                itemCount: languageList.length,
                                                itemBuilder: (context, index) {
                                                  final language =
                                                      languageList[index];

                                                  final isSelected =
                                                      tempSelected.contains(
                                                          language.id);

                                                  return Container(
                                                    margin:
                                                        const EdgeInsets.only(
                                                            bottom: 10),
                                                    decoration: BoxDecoration(
                                                      color: isSelected
                                                          ? Colors.blue.shade50
                                                          : Colors
                                                              .grey.shade100,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              15),
                                                      border: Border.all(
                                                        color: isSelected
                                                            ? Color.fromRGBO(
                                                                208, 170, 43, 1)
                                                            : Colors
                                                                .transparent,
                                                      ),
                                                    ),
                                                    child: CheckboxListTile(
                                                      activeColor:
                                                          Color.fromRGBO(
                                                              208, 170, 43, 1),
                                                      checkboxShape:
                                                          RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(5),
                                                      ),
                                                      value: isSelected,
                                                      title: Text(
                                                        language.name,
                                                        style: const TextStyle(
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                      ),
                                                      onChanged: (value) {
                                                        setStateDialog(() {
                                                          if (value == true) {
                                                            tempSelected.add(
                                                                language.id);
                                                          } else {
                                                            tempSelected.remove(
                                                                language.id);
                                                          }
                                                        });
                                                      },
                                                    ),
                                                  );
                                                },
                                              ),
                                            ),

                                            const SizedBox(height: 15),

                                            /// Buttons
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: OutlinedButton(
                                                    style: OutlinedButton
                                                        .styleFrom(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                          vertical: 14),
                                                      shape:
                                                          RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(12),
                                                      ),
                                                    ),
                                                    onPressed: () =>
                                                        Navigator.pop(context),
                                                    child: const Text(
                                                      'Cancel',
                                                      style: TextStyle(
                                                          fontSize: 16,
                                                          color: Colors.black),
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 12),
                                                Expanded(
                                                  child: ElevatedButton(
                                                    style: ElevatedButton
                                                        .styleFrom(
                                                      backgroundColor:
                                                          Color.fromRGBO(
                                                              208, 170, 43, 1),
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                          vertical: 14),
                                                      shape:
                                                          RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(12),
                                                      ),
                                                    ),
                                                    onPressed: () {
                                                      Navigator.pop(context,
                                                          tempSelected);
                                                    },
                                                    child: const Text(
                                                      'Done',
                                                      style: TextStyle(
                                                        fontSize: 16,
                                                        color: Colors.white,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                  ),
                                );
                              },
                            );

                            if (result != null) {
                              setState(() {
                                selectedLanguages = result;
                              });
                            }
                          },
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 15,
                              vertical: 16,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.language,
                                  color: Colors.grey.shade600,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  selectedLanguages.isEmpty
                                      ? 'Select Languages'
                                      : languageList
                                          .where((e) =>
                                              selectedLanguages.contains(e.id))
                                          .map((e) => e.name)
                                          .join(', '),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 15),
                        const Text(
                          'Interests *',
                          style: TextStyle(
                              fontSize: 14, fontWeight: FontWeight.normal),
                        ),
                        SizedBox(height: 10),
                        GestureDetector(
                          onTap: () async {
                            final result = await showDialog<List<int>>(
                              context: context,
                              builder: (context) {
                                List<int> tempSelected =
                                    List.from(selectedInterests);

                                return Dialog(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(25),
                                  ),
                                  child: Container(
                                    padding: const EdgeInsets.all(20),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(25),
                                    ),
                                    child: StatefulBuilder(
                                      builder: (context, setStateDialog) {
                                        return Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            /// Title
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                // Container(
                                                //   padding:
                                                //       const EdgeInsets.all(10),
                                                //   decoration: BoxDecoration(
                                                //     // color: Colors.red.shade100,
                                                //     shape: BoxShape.circle,
                                                //   ),
                                                //   child: const Icon(
                                                //     Icons.favorite,
                                                //     color: Color.fromRGBO(
                                                //         208, 170, 43, 1),
                                                //   ),
                                                // ),
                                                // const SizedBox(width: 12),
                                                const Text(
                                                  'Select Interests',
                                                  style: TextStyle(
                                                    fontSize: 20,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ],
                                            ),

                                            const SizedBox(height: 20),

                                            /// Interest List
                                            SizedBox(
                                              height: 300,
                                              child: ListView.builder(
                                                shrinkWrap: true,
                                                itemCount: intrestList.length,
                                                itemBuilder: (context, index) {
                                                  final interest =
                                                      intrestList[index];

                                                  final isSelected =
                                                      tempSelected.contains(
                                                          interest.id);

                                                  return Container(
                                                    margin:
                                                        const EdgeInsets.only(
                                                            bottom: 10),
                                                    decoration: BoxDecoration(
                                                      color: isSelected
                                                          ? Colors.red.shade50
                                                          : Colors
                                                              .grey.shade100,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              15),
                                                      border: Border.all(
                                                        color: isSelected
                                                            ? Color.fromRGBO(
                                                                208, 170, 43, 1)
                                                            : Colors
                                                                .transparent,
                                                      ),
                                                    ),
                                                    child: CheckboxListTile(
                                                      activeColor:
                                                          Color.fromRGBO(
                                                              208, 170, 43, 1),
                                                      checkboxShape:
                                                          RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(5),
                                                      ),
                                                      value: isSelected,
                                                      title: Text(
                                                        interest.name,
                                                        style: const TextStyle(
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                      ),
                                                      onChanged: (value) {
                                                        setStateDialog(() {
                                                          if (value == true) {
                                                            tempSelected.add(
                                                                interest.id);
                                                          } else {
                                                            tempSelected.remove(
                                                                interest.id);
                                                          }
                                                        });
                                                      },
                                                    ),
                                                  );
                                                },
                                              ),
                                            ),

                                            const SizedBox(height: 15),

                                            /// Buttons
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: OutlinedButton(
                                                    style: OutlinedButton
                                                        .styleFrom(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                          vertical: 14),
                                                      shape:
                                                          RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(12),
                                                      ),
                                                    ),
                                                    onPressed: () =>
                                                        Navigator.pop(context),
                                                    child: const Text(
                                                      'Cancel',
                                                      style: TextStyle(
                                                          fontSize: 16,
                                                          color: Colors.black),
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 12),
                                                Expanded(
                                                  child: ElevatedButton(
                                                    style: ElevatedButton
                                                        .styleFrom(
                                                      backgroundColor:
                                                          Color.fromRGBO(
                                                              208, 170, 43, 1),
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                          vertical: 14),
                                                      shape:
                                                          RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(12),
                                                      ),
                                                    ),
                                                    onPressed: () {
                                                      Navigator.pop(context,
                                                          tempSelected);
                                                    },
                                                    child: const Text(
                                                      'Done',
                                                      style: TextStyle(
                                                        fontSize: 16,
                                                        color: Colors.white,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                  ),
                                );
                              },
                            );

                            if (result != null) {
                              setState(() {
                                selectedInterests = result;
                              });
                            }
                          },
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 15,
                              vertical: 16,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.favorite,
                                  color: Colors.grey.shade600,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  selectedInterests.isEmpty
                                      ? 'Select Interests'
                                      : intrestList
                                          .where((e) =>
                                              selectedInterests.contains(e.id))
                                          .map((e) => e.name)
                                          .join(', '),
                                ),
                              ],
                            ),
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
                              activeColor: Colors.white,
                              inactiveThumbColor: Colors.grey,
                              inactiveTrackColor: Colors.grey.shade400,
                              activeTrackColor: Colors.amber,
                              focusColor: Colors.amber,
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
                                onChanged: (_) => setState(() {}),
                                readOnly: true,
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
                                onChanged: (_) => setState(() {}),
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
                              MediaQuery.of(context).viewPadding.bottom + 16,
                            ),
                            child: SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _isSubmitting
                                    ? null
                                    : () {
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
