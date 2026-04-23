import 'dart:io';

import 'package:casting/pages/apiservice/apiservices_artist.dart';
import 'package:casting/pages/apiservice/apiservices_categories.dart';
import 'package:casting/pages/artistscreens/my_drawer_artist.dart';
import 'package:casting/pages/artistscreens/profile_screen.dart';
import 'package:casting/pages/model/artistmodel/get_artist_data.dart';
import 'package:casting/pages/model/artistmodel/update_artist_data.dart';
import 'package:casting/pages/model/intrest_category_data.dart';
import 'package:casting/pages/model/languages_data.dart';
import 'package:casting/utils/app_loadbar.dart';
import 'package:casting/utils/snackbar.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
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
  // Map<String, dynamic>? _originalProfileData;
  late GetArtistData _originalProfileData;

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
        _originalProfileData = profileData;
        _nameController.text = profileData.fullname ?? '';
        _aboutController.text = profileData.bio ?? '';
        _emailController.text = profileData.email ?? '';
        final mobile = profileData.mobile ?? '';
        _contactController.text =
            mobile.startsWith('+91') ? mobile.substring(3) : mobile;
        _locationController.text = profileData.location ?? '';
        _certificationController.text = profileData.certifications ?? '';
        _referenceController.text = profileData.references ?? '';
        _age = double.tryParse(profileData.age ?? '') ?? 0;
        _height = double.tryParse(profileData.height) ?? 0;
        _weight = double.tryParse(profileData.weight ?? '') ?? 0;
        selectedGender = profileData.gender ?? '';
        selectedGenderIndex = genders.indexOf(selectedGender.toLowerCase());
        selectedLanguageIds = profileData.languages.map((l) => l.id).toList();
        selectedIntrestIds = profileData.interests.map((i) => i.id).toList();
        if (profileData.profilePic.contains('.png')) {
          _selectedImage = XFile(profileData.profilePic);
        }
      });
    }

    return profileData;
  }

  bool _isProfileChanged() {
    // Compare text fields
    if (_nameController.text.trim() != (_originalProfileData.fullname ?? ''))
      return true;
    if (_aboutController.text.trim() != (_originalProfileData.bio ?? ''))
      return true;
    if (_emailController.text.trim() != (_originalProfileData.email ?? ''))
      return true;
    if (_contactController.text.trim() !=
        ((_originalProfileData.mobile ?? '').replaceFirst('+91', '')))
      return true;
    if (_locationController.text.trim() !=
        (_originalProfileData.location ?? '')) return true;
    if (_referenceController.text.trim() !=
        (_originalProfileData.references ?? '')) return true;
    if (selectedGender != (_originalProfileData.gender ?? '')) return true;

    // Compare numeric fields
    if (_age != double.tryParse(_originalProfileData.age ?? '')) return true;
    if (_height != double.tryParse(_originalProfileData.height ?? ''))
      return true;
    if (_weight != double.tryParse(_originalProfileData.weight ?? ''))
      return true;

    // Compare list fields as sets (ignore order)
    if (Set.from(selectedIntrestIds)
        .difference(_originalProfileData.interests.map((i) => i.id).toSet())
        .isNotEmpty) return true;
    if (Set.from(selectedLanguageIds)
        .difference(_originalProfileData.languages.map((l) => l.id).toSet())
        .isNotEmpty) return true;

    // Compare image: only check if user actually picked a new image
    if (_selectedImage != null) return true;

    return false; // nothing changed
  }

  // bool _isProfileChanged() {
  //   if (_originalProfileData == null) return true;

  //   final currentData = {
  //     'fullname': _nameController.text,
  //     'age': _age.toString(),
  //     'height': _height.toString(),
  //     'weight': _weight.toString(),
  //     'bio': _aboutController.text,
  //     'email': _emailController.text,
  //     'mobile': _contactController.text,
  //     'location': _locationController.text,
  //     'references': _referenceController.text,
  //     'gender': selectedGender,
  //     'intersts': selectedIntrestIds,
  //     'languages': selectedLanguageIds,
  //   };

  //   return !mapEquals(_originalProfileData, currentData) ||
  //       _selectedImage != null; // image change check
  // }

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
                  imageQuality: 60, // ⭐ KEY
                  maxWidth: 1080, // ⭐ KEY
                  maxHeight: 1080, // ⭐ KEY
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
                  imageQuality: 60, // ⭐ KEY
                  maxWidth: 1080, // ⭐ KEY
                  maxHeight: 1080, // ⭐ KEY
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

  Future<void> _pickPdfFile() async {
    try {
      setState(() => _isProgressVisible = true);
      bool uploaded = false;
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );
      if (result?.files.single.path != null) {
        final filePath = result!.files.single.path!;
        _certificationController.text = filePath;
        final apiService = ApiServicesArtist();
        final artistToken = await StorageUtil.getToken('artist');
        await apiService.updateCertificate(
            context, 'Token $artistToken', XFile(filePath));
        uploaded = true;
      }
      if (uploaded && mounted) {
        showCustomSnackBar(context, 'Certificate uploaded successfully');
      }
    } catch (e) {
      debugPrint("Error picking file: $e");
      if (!mounted) return;
      final message = e.toString().contains('413')
          ? 'Certificate too large. Please upload a smaller file.'
          : 'Failed to upload certificate';
      showCustomSnackBar(context, message);
    } finally {
      if (mounted) setState(() => _isProgressVisible = false);
    }
  }

  Future<void> _updateProfile() async {
    // if (!_isProfileChanged()) {
    //   showCustomSnackBar(context, 'No changes detected');
    //   return; // ✅ skip API call
    // }

    if (_nameController.text.isEmpty)
      return showCustomSnackBar(context, 'Enter name');
    if (_age <= 0 || _age > 100)
      return showCustomSnackBar(context, 'Enter valid age');
    if (_height <= 0) return showCustomSnackBar(context, 'Enter valid height');
    if (_weight <= 0) return showCustomSnackBar(context, 'Enter valid weight');
    if (_aboutController.text.isEmpty)
      return showCustomSnackBar(context, 'Enter bio');
    if (_locationController.text.isEmpty)
      return showCustomSnackBar(context, 'Enter location');
    if (_contactController.text.length != 10)
      return showCustomSnackBar(context, 'Enter valid mobile');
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
      'interests': selectedIntrestIds,
      'intersts':
          selectedIntrestIds, // Backward compatibility with older API key
      'languages': selectedLanguageIds,
    };

    try {
      final artistToken = await StorageUtil.getToken('artist');

      await ApiServicesArtist()
          .updateProfile(context, 'Token $artistToken', updatedData);

      // Save name
      final String updatedName = _nameController.text.trim();
      await StorageUtil.saveArtistName(updatedName);
      ArtistCache.name = updatedName;

      // Upload image
      if (_selectedImage != null) {
        final UpdateArtistData updateResponse =
            await ApiServicesArtist().updateProfilePicture(
          context,
          'Token $artistToken',
          _selectedImage!,
        );

        final String? imageUrl = updateResponse.data.profilePic;

        if (imageUrl != null && imageUrl.isNotEmpty) {
          await StorageUtil.saveArtistProfile(imageUrl);
          ArtistCache.profilePic = imageUrl;
        }
      }

      showCustomSnackBar(context, 'Profile updated successfully');

      // ✅ Correct async handling
      final updatedFuture = fetchProfileData();
      setState(() {
        futureProfileData = updatedFuture;
      });

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const ProfileScreen()),
      );
    } catch (e) {
      showCustomSnackBar(context, 'Failed to update profile: $e');
    }

