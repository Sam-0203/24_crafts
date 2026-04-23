import 'dart:io';

import 'package:casting/pages/apiservice/apiservices_artist.dart';
import 'package:casting/pages/apiservice/apiservices_categories.dart';
import 'package:casting/pages/artistscreens/profile_screen.dart';
import 'package:casting/pages/model/artistmodel/get_artist_data.dart';
import 'package:casting/pages/model/intrest_category_data.dart';
import 'package:casting/pages/model/languages_data.dart';
import 'package:casting/utils/app_loadbar.dart';
import 'package:casting/utils/snackbar.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';

class EditAtributes extends StatefulWidget {
  const EditAtributes({Key? key}) : super(key: key);

  @override
  _EditAtributesState createState() => _EditAtributesState();
}

class _EditAtributesState extends State<EditAtributes> {
  late Future<GetArtistData> futureProfileData;

  List<Intrests> intrestList = [];
  List<Language> languageList = [];
  List<int> selectedLanguageIds = [];
  List<int> selectedIntrestIds = [];

  final ImagePicker _picker = ImagePicker();
  XFile? _selectedImage;

  final List<String> genders = ['male', 'female', 'other'];
  final List<String> genderImages = [
    'assets/icons/male.svg',
    'assets/icons/female.svg',
    'assets/icons/other.svg',
  ];

  int selectedGenderIndex = -1;
  String selectedGender = '';

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _aboutController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _contactController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _certificationController =
      TextEditingController();
  final TextEditingController _referenceController = TextEditingController();

  bool _isValidURL = true;
  bool _isProgressVisible = false;

  double _age = 0;
  double _height = 0;
  double _weight = 0;

  @override
  void initState() {
    super.initState();
    fetchLists();
    futureProfileData = fetchProfileData();
  }

  Future<void> fetchLists() async {
    try {
      final interests = await ApiServicesCategories().fetchIntrests();
      final languages = await ApiServicesCategories().fetchLanguage();
      if (mounted) {
        setState(() {
          intrestList = interests;
          languageList = languages;
        });
      }
    } catch (e) {
      debugPrint("Error fetching interests/languages: $e");
    }
  }

  Future<GetArtistData> fetchProfileData() async {
    final artistToken = await StorageUtil.getToken('artist');
    final apiService = ApiServicesArtist();
    final profileData = await apiService.getProfile('Token $artistToken');

    if (mounted) {
      setState(() {
        _nameController.text = profileData.fullname ?? '';
        _aboutController.text = profileData.bio ?? '';
        _emailController.text = profileData.email ?? '';
        _contactController.text = profileData.mobile ?? '';
        _locationController.text = profileData.location ?? '';
        _certificationController.text = profileData.certifications ?? '';
        _referenceController.text = profileData.references ?? '';
        _age = double.tryParse(profileData.age ?? '') ?? 0;
        _height = double.tryParse(profileData.height) ?? 0;
        _weight = double.tryParse(profileData.weight ?? '') ?? 0;
        selectedGender = profileData.gender ?? '';
        selectedGenderIndex = genders.indexOf(selectedGender.toLowerCase());
        selectedLanguageIds =
            profileData.languages.map((l) => l.id).toList();
        selectedIntrestIds =
            profileData.interests.map((i) => i.id).toList();
        if (profileData.profilePic.contains('.png')) {
          _selectedImage = XFile(profileData.profilePic);
        }
      });
    }

    return profileData;
  }

  bool _validateURL(String value) {
    if (value.isEmpty) return true;
    final urlPattern = r'^(http|https):\/\/[^\s$.?#].[^\s]*$';
    return RegExp(urlPattern, caseSensitive: false).hasMatch(value);
  }

