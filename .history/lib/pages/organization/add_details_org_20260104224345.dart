import 'dart:io';

import 'package:casting/pages/apiservice/apiservices_categories.dart';
import 'package:casting/pages/apiservice/apiservices_org.dart';
import 'package:casting/pages/model/languages_data.dart';
import 'package:casting/pages/model/orgmodel/platforms_org_data.dart';
import 'package:casting/utils/app_strings.dart';
import 'package:casting/utils/snackbar.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class AddDetailsOrg extends StatefulWidget {
  const AddDetailsOrg({Key? key}) : super(key: key);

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

  final ImagePicker _picker = ImagePicker();
  XFile? _selectedImage;

  void _checkPermissionStatus() async {
    // Check if camera and storage permissions are granted
    PermissionStatus cameraPermissionStatus = await Permission.camera.status;
    PermissionStatus storagePermissionStatus = await Permission.storage.status;

    if (cameraPermissionStatus.isGranted && storagePermissionStatus.isGranted) {
      // Permissions are already granted
      // _showImagePickerDialog();
    } else {
      // Permissions are not granted
      _requestPermissions();
    }
  }

  void _requestPermissions() async {
    // Request camera and storage permissions
    await Permission.camera.request();
    await Permission.storage.request();

    // Check permission status again after requesting
    _checkPermissionStatus();
  }

  void _showImagePickerDialog() async {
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
                  final pickedFile = await _picker.pickImage(
                    source: ImageSource.gallery,
                    imageQuality: 60, // compress
                    maxWidth: 1080, // resize
                    maxHeight: 1080,
                  );
                  setState(() {
                    _selectedImage = pickedFile;
                  });
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Camera'),
                onTap: () async {
                  Navigator.of(context).pop();
                  final pickedFile = await _picker.pickImage(
                    source: ImageSource.camera,
                    imageQuality: 60, // compress
                    maxWidth: 1080, // resize
                    maxHeight: 1080,
                  );
                  setState(() {
                    _selectedImage = pickedFile;
                  });
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    setState(() {
      fetchList();
    });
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

    _showProgressDialog(context);

    try {
      await ApiServiceOrg().registerOrg(
        context,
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
    } catch (e) {
      print('Failed to submit org details: $e');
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color.fromRGBO(208, 170, 43, 1),
        leadingWidth: 25,
        title: const Text(
          'Register Profile',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Center(
              child: Column(
                children: [
                  // Stack(children: [
                  //   SizedBox(
                  //     width: 120,
                  //     height: 120,
                  //     child: GestureDetector(
                  //       onTap: _showImagePickerDialog,
                  //       child: ClipRRect(
                  //         borderRadius: BorderRadius.circular(100),
                  //         child: _selectedImage != null
                  //             ? Image.file(
                  //                 File(_selectedImage!.path),
                  //                 fit: BoxFit.cover,
                  //               )
                  //             : SvgPicture.asset(
                  //                 'assets/icons/user_icon.svg',
                  //                 height: 60,
                  //                 width: 60,
                  //               ),
                  //       ),
                  //     ),
                  //   ),
                  //   Positioned(
                  //     bottom: 0,
                  //     right: 0,
                  //     child: Container(
                  //       height: 30,
                  //       width: 30,
                  //       decoration: const BoxDecoration(
                  //         color: Colors.black,
                  //         shape: BoxShape.circle,
                  //       ),
                  //       child: GestureDetector(
                  //         onTap: _showImagePickerDialog,
                  //         child: const Icon(
                  //           Icons.camera_alt,
                  //           color: Colors.white,
                  //           size: 20,
                  //         ),
                  //       ),
                  //     ),
                  //   ),
                  // ]),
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
                                : Container(
                                    color: Colors
                                        .grey.shade200, // ✅ round background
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
                    maxLength: 20,
                    controller: _orgNmaeController,
                    decoration: const InputDecoration(
                        hintText: 'Organization Name *', counterText: ''),
                  ),

                  const SizedBox(height: 20),
                  TextField(
                    maxLines: 3,
                    controller: _orgBioController,
                    decoration: const InputDecoration(
                      hintText: 'Organization Bio *',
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
                    maxLength: 30,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(hintText: 'Email *'),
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
                    maxLength: 10,
                    controller: _mobileNumberController,
                    keyboardType: TextInputType.number,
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
                    maxLength: 15,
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
                onPressed: () {
                  _submitData();
                  // Navigator.push(context,
                  //     MaterialPageRoute(builder: (context) => HomeScreenOrg()));
                  print('Selected Languages: $selectedLanguages');
                  print('Selected Performances: $selectedPerformances');
                },
                child: Text(
                  'Save',
                  style: TextStyle(color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.black),
              ),
            ),
          ],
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