//     try {
//   final artistToken = await StorageUtil.getToken('artist');

//   await ApiServicesArtist().updateArtistProfileWithImage(
//     context,
//     'Token $artistToken',
//     updatedData,
//     _selectedImage,   // pass null if no image selected
//   );

//   showCustomSnackBar(context, 'Profile updated successfully');

//   setState(() => futureProfileData = fetchProfileData());

//   Navigator.pushReplacement(
//     context,
//     MaterialPageRoute(builder: (_) => const ProfileScreen()),
//   );
// } catch (e) {
//   showCustomSnackBar(context, 'Failed to update profile: $e');
// }

    // try {
    //   final artistToken = await StorageUtil.getToken('artist');
    //   await ApiServicesArtist()
    //       .updateProfile(context, 'Token $artistToken', updatedData);
    //   if (_selectedImage != null) {
    //     await ApiServicesArtist().updateProfilePicture(
    //         context, 'Token $artistToken', _selectedImage!);
    //   }
    //   showCustomSnackBar(context, 'Profile updated successfully');
    //   setState(() => futureProfileData = fetchProfileData());
    //   Navigator.pushReplacement(
    //       context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
    // } catch (e) {
    //   showCustomSnackBar(context, 'Failed to update profile: $e');
    // }

    // try {
    //   final artistToken = await StorageUtil.getToken('artist');

    //   await ApiServicesArtist()
    //       .updateProfile(context, 'Token $artistToken', updatedData);

    //   // 2️⃣ Save name locally
    //   final String updatedName = _nameController.text.trim();
    //   await StorageUtil.saveArtistName(updatedName);
    //   ArtistCache.name = updatedName;

    //   // ---------- IMAGE UPLOAD + SAVE ----------
    //   if (_selectedImage != null) {
    //     // 1️⃣ Upload image & get server response
    //     final UpdateArtistData updateResponse =
    //         await ApiServicesArtist().updateProfilePicture(
    //       context,
    //       'Token $artistToken',
    //       _selectedImage!,
    //     );

    //     // 2️⃣ Get image URL returned by API
    //     final String? imageUrl = updateResponse.data.profilePic;

    //     // 3️⃣ Save locally
    //     if (imageUrl != null && imageUrl.isNotEmpty) {
    //       await StorageUtil.saveArtistProfile(imageUrl);
    //       ArtistCache.profilePic = imageUrl;
    //     }
    //   }

    //   showCustomSnackBar(context, 'Profile updated successfully');
    //   // setState(() => futureProfileData = fetchProfileData());

    //   final updatedFuture = fetchProfileData();
    //   setState(() {
    //     futureProfileData = updatedFuture;
    //   });

    //   Navigator.pushReplacement(
    //     context,
    //     MaterialPageRoute(builder: (_) => const ProfileScreen()),
    //   );
    // } catch (e) {
    //   showCustomSnackBar(context, 'Failed to update profile: $e');
    // }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('About Me',
            style: TextStyle(fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pushReplacement(context,
              MaterialPageRoute(builder: (_) => const ProfileScreen())),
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
            padding: EdgeInsets.fromLTRB(
              16,
              16,
              16,
              16 + MediaQuery.of(context).viewPadding.bottom, // 🔥
            ),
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
                            : NetworkImage(profile.profilePic) as ImageProvider,
                        child:
                            _selectedImage == null && profile.profilePic == null
                                ? SvgPicture.asset('assets/icons/user_icon.svg',
                                    width: 60, height: 60)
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
                            icon: const Icon(Icons.camera_alt,
                                size: 20, color: Colors.white),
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
                  decoration: const InputDecoration(
                      labelText: 'Full Name', counterText: ''),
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
                        onTap: () {
                          FocusManager.instance.primaryFocus?.unfocus();

                          selectGender(index);
                        },
                        child: CircleAvatar(
                          radius: 30,
                          backgroundColor:
                              isSelected ? Colors.amber : Colors.grey[300],
                          child: SvgPicture.asset(genderImages[index],
                              width: 27, height: 27),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 20),
                _buildTextField(_aboutController, 'Bio', maxLines: 3),
                const SizedBox(height: 20),
                _buildTextField(_emailController, 'Email',
                    keyboardType: TextInputType.emailAddress),
                const SizedBox(height: 20),
                _buildTextField(_contactController, 'Contact',
                    maxLength: 13,
                    keyboardType: TextInputType.phone,
                    enabled: false),
                const SizedBox(height: 20),
                _buildTextField(_locationController, 'Location', maxLength: 15),
                const SizedBox(height: 20),
                _buildSlider(
                    'Age', _age, 0, 100, (v) => setState(() => _age = v)),
                _buildSlider('Height', _height, 0, 250,
                    (v) => setState(() => _height = v),
                    unit: 'cm'),
                _buildSlider('Weight', _weight, 0, 200,
                    (v) => setState(() => _weight = v),
                    unit: 'kg'),
                const SizedBox(height: 20),
                _buildFilterChipSection(
                    'Interests', intrestList, selectedIntrestIds),
                const SizedBox(height: 20),
                _buildFilterChipSection(
                    'Languages', languageList, selectedLanguageIds),
                const SizedBox(height: 20),
                _buildFilePicker(
                    'Certifications', _certificationController, _pickPdfFile),
                const SizedBox(height: 20),
                _buildTextField(_referenceController, 'Reference URL',
                    keyboardType: TextInputType.url,
                    errorText: !_isValidURL ? 'Invalid URL' : null,
                    onChanged: (v) =>
                        setState(() => _isValidURL = _validateURL(v))),
                const SizedBox(height: 20),
                Center(
                  child: ElevatedButton(
                    onPressed: _isValidURL ? _updateProfile : null,
                    child: const Text(
                      'Update Profile',
                      style: TextStyle(color: Colors.white),
                    ),
                    style:
                        ElevatedButton.styleFrom(backgroundColor: Colors.black),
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
      {int? maxLength,
      int maxLines = 1,
      TextInputType keyboardType = TextInputType.text,
      bool enabled = true,
      String? errorText,
      Function(String)? onChanged}) {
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

  Widget _buildSlider(String label, double value, double min, double max,
      Function(double) onChanged,
      {String unit = ''}) {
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
          onChangeStart: (_) {
            FocusManager.instance.primaryFocus?.unfocus();
          },
        ),
      ],
    );
  }

  Widget _buildFilterChipSection(
      String label, List<dynamic> items, List<int> selectedIds) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          children: items.map((item) {
            final isSelected = selectedIds.contains(item.id);
            return FilterChip(
              label: Text(item.name),
              selected: isSelected,
              selectedColor: Colors.black,
              checkmarkColor: Colors.white,
              labelStyle:
                  TextStyle(color: isSelected ? Colors.white : Colors.black),
              onSelected: (_) {
                FocusManager.instance.primaryFocus?.unfocus();
                setState(() {
                  isSelected
                      ? selectedIds.remove(item.id)
                      : selectedIds.add(item.id);
                });
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildFilePicker(
      String label, TextEditingController controller, Function onTap) {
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
          decoration: InputDecoration(
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(8))),
        ),
        if (_isProgressVisible) ...[
          const SizedBox(height: 8),
          LinearProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.amber)),
        ]
      ],
    );
  }
}