  void selectGender(int index) {
    setState(() {
      selectedGenderIndex = index;
      selectedGender = genders[index];
    });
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
            onTap: () async {
              Navigator.pop(context);
              final pickedFile = await _picker.pickImage(
                source: ImageSource.gallery,
                imageQuality: 60,        // ⭐ KEY
                maxWidth: 1080,          // ⭐ KEY
                maxHeight: 1080,         // ⭐ KEY
              );
              if (pickedFile != null) {
                setState(() => _selectedImage = pickedFile);
              }
            },
          ),
          ListTile(
            leading: const Icon(Icons.photo_camera),
            title: const Text('Camera'),
            onTap: () async {
              Navigator.pop(context);
              final pickedFile = await _picker.pickImage(
                source: ImageSource.camera,
                imageQuality: 60,        // ⭐ KEY
                maxWidth: 1080,          // ⭐ KEY
                maxHeight: 1080,         // ⭐ KEY
              );
              if (pickedFile != null) {
                setState(() => _selectedImage = pickedFile);
              }
            },
          ),
        ],
      ),
    ),
  );
}


  // void _showImagePickerDialog() {
  //   showModalBottomSheet(
  //     context: context,
  //     builder: (_) => SafeArea(
  //       child: Wrap(
  //         children: [
  //           ListTile(
  //             leading: const Icon(Icons.photo_library),
  //             title: const Text('Gallery'),
  //             onTap: () async {
  //               Navigator.pop(context);
  //               final pickedFile =
  //                   await _picker.pickImage(source: ImageSource.gallery);
  //               if (pickedFile != null) {
  //                 setState(() => _selectedImage = pickedFile);
  //               }
  //             },
  //           ),
  //           ListTile(
  //             leading: const Icon(Icons.photo_camera),
  //             title: const Text('Camera'),
  //             onTap: () async {
  //               Navigator.pop(context);
  //               final pickedFile =
  //                   await _picker.pickImage(source: ImageSource.camera);
  //               if (pickedFile != null) {
  //                 setState(() => _selectedImage = pickedFile);
  //               }
  //             },
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }

  Future<void> _pickPdfFile() async {
    try {
      setState(() => _isProgressVisible = true);
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg'],
      );
      if (result?.files.single.path != null) {
        final filePath = result!.files.single.path!;
        _certificationController.text = filePath;
        final apiService = ApiServicesArtist();
        final artistToken = await StorageUtil.getToken('artist');
        await apiService.updateCertificate(
            context, 'Token $artistToken', XFile(filePath));
      }
    } catch (e) {
      debugPrint("Error picking file: $e");
    } finally {
      if (mounted) setState(() => _isProgressVisible = false);
    }
  }

  Future<void> _updateProfile() async {
    if (_nameController.text.isEmpty) return showCustomSnackBar(context, 'Enter name');
    if (_age <= 0 || _age > 100) return showCustomSnackBar(context, 'Enter valid age');
    if (_height <= 0) return showCustomSnackBar(context, 'Enter valid height');
    if (_weight <= 0) return showCustomSnackBar(context, 'Enter valid weight');
    if (_aboutController.text.isEmpty) return showCustomSnackBar(context, 'Enter bio');
    if (_locationController.text.isEmpty) return showCustomSnackBar(context, 'Enter location');
    if (_contactController.text.length != 10) return showCustomSnackBar(context, 'Enter valid mobile');
    if (!_isValidURL) return;

    final updatedData = {
      'fullname': _nameController.text,
      'age': _age.toString(),
      'height': _height.toString(),
      'weight': _weight.toString(),
      'bio': _aboutController.text,
      'email': _emailController.text,
      'mobile': _contactController.text,
      'location': _locationController.text,
      'references': _referenceController.text,
      'gender': selectedGender,
      'intersts': selectedIntrestIds,
      'languages': selectedLanguageIds,
    };

    try {
      final artistToken = await StorageUtil.getToken('artist');
      await ApiServicesArtist().updateProfile(context, 'Token $artistToken', updatedData);
      if (_selectedImage != null) {
        await ApiServicesArtist().updateProfilePicture(
            context, 'Token $artistToken', _selectedImage!);
      }
      showCustomSnackBar(context, 'Profile updated successfully');
      setState(() => futureProfileData = fetchProfileData());
      Navigator.pushReplacement(context,
          MaterialPageRoute(builder: (_) => const ProfileScreen()));
    } catch (e) {
      showCustomSnackBar(context, 'Failed to update profile: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('About Me', style: TextStyle(fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () =>
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const ProfileScreen())),
        ),
      ),
      body: FutureBuilder<GetArtistData>(
        future: futureProfileData,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: const AppLoadbar());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData) {
            return const Center(child: Text('No data available'));
          }

          final profile = snapshot.data!;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Stack(
                    children: [
                      CircleAvatar(
                        radius: 60,
                        backgroundColor: Colors.grey[200],
                        backgroundImage: _selectedImage != null
                            ? FileImage(File(_selectedImage!.path))
                            : profile.profilePic != null
                                ? NetworkImage(profile.profilePic) as ImageProvider
                                : null,
                        child: _selectedImage == null && profile.profilePic == null
                            ? SvgPicture.asset('assets/icons/user_icon.svg', width: 60, height: 60)
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: CircleAvatar(
                          radius: 15,
                          backgroundColor: Colors.blue,
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            icon: const Icon(Icons.camera_alt, size: 20, color: Colors.white),
                            onPressed: _showImagePickerDialog,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  maxLength: 30,
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Full Name'),
                ),
                const SizedBox(height: 20),
                Text('Gender', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(genders.length, (index) {
                    final isSelected = selectedGenderIndex == index;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: GestureDetector(
                        onTap: () => selectGender(index),
                        child: CircleAvatar(
                          radius: 30,
                          backgroundColor: isSelected ? Colors.amber : Colors.grey[300],
                          child: SvgPicture.asset(genderImages[index], width: 27, height: 27),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 20),
                _buildTextField(_aboutController, 'Bio', maxLines: 3),
                const SizedBox(height: 20),
                _buildTextField(_emailController, 'Email', keyboardType: TextInputType.emailAddress),
                const SizedBox(height: 20),
                _buildTextField(_contactController, 'Contact', maxLength: 10, keyboardType: TextInputType.phone, enabled: false),
                const SizedBox(height: 20),
                _buildTextField(_locationController, 'Location', maxLength: 15),
                const SizedBox(height: 20),
                _buildSlider('Age', _age, 0, 100, (v) => setState(() => _age = v)),
                _buildSlider('Height', _height, 0, 250, (v) => setState(() => _height = v), unit: 'cm'),
                _buildSlider('Weight', _weight, 0, 150, (v) => setState(() => _weight = v), unit: 'kg'),
                const SizedBox(height: 20),
                _buildFilterChipSection('Interests', intrestList, selectedIntrestIds),
                const SizedBox(height: 20),
                _buildFilterChipSection('Languages', languageList, selectedLanguageIds),
                const SizedBox(height: 20),
                _buildFilePicker('Certifications', _certificationController, _pickPdfFile),
                const SizedBox(height: 20),
                _buildTextField(_referenceController, 'Reference URL', keyboardType: TextInputType.url, errorText: !_isValidURL ? 'Invalid URL' : null, onChanged: (v) => setState(() => _isValidURL = _validateURL(v))),
                const SizedBox(height: 20),
                Center(
                  child: ElevatedButton(
                    onPressed: _isValidURL ? _updateProfile : null,
                    child: const Text('Update Profile', style: TextStyle(color: Colors.white),),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.black),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label,
      {int? maxLength, int maxLines = 1, TextInputType keyboardType = TextInputType.text, bool enabled = true, String? errorText, Function(String)? onChanged}) {
    return TextField(
      controller: controller,
      maxLength: maxLength,
      maxLines: maxLines,
      keyboardType: keyboardType,
      enabled: enabled,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        errorText: errorText,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  Widget _buildSlider(String label, double value, double min, double max, Function(double) onChanged, {String unit = ''}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label: ${value.toInt()} $unit'),
        Slider(
          value: value,
          min: min,
          max: max,
          activeColor: Colors.black,
          thumbColor: Colors.amber,
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildFilterChipSection(
  String label,
  List<dynamic> items,
  List<int> selectedIds,
) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        label,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 10),

      GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: items.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,          // ⭐ number of columns
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 3,        // ⭐ width / height (chip look)
        ),
        itemBuilder: (context, index) {
          final item = items[index];
          final isSelected = selectedIds.contains(item.id);

          return FilterChip(
            label: Center(child: Text(item.name)),
            selected: isSelected,
            selectedColor: Colors.black,
            checkmarkColor: Colors.white,
            labelStyle: TextStyle(
              color: isSelected ? Colors.white : Colors.black,
            ),
            onSelected: (_) {
              setState(() {
                isSelected
                    ? selectedIds.remove(item.id)
                    : selectedIds.add(item.id);
              });
            },
          );
        },
      ),
    ],
  );
}


  // Widget _buildFilterChipSection(String label, List<dynamic> items, List<int> selectedIds) {
  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
  //       const SizedBox(height: 10),
  //       Wrap(
  //         spacing: 10,
  //         children: items.map((item) {
  //           final isSelected = selectedIds.contains(item.id);
  //           return FilterChip(
  //             label: Text(item.name),
  //             selected: isSelected,
  //             selectedColor: Colors.black,
  //             checkmarkColor: Colors.white,
  //             labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black),
  //             onSelected: (_) {
  //               setState(() {
  //                 isSelected ? selectedIds.remove(item.id) : selectedIds.add(item.id);
  //               });
  //             },
  //           );
  //         }).toList(),
  //       ),
  //     ],
  //   );
  // }

  Widget _buildFilePicker(String label, TextEditingController controller, Function onTap) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.document_scanner_sharp, color: Colors.amber),
            const SizedBox(width: 10),
            Text(label),
          ],
        ),
        const SizedBox(height: 10),
        TextField(
          controller: controller,
          readOnly: true,
          onTap: () => onTap(),
          decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(8))),
        ),
        if (_isProgressVisible) ...[
          const SizedBox(height: 8),
          LinearProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Colors.amber)),
        ]
      ],
    );
  }
}

