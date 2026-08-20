import 'dart:io';

import 'package:casting/service/apiservice/apiservices_categories.dart';
import 'package:casting/service/apiservice/apiservices_org.dart';
import 'package:casting/model/coremodel/languages_data.dart';
import 'package:casting/model/orgmodel/get_org_profile_data.dart';
import 'package:casting/model/coremodel/platforms_org_data.dart';
import 'package:casting/pages/screens/organization/profiles_org.dart';
import 'package:casting/utils/app_loadbar.dart';
import 'package:casting/utils/snackbar.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:keyboard_actions/keyboard_actions.dart';

class EditAtributesOrg extends StatefulWidget {
  const EditAtributesOrg({Key? key}) : super(key: key);

  @override
  State<EditAtributesOrg> createState() => _EditAtributesOrgState();
}

class _EditAtributesOrgState extends State<EditAtributesOrg> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _bioController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _referenceController = TextEditingController();

  List<int> selectedLanguageIds = [];
  List<int> selectedPlatformIds = [];
  List<PlatformData> platformList = [];
  List<Language> languageList = [];

  late Future<GetOrgProfileData> futureProfileData;
  final ImagePicker _picker = ImagePicker();
  late final FocusNode _nameFocus;
  late final FocusNode _bioFocus;
  late final FocusNode _emailFocus;
  late final FocusNode _mobileFocus;
  late final FocusNode _locationFocus;
  late final FocusNode _referenceFocus;
  XFile? _selectedImage;
  bool _isValidURL = true;

  // Original values for comparison
  String originalName = '';
  String originalBio = '';
  String originalEmail = '';
  String originalMobile = '';
  String originalLocation = '';
  String originalReferences = '';
  List<int> originalLanguageIds = [];
  List<int> originalPlatformIds = [];

  @override
  void initState() {
    super.initState();
    _nameFocus = FocusNode();
    _bioFocus = FocusNode();
    _emailFocus = FocusNode();
    _mobileFocus = FocusNode();
    _locationFocus = FocusNode();
    _referenceFocus = FocusNode();
    fetchLists();
    futureProfileData = fetchOrgProfile();
  }

  @override
  void dispose() {
    _nameFocus.dispose();
    _bioFocus.dispose();
    _emailFocus.dispose();
    _mobileFocus.dispose();
    _locationFocus.dispose();
    _referenceFocus.dispose();
    _nameController.dispose();
    _bioController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _locationController.dispose();
    _referenceController.dispose();
    super.dispose();
  }

  void fetchLists() async {
    platformList = await ApiServicesCategories().fetchPlatformsList();
    languageList = await ApiServicesCategories().fetchLanguage();
    setState(() {});
  }

  Future<GetOrgProfileData> fetchOrgProfile() async {
    final orgToken = await StorageUtil.getToken('organization');
    final profile = await ApiServiceOrg().getOrgProfile('Token $orgToken');

    setState(() {
      _nameController.text = profile.data.fullname ?? '';
      _bioController.text = profile.data.bio ?? '';
      _emailController.text = profile.data.email ?? '';
      _mobileController.text = profile.data.mobile ?? '';
      _locationController.text = profile.data.location ?? '';
      _referenceController.text = profile.data.references ?? '';

      selectedLanguageIds = profile.data.languages.map((l) => l.id).toList();
      selectedPlatformIds = profile.data.platforms.map((p) => p.id).toList();

      originalName = _nameController.text;
      originalBio = _bioController.text;
      originalEmail = _emailController.text;
      originalMobile = _mobileController.text;
      originalLocation = _locationController.text;
      originalReferences = _referenceController.text;
      originalLanguageIds = List.from(selectedLanguageIds);
      originalPlatformIds = List.from(selectedPlatformIds);
    });

    return profile;
  }

  void _showImagePickerDialog() {
    showModalBottomSheet(
      context: context,
      builder: (_) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Gallery'),
                onTap: () async {
                  Navigator.pop(context);
                  final picked = await _picker.pickImage(
                    source: ImageSource.gallery,
                    imageQuality: 60, // ⭐ KEY
                    maxWidth: 1080, // ⭐ KEY
                    maxHeight: 1080, // ⭐ KEY
                  );
                  // if (picked != null) setState(() => _selectedImage = picked);
                  if (picked != null) {
                    final processedImage =
                        await HeicImageHandler.handleHeicImage(picked);
                    setState(() {
                      _selectedImage = processedImage ?? picked;
                    });
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Camera'),
                onTap: () async {
                  Navigator.pop(context);
                  final picked = await _picker.pickImage(
                    source: ImageSource.camera,
                    imageQuality: 60, // ⭐ KEY
                    maxWidth: 1080, // ⭐ KEY
                    maxHeight: 1080, // ⭐ KEY
                  );
                  if (picked != null) setState(() => _selectedImage = picked);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  ImageProvider? _buildProfileImageProvider(String profilePic) {
    if (_selectedImage != null && _selectedImage!.path.isNotEmpty) {
      return FileImage(File(_selectedImage!.path));
    }
    if (profilePic.isNotEmpty) {
      return NetworkImage(profilePic);
    }
    return null;
  }

  void _showImagePreview(ImageProvider imageProvider) {
    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (_) => Dialog(
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.transparent,
        child: Stack(
          children: [
            Positioned.fill(
              child: InteractiveViewer(
                minScale: 0.8,
                maxScale: 4.0,
                child: Center(
                  child: Image(image: imageProvider, fit: BoxFit.contain),
                ),
              ),
            ),
            Positioned(
              top: 40,
              right: 16,
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close, color: Colors.white, size: 28),
              ),
            ),
          ],
        ),
      ),
    );
  }

  bool _validateURL(String value) {
    if (value.isEmpty) return true;
    final urlPattern = r'^(http|https):\/\/[^\s$.?#].[^\s]*$';
    return RegExp(urlPattern, caseSensitive: false).hasMatch(value);
  }

  void _updateProfile() async {
    final apiService = ApiServiceOrg();
    final orgToken = await StorageUtil.getToken('organization');

    final listEquality = ListEquality<int>();

    bool hasDataChanged = _nameController.text != originalName ||
        _bioController.text != originalBio ||
        _emailController.text != originalEmail ||
        _mobileController.text != originalMobile ||
        _locationController.text != originalLocation ||
        _referenceController.text != originalReferences ||
        !listEquality.equals(selectedLanguageIds, originalLanguageIds) ||
        !listEquality.equals(selectedPlatformIds, originalPlatformIds);

    if (!hasDataChanged && _selectedImage == null) {
      showCustomSnackBar(context, 'Nothing to update');
      return;
    }

    final updateData = {
      'fullname': _nameController.text,
      'bio': _bioController.text,
      'email': _emailController.text,
      'mobile': _mobileController.text,
      'location': _locationController.text,
      'references': _referenceController.text,
      'languages': selectedLanguageIds,
      'platforms': selectedPlatformIds,
    };

    try {
      await apiService.updateOrgProfileWithImage(
        context,
        'Token $orgToken',
        updateData,
        _selectedImage,
      );

      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => const ProfilesOrg()));

      showCustomSnackBar(context, 'Profile updated successfully!');
    } catch (e) {
      print('Update error: $e');
      showCustomSnackBar(context, 'Update failed!');
    }
  }

  KeyboardActionsConfig _buildKeyboardConfig() {
    return KeyboardActionsConfig(
      keyboardActionsPlatform: KeyboardActionsPlatform.ALL,
      keyboardBarColor: Colors.grey[200],
      nextFocus: true,
      actions: [
        KeyboardActionsItem(
          focusNode: _nameFocus,
          toolbarButtons: [(node) => _doneButton(node)],
        ),
        KeyboardActionsItem(
          focusNode: _bioFocus,
          toolbarButtons: [(node) => _doneButton(node)],
        ),
        KeyboardActionsItem(
          focusNode: _emailFocus,
          toolbarButtons: [(node) => _doneButton(node)],
        ),
        KeyboardActionsItem(
          focusNode: _mobileFocus,
          toolbarButtons: [(node) => _doneButton(node)],
        ),
        KeyboardActionsItem(
          focusNode: _locationFocus,
          toolbarButtons: [(node) => _doneButton(node)],
        ),
        KeyboardActionsItem(
          focusNode: _referenceFocus,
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
        title: const Text(
          'About Me',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
      body: KeyboardActions(
        config: _buildKeyboardConfig(),
        child: FutureBuilder<GetOrgProfileData>(
          future: futureProfileData,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: const AppLoadbar());
            } else if (!snapshot.hasData || snapshot.hasError) {
              return Center(child: Text('Error loading profile'));
            }

            final profilePic = snapshot.data!.data.profilePic;
            final imageProvider = _buildProfileImageProvider(profilePic);

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Stack(
                      children: [
                        GestureDetector(
                          onTap: imageProvider == null
                              ? null
                              : () => _showImagePreview(imageProvider),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(60),
                            child: imageProvider != null
                                ? Image(
                                    image: imageProvider,
                                    width: 120,
                                    height: 120,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => const Icon(
                                      Icons.person_outline,
                                      size: 80,
                                      color: Colors.grey,
                                    ),
                                  )
                                : const Icon(Icons.person_outline,
                                    size: 80, color: Colors.grey),
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: _showImagePickerDialog,
                            child: Container(
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.blue,
                              ),
                              padding: const EdgeInsets.all(6),
                              child: const Icon(Icons.camera_alt,
                                  size: 20, color: Colors.white),
                            ),
                          ),
                        )
                      ],
                    ),
                  ),
                  const SizedBox(height: 35),
                  _buildTextField(_nameController, 'Organization Name',
                      maxLength: 25, focusNode: _nameFocus),
                  const SizedBox(height: 12),
                  const Text('Organization Bio',
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 8),
                  _buildTextField(
                    _bioController,
                    'Description',
                    maxLength: 200,
                    maxLines: 5,
                    focusNode: _bioFocus,
                  ),
                  const SizedBox(height: 12),
                  _buildIconTextField(
                    Icons.email,
                    _emailController,
                    'Email',
                    focusNode: _emailFocus,
                  ),
                  const SizedBox(height: 8),
                  _buildIconTextField(
                    Icons.phone,
                    _mobileController,
                    'Contact Number',
                    maxLength: 10,
                    keyboardType: TextInputType.number,
                    focusNode: _mobileFocus,
                    textInputAction: TextInputAction.done,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  ),
                  const SizedBox(height: 8),
                  _buildIconTextField(
                      Icons.my_location, _locationController, 'Location',
                      maxLength: 15, focusNode: _locationFocus),
                  const SizedBox(height: 12),
                  _buildSectionTitle(Icons.abc, 'Languages'),
                  _buildFilterChips(languageList, selectedLanguageIds),
                  const SizedBox(height: 15),
                  _buildSectionTitle(Icons.star, 'Performs you are on'),
                  _buildFilterChips(platformList, selectedPlatformIds),
                  const SizedBox(height: 15),
                  _buildSectionTitle(Icons.link, 'Reference Link'),
                  SizedBox(
                    height: 10.0,
                  ),
                  TextField(
                    controller: _referenceController,
                    focusNode: _referenceFocus,
                    decoration: InputDecoration(
                      labelText: 'URL',
                      errorText: _isValidURL ? null : 'Invalid URL',
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8.0)),
                    ),
                    keyboardType: TextInputType.url,
                    onChanged: (v) =>
                        setState(() => _isValidURL = _validateURL(v)),
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: ElevatedButton(
                      onPressed: _updateProfile,
                      style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.black),
                      child: const Text('Save',
                          style: TextStyle(color: Colors.white)),
                    ),
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String hint, {
    int maxLength = 50,
    int maxLines = 1,
    FocusNode? focusNode,
  }) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      maxLength: maxLength,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        counterText: '',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        contentPadding: EdgeInsets.symmetric(
          vertical: maxLines > 1 ? 6 : 12, // 👈 key fix
          horizontal: 12,
        ),
      ),
    );
  }

  Widget _buildIconTextField(
      IconData icon, TextEditingController controller, String hint,
      {int? maxLength,
      TextInputType? keyboardType,
      FocusNode? focusNode,
      TextInputAction? textInputAction,
      List<TextInputFormatter>? inputFormatters}) {
    return Row(
      children: [
        Icon(icon),
        const SizedBox(width: 8),
        Expanded(
          child: TextField(
            controller: controller,
            focusNode: focusNode,
            maxLength: maxLength,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            inputFormatters: inputFormatters,
            decoration: InputDecoration(hintText: hint, counterText: ''),
          ),
        )
      ],
    );
  }

  Widget _buildSectionTitle(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: Colors.amber),
        const SizedBox(width: 8),
        Text(title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))
      ],
    );
  }

  Widget _buildFilterChips(List<dynamic> items, List<int> selectedIds) {
    return Wrap(
      spacing: 8,
      children: items.map((item) {
        final isSelected = selectedIds.contains(item.id);
        return FilterChip(
          label: Text(item.name),
          selected: isSelected,
          checkmarkColor: Colors.white,
          selectedColor: Colors.black,
          labelStyle:
              TextStyle(color: isSelected ? Colors.white : Colors.black),
          onSelected: (_) {
            FocusManager.instance.primaryFocus?.unfocus();
            setState(() {
              if (isSelected) {
                selectedIds.remove(item.id);
              } else {
                selectedIds.add(item.id);
              }
            });
          },
        );
      }).toList(),
    );
  }
}

//   // void _handleHeicImage(XFile pickedFile) async {
//     final filePath = pickedFile.path;
//     final extension = filePath.split('.').last.toLowerCase();

//     if (extension == 'heic') {
//       // Replace ".heic" with ".jpg" for upload
//       final newPath =
//           filePath.replaceAll(RegExp(r'\.heic$', caseSensitive: false), '.jpg');

//       // Copy original file to new path
//       final newFile = await File(pickedFile.path).copy(newPath);

//       setState(() {
//         _selectedImage = XFile(newFile.path);
//       });
//     } else {
//       setState(() {
//         _selectedImage = pickedFile;
//       });
//     }
//   }
// // }/

class HeicImageHandler {
  static Future<XFile> handleHeicImage(XFile pickedFile) async {
    final filePath = pickedFile.path;
    final extension = filePath.split('.').last.toLowerCase();

    if (extension == 'heic') {
      // Replace ".heic" with ".jpg" for upload
      final newPath =
          filePath.replaceAll(RegExp(r'\.heic$', caseSensitive: false), '.jpg');

      // Copy original file to new path
      final newFile = await File(pickedFile.path).copy(newPath);

      return XFile(newFile.path);
    } else {
      return pickedFile;
    }
  }
}
