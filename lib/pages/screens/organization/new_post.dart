import 'package:casting/service/apiservice/apiservices_org.dart';
import 'package:casting/pages/screens/organization/home_screen_org.dart';
import 'package:casting/pages/screens/organization/my_drawer_org.dart';
import 'package:casting/utils/drawerscreenbase.dart';
import 'package:casting/utils/snackbar.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:keyboard_actions/keyboard_actions.dart';

class NewPost extends StatefulWidget {
  const NewPost({super.key});

  @override
  State<NewPost> createState() => _NewPostState();
}

class _NewPostState extends State<NewPost> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final TextEditingController _characterController = TextEditingController();
  final TextEditingController _lookingForController = TextEditingController();
  final TextEditingController _lastDateController = TextEditingController();
  final FocusNode _lookingForFocusNode = FocusNode();
  final FocusNode _characterFocusNode = FocusNode();

  RangeValues _ageRange = const RangeValues(0, 100);
  int _selectedGenderIndex = -1;
  String _selectedGender = '';

  static const List<String> _genders = ['Male', 'Female', 'Other'];
  static const List<String> _genderIcons = [
    'assets/icons/male.svg',
    'assets/icons/female.svg',
    'assets/icons/other.svg',
  ];

  @override
  void initState() {
    super.initState();
    _lookingForFocusNode.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _characterController.dispose();
    _lookingForController.dispose();
    _lastDateController.dispose();
    _lookingForFocusNode.dispose();
    _characterFocusNode.dispose();
    super.dispose();
  }

  void _selectGender(int index) {
    setState(() {
      _selectedGenderIndex = index;
      _selectedGender = _genders[index];
    });
  }

  KeyboardActionsConfig _buildKeyboardConfig() {
    return KeyboardActionsConfig(
      keyboardActionsPlatform: KeyboardActionsPlatform.IOS,
      actions: [
        KeyboardActionsItem(
          focusNode: _lookingForFocusNode,
          toolbarButtons: [
            (node) => GestureDetector(
                  onTap: () => node.unfocus(),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Text(
                      "Done",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.blue,
                      ),
                    ),
                  ),
                ),
          ],
        ),
        KeyboardActionsItem(
          focusNode: _characterFocusNode,
          toolbarButtons: [
            (node) => GestureDetector(
                  onTap: () => node.unfocus(),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Text(
                      "Done",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.blue,
                      ),
                    ),
                  ),
                ),
          ],
        )
      ],
    );
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color.fromRGBO(208, 170, 43, 1),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      _lastDateController.text = DateFormat('dd-MM-yyyy').format(picked);
      setState(() {});
    }
  }

  Future<void> _postData() async {
    final character = _characterController.text.trim();
    final lookingFor = _lookingForController.text.trim();

    if (character.isEmpty) {
      showCustomSnackBar(context, 'Character Title is required');
      return;
    }

    if (!isValidTitle(character)) {
      showCustomSnackBar(
        context,
        'Enter a valid "Character Title" value (avoid continuous symbols like !#@ or ###).',
      );
      return;
    }

    if (lookingFor.isEmpty) {
      showCustomSnackBar(context, 'Looking For is required');
      return;
    }

    if (!isValidTitle(lookingFor)) {
      showCustomSnackBar(
        context,
        'Enter a valid "Looking For" value (avoid continuous symbols like !#@ or ###).',
      );
      return;
    }

    if (_selectedGenderIndex == -1) {
      showCustomSnackBar(context, 'Gender is required');
      return;
    }

    if (_lastDateController.text.isEmpty) {
      showCustomSnackBar(context, 'Last Date is required');
      return;
    }

    final token = await StorageUtil.getToken('organization');
    final ageRange = '${_ageRange.start.round()}-${_ageRange.end.round()}';

    await ApiServiceOrg().createPost(
      context,
      'Token $token',
      _characterController.text.trim(),
      _lookingForController.text.trim(),
      _selectedGender,
      ageRange,
      _lastDateController.text,
    );

    _characterController.clear();
    _lookingForController.clear();
    _lastDateController.clear();

    setState(() {
      _ageRange = const RangeValues(0, 100);
      _selectedGenderIndex = -1;
      _selectedGender = '';
    });
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreenOrg()),
      (route) => false,
    );

    showCustomSnackBar(context, 'Post created successfully!');
  }

  bool isValidTitle(String text) {
    final value = text.trim();

    if (!RegExp(r'[A-Za-z]').hasMatch(value)) return false;

    if (!RegExp(r'^[A-Za-z0-9\s!@#\$%\^&\*\-_,./()]+$').hasMatch(value)) {
      return false;
    }

    if (RegExp(r'[^A-Za-z0-9\s]{3,}').hasMatch(value)) {
      return false;
    }

    return true;
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return DrawerScreenBase(
      home: const HomeScreenOrg(),
      child: Scaffold(
        key: _scaffoldKey,
        appBar: AppBar(
          title: const Text(
            'Posts',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        drawer: MyDrawerOrg(scaffoldKey: _scaffoldKey),
        body: KeyboardActions(
          config: _buildKeyboardConfig(),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Character Title'),
                const SizedBox(height: 10),
                _buildTextField(_characterController,
                    maxLength: 50, focusNode: _characterFocusNode),
                const SizedBox(height: 20),
                const Text('Looking For'),
                const SizedBox(height: 10),
                Stack(
                  children: [
                    _buildTextField(
                      _lookingForController,
                      maxLength: 500,
                      maxLines: 6,
                      focusNode: _lookingForFocusNode,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text('Gender'),
                const SizedBox(height: 20),
                _buildGenderSelector(),
                const SizedBox(height: 25),
                Row(
                  children: [
                    const Text('Age Range'),
                    const Spacer(),
                    Text(
                      '${_ageRange.start.round()} - ${_ageRange.end.round()}',
                    ),
                  ],
                ),
                _buildAgeSlider(),
                const SizedBox(height: 20),
                _buildDateField(),
                const SizedBox(height: 30),
                Center(
                  child: SizedBox(
                    width: width * 0.55,
                    child: ElevatedButton(
                      onPressed: _postData,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text(
                        'Post Now',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller, {
    required int maxLength,
    int maxLines = 1,
    FocusNode? focusNode,
  }) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      maxLength: maxLength,
      maxLines: maxLines,
      keyboardType: maxLines > 1 ? TextInputType.multiline : TextInputType.text,
      textInputAction:
          maxLines > 1 ? TextInputAction.newline : TextInputAction.next,
      decoration: InputDecoration(
        prefix: const SizedBox(width: 20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(25),
        ),
        contentPadding: const EdgeInsets.symmetric(vertical: 8),
      ),
    );
  }

  Widget _buildGenderSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_genders.length, (index) {
        final isSelected = _selectedGenderIndex == index;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: GestureDetector(
            onTap: () => _selectGender(index),
            child: CircleAvatar(
              radius: 30,
              backgroundColor: isSelected ? Colors.amber : Colors.white,
              child: CircleAvatar(
                radius: 27,
                backgroundColor: Colors.white,
                child: SvgPicture.asset(_genderIcons[index]),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildAgeSlider() {
    return SliderTheme(
      data: SliderTheme.of(context).copyWith(
        thumbColor: const Color.fromARGB(255, 147, 135, 25),
        activeTrackColor: Colors.black,
        inactiveTrackColor: Colors.grey.shade300,
      ),
      child: RangeSlider(
        min: 0,
        max: 100,
        values: _ageRange,
        onChanged: (values) {
          setState(() => _ageRange = values);
        },
      ),
    );
  }

  Widget _buildDateField() {
    return TextField(
      controller: _lastDateController,
      readOnly: true,
      onTap: _selectDate,
      decoration: InputDecoration(
        hintText: 'Last Date',
        prefixIcon: const Icon(Icons.calendar_today),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }
}