// class EditAtributes extends StatefulWidget {
//   const EditAtributes({Key? key}) : super(key: key);

//   @override
//   _EditAtributesState createState() => _EditAtributesState();
// }

// class _EditAtributesState extends State<EditAtributes> {
//   late Future<GetArtistData> futureProfileData;

//   List<Intrests> intrestList = [];
//   List<Language> languageList = [];
//   List<String> selectedInterests = [];
//   List<String> selectedLanguages = [];
//   List<int> selectedLanguageIds = [];
//   List<int> selectedIntrestIds = [];

//   final ImagePicker _picker = ImagePicker();
//   XFile? _selectedImage;

//   List<String> genders = ['male', 'female', 'other'];
//   List<String> imagePaths = [
//     'assets/icons/male.svg',
//     'assets/icons/female.svg',
//     'assets/icons/other.svg',
//   ];

//   List<String> imageStrings = ['Male', 'Female', 'Other'];

//   int selectedIndex = -1;
//   String selectedGender = '';

//   final TextEditingController _nameController = TextEditingController();
//   final TextEditingController _aboutController = TextEditingController();
//   final TextEditingController _emailController = TextEditingController();
//   final TextEditingController _contactController = TextEditingController();
//   final TextEditingController _locationController = TextEditingController();
//   final TextEditingController _certificationController =
//       TextEditingController();
//   final TextEditingController _referenceController = TextEditingController();
//   bool _isValidURL = true;
//   bool _isProgressVisible = false;

