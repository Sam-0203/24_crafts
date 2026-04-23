import 'dart:io';

import 'package:casting/pages/apiservice/apiservices_categories.dart';
import 'package:casting/pages/apiservice/apiservices_org.dart';
import 'package:casting/pages/model/languages_data.dart';
import 'package:casting/pages/model/orgmodel/get_org_profile_data.dart';
import 'package:casting/pages/model/orgmodel/platforms_org_data.dart';
import 'package:casting/pages/organization/profiles_org.dart';
import 'package:casting/utils/snackbar.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';


class EditAtributesOrg extends StatefulWidget {
  const EditAtributesOrg({Key? key}) : super(key: key);

  @override
  State<EditAtributesOrg> createState() => _EditAtributesOrgState();
}

class _EditAtributesOrgState extends State<EditAtributesOrg> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _mobiletController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _mentionOthersController =
      TextEditingController();
  final TextEditingController _referenceController = TextEditingController();

  List<String> selectedLanguages = [];
  List<String> selectedPerformances = [];
  List<PlatformData> platformList = [];
  List<Language> languageList = [];
  List<int> selectedLanguageIds = [];
  List<int> selectedPlatformIds = [];

  // Variables to store original values

  List<int> originalLanguageIds = [];
  List<int> originalPlatformIds = [];

  late Future<GetOrgProfileData> futureProfileData;
  final ImagePicker _picker = ImagePicker();
  XFile? _selectedImage;
  bool _isValidURL = true;

  String originalName = '';
  String originalBio = '';
  String originalEmail = '';
  String originalMobile = '';
  String originalLocation = '';
  String originalOthers = '';
  String originalReferences = '';

  @override
  void initState() {
    super.initState();
    setState(() {
      fetchList();
      futureProfileData = fetchOrgProfile();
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

  void _updateProfile() async {
    print('Update profile button pressed');
    final apiService = ApiServiceOrg();

    List<int> languageIds = selectedLanguageIds;
    List<int> platformIds = selectedPlatformIds;

    // Debug print statements to check the lists
    print('Selected Language IDs: $languageIds');
    print('Selected Platform IDs: $platformIds');

    if (_nameController.text.isEmpty) {
      showCustomSnackBar(context, 'Please enter your name');
      return;
    }

    if (_bioController.text.isEmpty) {
      showCustomSnackBar(context, 'Please enter a bio');
      return;
    }
    if (_emailController.text.isEmpty) {
      showCustomSnackBar(context, 'Please enter email');
      return;
    }

    if (_mobiletController.text.isEmpty) {
      showCustomSnackBar(context, 'Please enter mobile number');
      return;
    } else if (_mobiletController.text.length != 10) {
      showCustomSnackBar(
          context, 'Please enter a valid 10-digit mobile number');
      return;
    }

    if (_locationController.text.isEmpty) {
      showCustomSnackBar(context, 'Please enter your location');
      return;
    }

    final updateData = {
      'fullname': _nameController.text,
      'bio': _bioController.text,
      'email': _emailController.text,
      'mobile': _mobiletController.text,
      'location': _locationController.text,
      'others': _mentionOthersController.text,
      'references': _referenceController.text,
      'languages': languageIds,
      'platforms': platformIds,
    };

    // Compare current values with original values
    final listEquality = ListEquality<int>();
    bool hasChanged = _nameController.text != originalName ||
        _bioController.text != originalBio ||
        _emailController.text != originalEmail ||
        _mobiletController.text != originalMobile ||
        _locationController.text != originalLocation ||
        _mentionOthersController.text != originalOthers ||
        _referenceController.text != originalReferences ||
        !listEquality.equals(selectedLanguageIds, originalLanguageIds) ||
        !listEquality.equals(selectedPlatformIds, originalPlatformIds);

    if (!hasChanged) {
      showCustomSnackBar(context, 'Nothing to update');
      print('No changes detected');
      return;
    }

    print('Updated Data: $updateData');
    final orgToken = await StorageUtil.getToken('organization');

    try {
      // Call API to update profile data
      final updateOrgProfile = await apiService.updateOrgProfile(
        context,
        'Token $orgToken',
        updateData,
      );
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const ProfilesOrg()),
      );

      print('Profile updated successfully: ${updateOrgProfile.status}');

      // Call new API to update profile picture if an image is selected
      if (_selectedImage != null) {
        final updateProfilePicResponse = await apiService.updateProfilePicture(
          context,
          'Token $orgToken',
          _selectedImage!,
        );

        print(
            'Profile picture updated successfully: ${updateProfilePicResponse.status}');
      }
    } catch (e) {
      print('Error updating profile: $e');
    }
  }

  Future<GetOrgProfileData> fetchOrgProfile() async {
    final orgToken = await StorageUtil.getToken('organization');
    final apiService = ApiServiceOrg();
    final orgProfileData = await apiService.getOrgProfile('Token $orgToken');

    setState(() {
      _nameController.text = orgProfileData.data.fullname ?? '';
      _bioController.text = orgProfileData.data.bio ?? '';
      _emailController.text = orgProfileData.data.email ?? '';
      _mobiletController.text = orgProfileData.data.mobile ?? '';
      _locationController.text = orgProfileData.data.location ?? '';
      _referenceController.text = orgProfileData.data.references ?? '';
      // _mentionOthersController.text = orgProfileData.data!.oth ?? '';

      selectedLanguageIds =
          orgProfileData.data.languages.map((language) => language.id).toList();
      selectedPlatformIds =
          orgProfileData.data.platforms.map((platform) => platform.id).toList();
      // Set _selectedImage if profileData.profilePic is an image file
      if (orgProfileData.data.profilePic.contains('.png')) {
        _selectedImage = XFile(orgProfileData.data.profilePic);
      }
    });
    return orgProfileData;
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
                  final pickedFile =
                      await _picker.pickImage(source: ImageSource.gallery);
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
                  final pickedFile =
                      await _picker.pickImage(source: ImageSource.camera);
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

   bool _validateURL(String value) {
    if (value.isEmpty) {
      return true; // Allow empty input
    }
    final urlPattern = r'^(http|https):\/\/[^\s$.?#].[^\s]*$';
    return RegExp(urlPattern, caseSensitive: false).hasMatch(value);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leadingWidth: 25,
        title: const Text(
          'About Me',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
      body: FutureBuilder<GetOrgProfileData>(
        future: futureProfileData,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (snapshot.hasData) {
            final profile = snapshot.data!;
            final profilePic = profile.data.profilePic;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  Center(
                    child: Column(
                      children: [
                        Stack(children: [
                          SizedBox(
                            width: 120,
                            height: 120,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(100),
                              child: _selectedImage != null
                                  ? Image.file(
                                      File(_selectedImage!.path),
                                      fit: BoxFit.cover,
                                    )
                                  : profilePic.isNotEmpty
                                      ? Image.network(
                                          profilePic,
                                          fit: BoxFit.cover,
                                          errorBuilder:
                                              (context, error, stackTrace) {
                                            print(
                                                'Error loading image: $error');
                                            return Image.asset(
                                              'assets/icons/user_icon.svg',
                                              height: 60,
                                              width: 60,
                                            );
                                          },
                                        )
                                      : Image.asset(
                                          'assets/icons/user_icon.svg',
                                          height: 60,
                                          width: 60,
                                        ),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              height: 30,
                              width: 30,
                              decoration: const BoxDecoration(
                                color: Colors.blue,
                                shape: BoxShape.circle,
                              ),
                              child: GestureDetector(
                                onTap: _showImagePickerDialog,
                                child: const Icon(
                                  Icons.camera_alt,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                        ]),
                        const SizedBox(height: 12.0),
                        TextField(
                          maxLength: 20,
                          controller: _nameController,
                          decoration: const InputDecoration(
                              hintText: 'Organization Name', counterText: ''),
                        ),
                        const SizedBox(height: 12.0),
                      ],
                    ),
                  ),

                  const Text(
                    'Organization Bio',
                    textAlign: TextAlign.start,
                    style: TextStyle(
                      fontSize: 14.0,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _bioController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      hintText: 'Description',
                      hintStyle: TextStyle(),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                      ),
                      contentPadding: EdgeInsets.fromLTRB(20, 20, 20, 40),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      const Icon(Icons.email),
                      SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          controller: _emailController,
                          decoration: InputDecoration(hintText: 'Email'),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  Row(
                    children: [
                      SvgPicture.asset('assets/icons/contact.svg'),
                      // Icon(Icons.contact_phone),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextField(
                          maxLength: 10,
                          controller: _mobiletController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                              hintText: 'Contact Number', counterText: ''),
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
                              hintText: 'Location', counterText: ''),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Padding(
                    padding: EdgeInsets.all(7.0),
                    child: Row(
                      children: [
                        Icon(
                          Icons.abc,
                          color: Colors.amber,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Languages',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                  // buildLanguageSelectionWidget(languagesList1),
                  Wrap(
                    spacing: 10.0,
                    children: languageList.map((language) {
                      bool isSelected =
                          selectedLanguageIds.contains(language.id);
                      return FilterChip(
                        label: Text(language.name),
                        labelStyle: TextStyle(
                            color: isSelected ? Colors.white : Colors.black),
                        selected: isSelected,
                        selectedColor: Colors.black,
                        checkmarkColor: Colors.white,
                        onSelected: (bool value) {
                          setState(() {
                            if (isSelected) {
                              selectedLanguageIds.remove(language.id);
                            } else {
                              selectedLanguageIds.add(language.id);
                            }
                          });
                          print('Selected Language IDs: $selectedLanguageIds');
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  const Padding(
                    padding: EdgeInsets.all(7.0),
                    child: Row(
                      children: [
                        Icon(
                          Icons.star,
                          color: Colors.amber,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Performs you are on',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  Wrap(
                    spacing: 10.0,
                    children: platformList.map((platform) {
                      bool isSelected =
                          selectedPlatformIds.contains(platform.id);
                      return FilterChip(
                        label: Text(platform.name),
                        labelStyle: TextStyle(
                            color: isSelected ? Colors.white : Colors.black),
                        selected: isSelected,
                        selectedColor: Colors.black,
                        checkmarkColor: Colors.white,
                        onSelected: (bool value) {
                          setState(() {
                            if (isSelected) {
                              selectedPlatformIds.remove(platform.id);
                            } else {
                              selectedPlatformIds.add(platform.id);
                            }
                          });
                          print('Selected Platform IDs: $selectedPlatformIds');
                        },
                      );
                    }).toList(),
                  ),
                  // buildPerformanceSelectionWidget(languagesList2),
                  const SizedBox(height: 20),
                  const Row(
                            children: [
                              Icon(
                                Icons.link,
                                color: Colors.amber,
                              ),
                              SizedBox(
                                width: 10,
                              ),
                              Text('Reference Link'),
                            ],
                          ),
                          const SizedBox(
                            height: 10,
                          ),

//                           TextField(
//   controller: _referenceController,
//   keyboardType: TextInputType.url, // Optional: Shows URL-friendly keyboard
//   decoration: InputDecoration(
//     contentPadding: const EdgeInsets.symmetric(
//         vertical: 8.0,
//         horizontal: 12.0), // Adjust vertical and horizontal padding
//     border: OutlineInputBorder(
//       borderRadius: BorderRadius.circular(
//           8.0), // Adjust border radius
//       borderSide: const BorderSide(color: Colors.grey),
//     ),
//     enabledBorder: OutlineInputBorder(
//       borderRadius: BorderRadius.circular(8.0),
//       borderSide: BorderSide(
//           color: Colors.grey.withOpacity(0.5)), // Adjust border color and opacity
//     ),
//     focusedBorder: OutlineInputBorder(
//       borderRadius: BorderRadius.circular(8.0),
//       borderSide:
//           const BorderSide(color: Colors.blue), // Adjust focused border color
//     ),
//     errorText: _isValidURL
//         ? null
//         : 'Please enter a valid http or https link', // Show error message
//   ),
//   onChanged: (value) {
//     setState(() {
//       _isValidURL = _validateURL(value); // Validate the input
//     });
//   },
// ),

                          TextField(
                            controller: _referenceController,
                            decoration: InputDecoration(
                              labelText: 'URL',
                              errorText: _isValidURL
                                  ? null
                                  : 'Invalid URL', // Show error message if invalid
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8.0),
                                borderSide:
                                    const BorderSide(color: Colors.grey),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8.0),
                                borderSide:
                                    const BorderSide(color: Colors.blue),
                              ),
                            ),
                            keyboardType: TextInputType.url,
                            onChanged: (value) {
                              setState(() {
                                _isValidURL = _validateURL(
                                    value); // Validate URL on change
                              });
                            },
                          ),
                  // const Row(
                  //   children: [
                  //     Icon(
                  //       Icons.link,
                  //       color: Colors.amber,
                  //     ),
                  //     SizedBox(
                  //       width: 10,
                  //     ),
                  //     Text('Reference Link'),
                  //   ],
                  // ),
                  // const SizedBox(
                  //   height: 10,
                  // ),
                  // TextField(
                  //   controller: _referenceController,
                  //   decoration: InputDecoration(
                  //     contentPadding: const EdgeInsets.symmetric(
                  //         vertical: 8.0,
                  //         horizontal:
                  //             12.0), // Adjust vertical and horizontal padding
                  //     border: OutlineInputBorder(
                  //       borderRadius:
                  //           BorderRadius.circular(8.0), // Adjust border radius
                  //       borderSide: const BorderSide(color: Colors.grey),
                  //     ),
                  //     enabledBorder: OutlineInputBorder(
                  //       borderRadius: BorderRadius.circular(8.0),
                  //       borderSide: BorderSide(
                  //           color: Colors.grey.withOpacity(
                  //               0.5)), // Adjust border color and opacity
                  //     ),
                  //     focusedBorder: OutlineInputBorder(
                  //       borderRadius: BorderRadius.circular(8.0),
                  //       borderSide: const BorderSide(
                  //           color: Colors.blue), // Adjust focused border color
                  //     ),
                  //   ),
                  // ),
                  const SizedBox(height: 15),
                  Center(
                    child: ElevatedButton(
                      onPressed: () {
                        _updateProfile();
                        // Print selected languages and performances
                        print('Selected Languages: $selectedLanguages');
                        print('Selected Performances: $selectedPerformances');
                      },
                      child: Text(
                        'Save',
                        style: TextStyle(color: Colors.white),
                      ),
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black),
                    ),
                  ),
                  const SizedBox(
                    height: 30,
                  )
                ],
              ),
            );
          } else {
            return const Center(child: Text('No data available'));
          }
        },
      ),
    );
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

// class EditAtributesOrg extends StatefulWidget {
//   const EditAtributesOrg({Key? key}) : super(key: key);

//   @override
//   State<EditAtributesOrg> createState() => _EditAtributesOrgState();
// }

// class _EditAtributesOrgState extends State<EditAtributesOrg> {
//   final TextEditingController _nameController = TextEditingController();
//   final TextEditingController _bioController = TextEditingController();
//   final TextEditingController _emailController = TextEditingController();
//   final TextEditingController _mobiletController = TextEditingController();
//   final TextEditingController _locationController = TextEditingController();
//   final TextEditingController _mentionOthersController =
//       TextEditingController();
//   final TextEditingController _referenceController = TextEditingController();

//   List<String> selectedLanguages = [];
//   List<String> selectedPerformances = [];
//   List<PlatformData> platformList = [];
//   List<Language> languageList = [];
//   List<int> selectedLanguageIds = [];
//   List<int> selectedPlatformIds = [];

//   // Variables to store original values

//   List<int> originalLanguageIds = [];
//   List<int> originalPlatformIds = [];

//   late Future<GetOrgProfileData> futureProfileData;
//   final ImagePicker _picker = ImagePicker();
//   XFile? _selectedImage;
//   bool _isValidURL = true;

//   String originalName = '';
//   String originalBio = '';
//   String originalEmail = '';
//   String originalMobile = '';
//   String originalLocation = '';
//   String originalOthers = '';
//   String originalReferences = '';

//   @override
//   void initState() {
//     super.initState();
//     setState(() {
//       fetchList();
//       futureProfileData = fetchOrgProfile();
//     });
//   }

//   void fetchList() async {
//     List<PlatformData> platform =
//         await ApiServicesCategories().fetchPlatformsList();
//     List<Language> languages = await ApiServicesCategories().fetchLanguage();

//     setState(() {
//       platformList = platform;
//       languageList = languages;
//     });
//   }

//   void toggleSelection(List<String> list, String item) {
//     setState(() {
//       if (list.contains(item)) {
//         list.remove(item);
//       } else {
//         list.add(item);
//       }
//     });
//   }

//   void _updateProfile() async {
//     print('Update profile button pressed');
//     final apiService = ApiServiceOrg();

//     List<int> languageIds = selectedLanguageIds;
//     List<int> platformIds = selectedPlatformIds;

//     // Debug print statements to check the lists
//     print('Selected Language IDs: $languageIds');
//     print('Selected Platform IDs: $platformIds');

//     if (_nameController.text.isEmpty) {
//       showCustomSnackBar(context, 'Please enter your name');
//       return;
//     }

//     if (_bioController.text.isEmpty) {
//       showCustomSnackBar(context, 'Please enter a bio');
//       return;
//     }
//     if (_emailController.text.isEmpty) {
//       showCustomSnackBar(context, 'Please enter email');
//       return;
//     }

//     if (_mobiletController.text.isEmpty) {
//       showCustomSnackBar(context, 'Please enter mobile number');
//       return;
//     } else if (_mobiletController.text.length != 10) {
//       showCustomSnackBar(
//           context, 'Please enter a valid 10-digit mobile number');
//       return;
//     }

//     if (_locationController.text.isEmpty) {
//       showCustomSnackBar(context, 'Please enter your location');
//       return;
//     }

//     final updateData = {
//       'fullname': _nameController.text,
//       'bio': _bioController.text,
//       'email': _emailController.text,
//       'mobile': _mobiletController.text,
//       'location': _locationController.text,
//       'others': _mentionOthersController.text,
//       'references': _referenceController.text,
//       'languages': languageIds,
//       'platforms': platformIds,
//     };

//     // Compare current values with original values
//     final listEquality = ListEquality<int>();
//     bool hasChanged = _nameController.text != originalName ||
//         _bioController.text != originalBio ||
//         _emailController.text != originalEmail ||
//         _mobiletController.text != originalMobile ||
//         _locationController.text != originalLocation ||
//         _mentionOthersController.text != originalOthers ||
//         _referenceController.text != originalReferences ||
//         !listEquality.equals(selectedLanguageIds, originalLanguageIds) ||
//         !listEquality.equals(selectedPlatformIds, originalPlatformIds);

//     if (!hasChanged) {
//       showCustomSnackBar(context, 'Nothing to update');
//       print('No changes detected');
//       return;
//     }

//     print('Updated Data: $updateData');
//     final orgToken = await StorageUtil.getToken('organization');

//     try {
//       // Call API to update profile data
//       final updateOrgProfile = await apiService.updateOrgProfile(
//         context,
//         'Token $orgToken',
//         updateData,
//       );
//       Navigator.of(context).pushReplacement(
//         MaterialPageRoute(builder: (context) => const ProfilesOrg()),
//       );

//       print('Profile updated successfully: ${updateOrgProfile.status}');

//       // Call new API to update profile picture if an image is selected
//       if (_selectedImage != null) {
//         final updateProfilePicResponse = await apiService.updateProfilePicture(
//           context,
//           'Token $orgToken',
//           _selectedImage!,
//         );

//         print(
//             'Profile picture updated successfully: ${updateProfilePicResponse.status}');
//       }
//     } catch (e) {
//       print('Error updating profile: $e');
//     }
//   }

//   Future<GetOrgProfileData> fetchOrgProfile() async {
//     final orgToken = await StorageUtil.getToken('organization');
//     final apiService = ApiServiceOrg();
//     final orgProfileData = await apiService.getOrgProfile('Token $orgToken');

//     setState(() {
//       _nameController.text = orgProfileData.data.fullname ?? '';
//       _bioController.text = orgProfileData.data.bio ?? '';
//       _emailController.text = orgProfileData.data.email ?? '';
//       _mobiletController.text = orgProfileData.data.mobile ?? '';
//       _locationController.text = orgProfileData.data.location ?? '';
//       _referenceController.text = orgProfileData.data.references ?? '';
//       // _mentionOthersController.text = orgProfileData.data!.oth ?? '';

//       selectedLanguageIds =
//           orgProfileData.data.languages.map((language) => language.id).toList();
//       selectedPlatformIds =
//           orgProfileData.data.platforms.map((platform) => platform.id).toList();
//       // Set _selectedImage if profileData.profilePic is an image file
//       if (orgProfileData.data.profilePic.contains('.png')) {
//         _selectedImage = XFile(orgProfileData.data.profilePic);
//       }
//     });
//     return orgProfileData;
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
//                   final pickedFile =
//                       await _picker.pickImage(source: ImageSource.gallery);
//                   setState(() {
//                     _selectedImage = pickedFile;
//                   });
//                 },
//               ),
//               ListTile(
//                 leading: const Icon(Icons.photo_camera),
//                 title: const Text('Camera'),
//                 onTap: () async {
//                   Navigator.of(context).pop();
//                   final pickedFile =
//                       await _picker.pickImage(source: ImageSource.camera);
//                   setState(() {
//                     _selectedImage = pickedFile;
//                   });
//                 },
//               ),
//             ],
//           ),
//         );
//       },
//     );
//   }

//    bool _validateURL(String value) {
//     if (value.isEmpty) {
//       return true; // Allow empty input
//     }
//     final urlPattern = r'^(http|https):\/\/[^\s$.?#].[^\s]*$';
//     return RegExp(urlPattern, caseSensitive: false).hasMatch(value);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         leadingWidth: 25,
//         title: const Text(
//           'About Me',
//           style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//         ),
//       ),
//       body: FutureBuilder<GetOrgProfileData>(
//         future: futureProfileData,
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           } else if (snapshot.hasError) {
//             return Center(child: Text('Error: ${snapshot.error}'));
//           } else if (snapshot.hasData) {
//             final profile = snapshot.data!;
//             final profilePic = profile.data.profilePic;

//             return SingleChildScrollView(
//               padding: const EdgeInsets.all(16.0),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   const SizedBox(height: 20),
//                   Center(
//                     child: Column(
//                       children: [
//                         Stack(children: [
//                           SizedBox(
//                             width: 120,
//                             height: 120,
//                             child: ClipRRect(
//                               borderRadius: BorderRadius.circular(100),
//                               child: _selectedImage != null
//                                   ? Image.file(
//                                       File(_selectedImage!.path),
//                                       fit: BoxFit.cover,
//                                     )
//                                   : profilePic.isNotEmpty
//                                       ? Image.network(
//                                           profilePic,
//                                           fit: BoxFit.cover,
//                                           errorBuilder:
//                                               (context, error, stackTrace) {
//                                             print(
//                                                 'Error loading image: $error');
//                                             return Image.asset(
//                                               'assets/icons/user_icon.svg',
//                                               height: 60,
//                                               width: 60,
//                                             );
//                                           },
//                                         )
//                                       : Image.asset(
//                                           'assets/icons/user_icon.svg',
//                                           height: 60,
//                                           width: 60,
//                                         ),
//                             ),
//                           ),
//                           Positioned(
//                             bottom: 0,
//                             right: 0,
//                             child: Container(
//                               height: 30,
//                               width: 30,
//                               decoration: const BoxDecoration(
//                                 color: Colors.blue,
//                                 shape: BoxShape.circle,
//                               ),
//                               child: GestureDetector(
//                                 onTap: _showImagePickerDialog,
//                                 child: const Icon(
//                                   Icons.camera_alt,
//                                   color: Colors.white,
//                                   size: 20,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ]),
//                         const SizedBox(height: 12.0),
//                         TextField(
//                           maxLength: 20,
//                           controller: _nameController,
//                           decoration: const InputDecoration(
//                               hintText: 'Organization Name', counterText: ''),
//                         ),
//                         const SizedBox(height: 12.0),
//                       ],
//                     ),
//                   ),

//                   const Text(
//                     'Organization Bio',
//                     textAlign: TextAlign.start,
//                     style: TextStyle(
//                       fontSize: 14.0,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                   const SizedBox(height: 10),
//                   TextField(
//                     controller: _bioController,
//                     maxLines: 3,
//                     decoration: const InputDecoration(
//                       hintText: 'Description',
//                       hintStyle: TextStyle(),
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.all(Radius.circular(10)),
//                       ),
//                       contentPadding: EdgeInsets.fromLTRB(20, 20, 20, 40),
//                     ),
//                   ),
//                   const SizedBox(height: 20),
//                   Row(
//                     children: [
//                       const Icon(Icons.email),
//                       SizedBox(width: 8),
//                       Expanded(
//                         child: TextField(
//                           controller: _emailController,
//                           decoration: InputDecoration(hintText: 'Email'),
//                         ),
//                       ),
//                     ],
//                   ),
//                   SizedBox(height: 10),
//                   Row(
//                     children: [
//                       SvgPicture.asset('assets/icons/contact.svg'),
//                       // Icon(Icons.contact_phone),
//                       const SizedBox(width: 8),
//                       Expanded(
//                         child: TextField(
//                           maxLength: 10,
//                           controller: _mobiletController,
//                           keyboardType: TextInputType.number,
//                           decoration: const InputDecoration(
//                               hintText: 'Contact Number', counterText: ''),
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 10),
//                   Row(
//                     children: [
//                       const Icon(Icons.my_location),
//                       const SizedBox(width: 8),
//                       Expanded(
//                         child: TextField(
//                           maxLength: 15,
//                           controller: _locationController,
//                           decoration: const InputDecoration(
//                               hintText: 'Location', counterText: ''),
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 10),
//                   const Padding(
//                     padding: EdgeInsets.all(7.0),
//                     child: Row(
//                       children: [
//                         Icon(
//                           Icons.abc,
//                           color: Colors.amber,
//                         ),
//                         SizedBox(width: 8),
//                         Text(
//                           'Languages',
//                           style: TextStyle(
//                               fontWeight: FontWeight.bold, fontSize: 16),
//                         ),
//                       ],
//                     ),
//                   ),
//                   // buildLanguageSelectionWidget(languagesList1),
//                   Wrap(
//                     spacing: 10.0,
//                     children: languageList.map((language) {
//                       bool isSelected =
//                           selectedLanguageIds.contains(language.id);
//                       return FilterChip(
//                         label: Text(language.name),
//                         labelStyle: TextStyle(
//                             color: isSelected ? Colors.white : Colors.black),
//                         selected: isSelected,
//                         selectedColor: Colors.black,
//                         checkmarkColor: Colors.white,
//                         onSelected: (bool value) {
//                           setState(() {
//                             if (isSelected) {
//                               selectedLanguageIds.remove(language.id);
//                             } else {
//                               selectedLanguageIds.add(language.id);
//                             }
//                           });
//                           print('Selected Language IDs: $selectedLanguageIds');
//                         },
//                       );
//                     }).toList(),
//                   ),
//                   const SizedBox(height: 12),
//                   const Padding(
//                     padding: EdgeInsets.all(7.0),
//                     child: Row(
//                       children: [
//                         Icon(
//                           Icons.star,
//                           color: Colors.amber,
//                         ),
//                         SizedBox(width: 8),
//                         Text(
//                           'Performs you are on',
//                           style: TextStyle(
//                               fontWeight: FontWeight.bold, fontSize: 16),
//                         ),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(height: 10),

//                   Wrap(
//                     spacing: 10.0,
//                     children: platformList.map((platform) {
//                       bool isSelected =
//                           selectedPlatformIds.contains(platform.id);
//                       return FilterChip(
//                         label: Text(platform.name),
//                         labelStyle: TextStyle(
//                             color: isSelected ? Colors.white : Colors.black),
//                         selected: isSelected,
//                         selectedColor: Colors.black,
//                         checkmarkColor: Colors.white,
//                         onSelected: (bool value) {
//                           setState(() {
//                             if (isSelected) {
//                               selectedPlatformIds.remove(platform.id);
//                             } else {
//                               selectedPlatformIds.add(platform.id);
//                             }
//                           });
//                           print('Selected Platform IDs: $selectedPlatformIds');
//                         },
//                       );
//                     }).toList(),
//                   ),
//                   // buildPerformanceSelectionWidget(languagesList2),
//                   const SizedBox(height: 20),
//                   const Row(
//                             children: [
//                               Icon(
//                                 Icons.link,
//                                 color: Colors.amber,
//                               ),
//                               SizedBox(
//                                 width: 10,
//                               ),
//                               Text('Reference Link'),
//                             ],
//                           ),
//                           const SizedBox(
//                             height: 10,
//                           ),

// //                           TextField(
// //   controller: _referenceController,
// //   keyboardType: TextInputType.url, // Optional: Shows URL-friendly keyboard
// //   decoration: InputDecoration(
// //     contentPadding: const EdgeInsets.symmetric(
// //         vertical: 8.0,
// //         horizontal: 12.0), // Adjust vertical and horizontal padding
// //     border: OutlineInputBorder(
// //       borderRadius: BorderRadius.circular(
// //           8.0), // Adjust border radius
// //       borderSide: const BorderSide(color: Colors.grey),
// //     ),
// //     enabledBorder: OutlineInputBorder(
// //       borderRadius: BorderRadius.circular(8.0),
// //       borderSide: BorderSide(
// //           color: Colors.grey.withOpacity(0.5)), // Adjust border color and opacity
// //     ),
// //     focusedBorder: OutlineInputBorder(
// //       borderRadius: BorderRadius.circular(8.0),
// //       borderSide:
// //           const BorderSide(color: Colors.blue), // Adjust focused border color
// //     ),
// //     errorText: _isValidURL
// //         ? null
// //         : 'Please enter a valid http or https link', // Show error message
// //   ),
// //   onChanged: (value) {
// //     setState(() {
// //       _isValidURL = _validateURL(value); // Validate the input
// //     });
// //   },
// // ),

//                           TextField(
//                             controller: _referenceController,
//                             decoration: InputDecoration(
//                               labelText: 'URL',
//                               errorText: _isValidURL
//                                   ? null
//                                   : 'Invalid URL', // Show error message if invalid
//                               border: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(8.0),
//                                 borderSide:
//                                     const BorderSide(color: Colors.grey),
//                               ),
//                               focusedBorder: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(8.0),
//                                 borderSide:
//                                     const BorderSide(color: Colors.blue),
//                               ),
//                             ),
//                             keyboardType: TextInputType.url,
//                             onChanged: (value) {
//                               setState(() {
//                                 _isValidURL = _validateURL(
//                                     value); // Validate URL on change
//                               });
//                             },
//                           ),
//                   // const Row(
//                   //   children: [
//                   //     Icon(
//                   //       Icons.link,
//                   //       color: Colors.amber,
//                   //     ),
//                   //     SizedBox(
//                   //       width: 10,
//                   //     ),
//                   //     Text('Reference Link'),
//                   //   ],
//                   // ),
//                   // const SizedBox(
//                   //   height: 10,
//                   // ),
//                   // TextField(
//                   //   controller: _referenceController,
//                   //   decoration: InputDecoration(
//                   //     contentPadding: const EdgeInsets.symmetric(
//                   //         vertical: 8.0,
//                   //         horizontal:
//                   //             12.0), // Adjust vertical and horizontal padding
//                   //     border: OutlineInputBorder(
//                   //       borderRadius:
//                   //           BorderRadius.circular(8.0), // Adjust border radius
//                   //       borderSide: const BorderSide(color: Colors.grey),
//                   //     ),
//                   //     enabledBorder: OutlineInputBorder(
//                   //       borderRadius: BorderRadius.circular(8.0),
//                   //       borderSide: BorderSide(
//                   //           color: Colors.grey.withOpacity(
//                   //               0.5)), // Adjust border color and opacity
//                   //     ),
//                   //     focusedBorder: OutlineInputBorder(
//                   //       borderRadius: BorderRadius.circular(8.0),
//                   //       borderSide: const BorderSide(
//                   //           color: Colors.blue), // Adjust focused border color
//                   //     ),
//                   //   ),
//                   // ),
//                   const SizedBox(height: 15),
//                   Center(
//                     child: ElevatedButton(
//                       onPressed: () {
//                         _updateProfile();
//                         // Print selected languages and performances
//                         print('Selected Languages: $selectedLanguages');
//                         print('Selected Performances: $selectedPerformances');
//                       },
//                       child: Text(
//                         'Save',
//                         style: TextStyle(color: Colors.white),
//                       ),
//                       style: ElevatedButton.styleFrom(
//                           backgroundColor: Colors.black),
//                     ),
//                   ),
//                   const SizedBox(
//                     height: 30,
//                   )
//                 ],
//               ),
//             );
//           } else {
//             return const Center(child: Text('No data available'));
//           }
//         },
//       ),
//     );
//   }
// }

// class LanguageSelectionWidget extends StatelessWidget {
//   final List<String> items;
//   final List<String> selectedList;
//   final Function(String) onSelectionChanged;

//   const LanguageSelectionWidget({
//     Key? key,
//     required this.items,
//     required this.selectedList,
//     required this.onSelectionChanged,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return Wrap(
//       spacing: 8.0,
//       children: items.map((item) {
//         final isSelected = selectedList.contains(item);
//         return GestureDetector(
//           onTap: () => onSelectionChanged(item),
//           child: Chip(
//             label: Text(
//               item,
//               style: TextStyle(
//                 color: isSelected ? Colors.white : Colors.black,
//               ),
//             ),
//             backgroundColor: isSelected ? Colors.blue : Colors.grey[300],
//           ),
//         );
//       }).toList(),
//     );
//   }
// }