//   double _age = 0;
//   double _height = 0;
//   double _weight = 0;

//   @override
//   void initState() {
//     super.initState();
//     fetchList();
//     futureProfileData = fetchProfileData();
//   }

//   bool _validateURL(String value) {
//     if (value.isEmpty) {
//       return true; // Allow empty input
//     }
//     final urlPattern = r'^(http|https):\/\/[^\s$.?#].[^\s]*$';
//     return RegExp(urlPattern, caseSensitive: false).hasMatch(value);
//   }

//   void fetchList() async {
//     try {
//       List<Intrests> interests = await ApiServicesCategories().fetchIntrests();
//       List<Language> languages = await ApiServicesCategories().fetchLanguage();
//       setState(() {
//         intrestList = interests;
//         languageList = languages;
//       });
//     } catch (e) {
//       print("Error fetching interests: $e");
//     }
//   }

//   Future<GetArtistData> fetchProfileData() async {
//     final artistToken = await StorageUtil.getToken('artist');
//     final apiService = ApiServicesArtist();
//     final profileData = await apiService.getProfile('Token $artistToken');

//     setState(() {
//       _nameController.text = profileData.fullname ?? '';
//       _aboutController.text = profileData.bio ?? '';
//       _emailController.text = profileData.email ?? '';
//       _contactController.text = profileData.mobile ?? '';
//       _locationController.text = profileData.location ?? '';
//       _certificationController.text = profileData.certifications ?? '';
//       _referenceController.text = profileData.references ?? '';
//       _age = double.tryParse(profileData.age ?? '') ?? 5;
//       _height = double.tryParse(profileData.height) ?? 70;
//       _weight = double.tryParse(profileData.weight ?? '') ?? 30;
//       selectedGender = profileData.gender ?? '';

//       // _age = profileData.data.age.toDouble() ?? 5;
//       // _height = profileData.data.height?.toDouble() ?? 70;
//       // _weight = profileData.data.weight?.toDouble() ?? 30;
//       selectedGender = profileData.gender ?? '';
//       selectedIndex = genders.indexOf(selectedGender.toLowerCase());

//       // Set selectedLanguageIds based on profileData
//       selectedLanguageIds =
//           profileData.languages.map((language) => language.id).toList();
//       selectedIntrestIds =
//           profileData.interests.map((Intrests) => Intrests.id).toList();

//       // Set _selectedImage if profileData.profilePic is an image file
//       if (profileData.profilePic.contains('.png')) {
//         _selectedImage = XFile(profileData.profilePic);
//       }
//     });
//     return profileData;
//   }

//   void _updateProfile() async {
//     print('Update profile button pressed');
//     final apiService = ApiServicesArtist();

//     List<int> languageIds = selectedLanguageIds ?? [];
//     List<int> interestIds = selectedIntrestIds ?? [];

//     if (_nameController.text.isEmpty) {
//       showCustomSnackBar(context, 'Please enter your name');
//       return;
//     }

//     if (_age <= 0 || _age > 100) {
//       showCustomSnackBar(context, 'Please enter a valid age');
//       return;
//     }

//     if (_height <= 0) {
//       showCustomSnackBar(context, 'Please enter a valid height');
//       return;
//     }

//     if (_weight <= 0) {
//       showCustomSnackBar(context, 'Please enter a valid weight');
//       return;
//     }

//     if (_aboutController.text.isEmpty) {
//       showCustomSnackBar(context, 'Please enter a bio');
//       return;
//     }

//     if (_locationController.text.isEmpty) {
//       showCustomSnackBar(context, 'Please enter your location');
//       return;
//     }

//     if (_contactController.text.length != 10) {
//       showCustomSnackBar(context, 'Please enter valid mobile number');
//     }

//     if (_isValidURL) {
//       // Your update logic goes here
//       print("Profile updated with valid URL: ${_referenceController.text}");
//       // Show success message
//       // ScaffoldMessenger.of(context).showSnackBar(
//       //   SnackBar(content: Text('Profile updated successfully!')),
//       // );
//     }

//     final updatedData = {
//       'fullname': _nameController.text,
//       'age': _age.toString(),
//       'height': _height.toString(),
//       'weight': _weight.toString(),
//       'bio': _aboutController.text,
//       'email': _emailController.text,
//       'mobile': _contactController.text,
//       'location': _locationController.text,
//       'references': _referenceController.text,
//       'gender': selectedGender,
//       'intersts': interestIds,
//       'languages': languageIds,
//     };

//     print('Updated Data: $updatedData');

//     final artistToken = await StorageUtil.getToken('artist');

//     try {
//       final updatedProfile = await apiService.updateProfile(
//           context, 'Token $artistToken', updatedData);

//       print('Update Response: $updatedProfile');

//       if (_selectedImage != null) {
//         final profilePicUpdateResponse = await apiService.updateProfilePicture(
//           context,
//           'Token $artistToken',
//           _selectedImage!,
//         );
//         print(
//             'Profile picture updated successfully: ${profilePicUpdateResponse.status}');
//       }

//       setState(() {
//         futureProfileData = fetchProfileData();
//       });
//       Navigator.of(context).pushReplacement(
//         MaterialPageRoute(builder: (context) => const ProfileScreen()),
//       );

//       // Navigator.push(
//       //   context,
//       //   MaterialPageRoute(builder: (context) => const ProfileScreen()),
//       // );
//       showCustomSnackBar(context, 'Profile updated successfully');
//       print('Profile updated successfully');
//     } catch (e) {
//       print('Error updating profile: $e');
//       showCustomSnackBar(context, 'Failed to update profile: $e');
//     }
//   }

//   void selectGender(int index) {
//     setState(() {
//       selectedIndex = index;
//       selectedGender = genders[index];
//     });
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

//   void toggleSelection(List<String> list, String item) {
//     setState(() {
//       list.contains(item) ? list.remove(item) : list.add(item);
//     });
//   }

//   Future<void> _pickPdfFile() async {
//     try {
//       FilePickerResult? result = await FilePicker.platform.pickFiles(
//         type: FileType.custom,
//         allowedExtensions: ['pdf', 'jpg', 'jpeg'], // Allow multiple file types
//       );

//       setState(() {
//         _isProgressVisible = true;
//       });

//       // Wait for 3 seconds before hiding the progress bar
//       await Future.delayed(Duration(seconds: 3));

//       if (result != null &&
//           result.files.isNotEmpty &&
//           result.files.single.path != null) {
//         String filePath = result.files.single.path!;
//         print('Selected file path: $filePath');

//         // Update certificate file path in the text field
//         setState(() {
//           _certificationController.text = filePath;
//         });

//         final apiService = ApiServicesArtist();
//         final artistToken = await StorageUtil.getToken('artist');

//         // Create an instance of XFile
//         final certificateFile = XFile(filePath);

//         // Call the API to update the certificate
//         await apiService.updateCertificate(
//           context,
//           'Token $artistToken',
//           certificateFile,
//         );
//         setState(() {
//           _isProgressVisible = false;
//         });
//       } else {
//         // Handle case where no file was picked or path is null
//         print('No file selected or file path is null');
//       }
//     } catch (e) {
//       print('Error picking file: $e');
//       // Handle error as needed
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         titleSpacing: 0,
//         title: GestureDetector(
//           onTap: () {
//             Navigator.of(context)
//                 .push(MaterialPageRoute(builder: (context) => ProfileScreen()));
//           },
//           child: const Text(
//             'About Me',
//             style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
//           ),
//         ),
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back),
//           onPressed: () {
//             Navigator.of(context).push(
//                 MaterialPageRoute(builder: (context) => const ProfileScreen()));
//           },
//         ),
//       ),
//       body: FutureBuilder<GetArtistData>(
//         future: futureProfileData,
//         builder: (context, snapshot) {
//           if (snapshot.connectionState == ConnectionState.waiting) {
//             return const Center(child: CircularProgressIndicator());
//           } else if (snapshot.hasError) {
//             return Center(child: Text('Error: ${snapshot.error}'));
//           } else if (snapshot.hasData) {
//             final profile = snapshot.data!;

//             return SingleChildScrollView(
//               child: Padding(
//                 padding: const EdgeInsets.all(16.0),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     const SizedBox(height: 20),
//                     Center(
//                       child: Column(
//                         children: [
//                           Stack(
//                             children: [
//                               SizedBox(
//                                 width: 120,
//                                 height: 120,                           
//                                 child: ClipRRect(
//                                   borderRadius: BorderRadius.circular(100),
//                                   child: _selectedImage != null
//                                       ? Image.file(
//                                           File(_selectedImage!.path),
//                                           fit: BoxFit.cover,
//                                         )
//                                       : profile.profilePic != null
//                                           ? Image.network(
//                                               profile.profilePic,
//                                               fit: BoxFit.cover,
//                                             )
//                                           : Image.asset(
//                                               'assets/icons/user_icon.svg',
//                                               height: 60,
//                                               width: 60,
//                                             ),
//                                 ),
//                               ),
//                               Positioned(
//                                 bottom: 0,
//                                 right: 0,
//                                 child: Container(
//                                   height: 30,
//                                   width: 30,
//                                   decoration: const BoxDecoration(
//                                     color: Colors.blue,
//                                     shape: BoxShape.circle,
//                                   ),
//                                   child: GestureDetector(
//                                     onTap: _showImagePickerDialog,
//                                     child: const Icon(
//                                       Icons.camera_alt,
//                                       color: Colors.white,
//                                       size: 20,
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             ],
//                           ),
//                           Padding(
//                             padding: const EdgeInsets.all(12.0),
//                             child: TextField(
//                               maxLength: 30,
//                               controller: _nameController,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     Padding(
//                       padding: const EdgeInsets.symmetric(
//                           vertical: 12.0, horizontal: 12),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           const Text(
//                             'Gender',
//                             style: TextStyle(
//                                 fontSize: 16, fontWeight: FontWeight.bold),
//                           ),
//                           const SizedBox(height: 20),
//                           Row(
//                             crossAxisAlignment: CrossAxisAlignment.center,
//                             mainAxisAlignment: MainAxisAlignment.center,
//                             children: List.generate(3, (index) {
//                               return Padding(
//                                 padding:
//                                     const EdgeInsets.symmetric(horizontal: 8.0),
//                                 child: GestureDetector(
//                                   onTap: () {
//                                     selectGender(index);
//                                   },
//                                   child: CircleAvatar(
//                                     radius: 30,
//                                     backgroundColor: selectedIndex == index
//                                         ? Colors.amber
//                                         : Colors.white,
//                                     child: CircleAvatar(
//                                       backgroundColor: Colors.white,
//                                       foregroundColor: Colors.white,
//                                       child:
//                                           SvgPicture.asset(imagePaths[index]),
//                                       // AssetImage(imagePaths[index]),
//                                       radius: 27,
//                                     ),
//                                   ),
//                                 ),
//                               );
//                             }),
//                           ),
//                           const SizedBox(height: 25),
//                           TextField(
//                             controller: _aboutController,
//                             decoration: InputDecoration(
//                               labelText: 'Bio',
//                               border: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(
//                                     8.0), // Adjust the value as needed
//                               ),
//                             ),
//                             maxLines: 3, // Set maximum lines to 3
//                             onChanged: (value) {},
//                           ),
//                           const SizedBox(height: 20),
//                           TextField(
//                             controller: _emailController,
//                             maxLength: 30,
//                             decoration: const InputDecoration(
//                               labelText: 'Email',
//                             ),
//                             keyboardType: TextInputType.emailAddress,
//                           ),
//                           const SizedBox(height: 20),
//                           TextField(
//                               maxLength: 10,
//                               controller: _contactController,
//                               decoration: const InputDecoration(
//                                   labelText: 'Contact', counterText: ''),
//                               keyboardType: TextInputType.phone,
//                               enabled: false),
//                           const SizedBox(height: 20),
//                           TextField(
//                             maxLength: 15,
//                             controller: _locationController,
//                             decoration: const InputDecoration(
//                                 labelText: 'Location', counterText: ''),
//                           ),
//                           const SizedBox(height: 20),
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               Text('Age: ${_age.toInt()}'),
//                               Slider(
//                                 activeColor: Colors.black,
//                                 thumbColor:
//                                     const Color.fromARGB(255, 172, 156, 15),
//                                 value: _age,
//                                 min: 0,
//                                 max: 100,
//                                 onChanged: (value) {
//                                   setState(() {
//                                     _age = value;
//                                   });
//                                 },
//                               ),
//                             ],
//                           ),
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               Text('Height: ${_height.toInt()} cm'),
//                               Slider(
//                                 activeColor: Colors.black,
//                                 thumbColor:
//                                     const Color.fromARGB(255, 172, 156, 15),
//                                 value: _height,
//                                 min: 0,
//                                 max: 250,
//                                 onChanged: (value) {
//                                   setState(() {
//                                     _height = value;
//                                   });
//                                 },
//                               ),
//                             ],
//                           ),
//                           Row(
//                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                             children: [
//                               Text('Weight: ${_weight.toInt()} kg'),
//                               Slider(
//                                 activeColor: Colors.black,
//                                 thumbColor:
//                                     const Color.fromARGB(255, 172, 156, 15),
//                                 value: _weight,
//                                 min: 0,
//                                 max: 150,
//                                 onChanged: (value) {
//                                   setState(() {
//                                     _weight = value;
//                                   });
//                                 },
//                               ),
//                             ],
//                           ),
//                           const SizedBox(height: 20),
//                           const Text(
//                             'Interests',
//                             style: TextStyle(
//                                 fontSize: 16, fontWeight: FontWeight.bold),
//                           ),
//                           Wrap(
//                             spacing: 10.0,
//                             children: intrestList.map((Intrests interest) {
//                               bool isSelected =
//                                   selectedIntrestIds.contains(interest.id);
//                               return FilterChip(
//                                 label: Text(interest.name),
//                                 labelStyle: TextStyle(
//                                     color: isSelected
//                                         ? Colors.white
//                                         : Colors.black),
//                                 selected: isSelected,
//                                 selectedColor: Colors.black,
//                                 checkmarkColor: Colors.white,
//                                 onSelected: (bool value) {
//                                   setState(() {
//                                     if (isSelected) {
//                                       selectedIntrestIds.remove(interest.id);
//                                     } else {
//                                       selectedIntrestIds.add(interest.id);
//                                     }
//                                   });
//                                   print(
//                                       'Selected intrests IDs: $selectedIntrestIds');
//                                 },
//                               );
//                             }).toList(),
//                           ),
//                           const SizedBox(height: 20),
//                           const Text(
//                             'Languages',
//                             style: TextStyle(
//                                 fontSize: 16, fontWeight: FontWeight.bold),
//                           ),
//                           Wrap(
//                             spacing: 10.0,
//                             children: languageList.map((language) {
//                               bool isSelected =
//                                   selectedLanguageIds.contains(language.id);
//                               return FilterChip(
//                                 label: Text(language.name),
//                                 labelStyle: TextStyle(
//                                     color: isSelected
//                                         ? Colors.white
//                                         : Colors.black),
//                                 selected: isSelected,
//                                 selectedColor: Colors.black,
//                                 checkmarkColor: Colors.white,
//                                 onSelected: (bool value) {
//                                   setState(() {
//                                     if (isSelected) {
//                                       selectedLanguageIds.remove(language.id);
//                                     } else {
//                                       selectedLanguageIds.add(language.id);
//                                     }
//                                   });
//                                   print(
//                                       'Selected Language IDs: $selectedLanguageIds');
//                                 },
//                               );
//                             }).toList(),
//                           ),
//                           const SizedBox(height: 20),
//                           const Row(
//                             children: [
//                               Icon(
//                                 Icons.document_scanner_sharp,
//                                 color: Colors.amber,
//                               ),
//                               SizedBox(
//                                 width: 10,
//                               ),
//                               Text('Certifications'),
//                             ],
//                           ),
//                           const SizedBox(
//                             height: 10,
//                           ),
//                           TextField(
//                             controller: _certificationController,
//                             readOnly: true, // Make the TextField read-only
//                             decoration: InputDecoration(
//                               contentPadding: const EdgeInsets.symmetric(
//                                   vertical: 8.0,
//                                   horizontal:
//                                       12.0), // Adjust vertical and horizontal padding
//                               border: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(
//                                     8.0), // Adjust border radius
//                                 borderSide:
//                                     const BorderSide(color: Colors.grey),
//                               ),
//                               enabledBorder: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(8.0),
//                                 borderSide: BorderSide(
//                                     color: Colors.grey.withOpacity(
//                                         0.5)), // Adjust border color and opacity
//                               ),
//                               focusedBorder: OutlineInputBorder(
//                                 borderRadius: BorderRadius.circular(8.0),
//                                 borderSide: const BorderSide(
//                                     color: Colors
//                                         .blue), // Adjust focused border color
//                               ),
//                             ),
//                             onTap: _pickPdfFile, // Open file picker on tap
//                           ),
//                           const SizedBox(
//                             height: 8,
//                           ),
//                           if (_isProgressVisible) ...[
//                             SizedBox(
//                                 width:
//                                     16), // Add spacing between TextField and progress bar
//                             LinearProgressIndicator(
//                               valueColor: AlwaysStoppedAnimation<Color>(
//                                   const Color.fromRGBO(208, 170, 43,
//                                       1)), // Set your desired color here
//                             ),
//                           ],
//                           const SizedBox(
//                             height: 10,
//                           ),
//                           const Row(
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

//                           const SizedBox(
//                             height: 20,
//                           ),
//                           Center(
//                             child: ElevatedButton(
//                               onPressed: _isValidURL ? _updateProfile : null,
//                               child: Text(
//                                 'Update Profile',
//                                 style: TextStyle(color: Colors.white),
//                               ),
//                               style: ElevatedButton.styleFrom(
//                                   backgroundColor: Colors.black),
//                             ),
//                           ),
//                           const SizedBox(height: 20),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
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
