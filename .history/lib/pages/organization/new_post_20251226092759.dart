import 'package:casting/pages/apiservice/apiservices_org.dart';
import 'package:casting/pages/organization/my_drawer_org.dart';
import 'package:casting/utils/snackbar.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart'; // Import intl for date formatting




// class NewPost extends StatefulWidget {
//   const NewPost({super.key});

//   @override
//   State<NewPost> createState() => _NewPostState();
// }

// class _NewPostState extends State<NewPost> {
//   final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
//   final TextEditingController _characterController = TextEditingController();
//   final TextEditingController _lookingforController = TextEditingController();
//   final TextEditingController _agerangeControoller = TextEditingController();
//   final TextEditingController _lastdateController = TextEditingController();

//   RangeValues _rangeSliderValue = const RangeValues(0, 100);
//   int selectedIndex = -1;
//   String selectedGender = '';

//   List<String> strings = ['Male', 'Female', 'Other'];

//   // List of image paths
//   List<String> imagePaths = [
//     'assets/icons/male.svg',
//     'assets/icons/female.svg',
//     'assets/icons/other.svg',
//   ];

//   void selectGender(int index) {
//     setState(() {
//       selectedIndex = index;
//       selectedGender = strings[index];
//     });

//     // Print the selected gender
//     print('Selected Gender: $selectedGender');
//   }

//   // if (selectedIndex != -1) {
//   //   print(strings[selectedIndex]);
//   // }

//   Future<void> _SelectDate() async {
//   DateTime? picked = await showDatePicker(
//     context: context,
//     initialDate: DateTime.now(),
//     firstDate: DateTime.now(),
//     lastDate: DateTime(2101),
//     builder: (BuildContext context, Widget? child) {
//       return Theme(
//         data: ThemeData.light().copyWith(
//           primaryColor: Colors.blue, // Header color
//           hintColor: Colors.blue, // Selected date color
//           colorScheme: ColorScheme.light(primary: const Color.fromRGBO(208, 170, 43, 1)), // Customize color scheme
//           buttonTheme: const ButtonThemeData(textTheme: ButtonTextTheme.primary), // Button text color
//           dialogBackgroundColor: Colors.white, // Background color for the calendar
//         ),
//         child: child ?? const SizedBox(),
//       );
//     },
//   );

//   if (picked != null) {
//     setState(() {
//       _lastdateController.text =
//           DateFormat('dd-MM-yyyy').format(picked); // Correct date formatting
//     });
//   }
// }


//   // Future<void> _SelectDate() async {
//   //   DateTime? picked = await showDatePicker(
//   //     context: context,
//   //     initialDate: DateTime.now(),
//   //     firstDate: DateTime(2000),
//   //     lastDate: DateTime(2101),
//   //   );

//   //   if (picked != null) {
//   //     setState(() {
//   //       _lastdateController.text =
//   //           DateFormat('dd-MM-yyyy').format(picked); // Correct date formatting
//   //     });
//   //   }
//   // }

//   void postData() async {
//     if (_characterController.text.isEmpty) {
//       showCustomSnackBar(context, 'Character Title is required');
//       // ScaffoldMessenger.of(context).showSnackBar(
//       //   SnackBar(content: Text('Character Title is required')),
//       // );
//       return;
//     }
//     if (_lookingforController.text.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Looking For is required')),
//       );
//       return;
//     }
//     if (selectedIndex == -1) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Gender is required')),
//       );
//       return;
//     }
//     if (_lastdateController.text.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Last Date is required')),
//       );
//       return;
//     }

//     final orgToken = await StorageUtil.getToken('organization');
//     final ageRange =
//         '${_rangeSliderValue.start.round()}-${_rangeSliderValue.end.round()}';
//     await ApiServiceOrg().createPost(
//       context,
//       'Token $orgToken',
//       _characterController.text,
//       _lookingforController.text,
//       selectedGender,
//       ageRange,
//       _lastdateController.text,
//     );

//     _characterController.clear();
//     _lookingforController.clear();
//     _agerangeControoller.clear();
//     _lastdateController.clear();

//     // Reset age range and gender selection
//     setState(() {
//       _rangeSliderValue = const RangeValues(0, 100);
//       selectedIndex = -1;
//       selectedGender = '';
//     });

//     showCustomSnackBar(context, 'Post created successfully!');
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       key: _scaffoldKey,
//       appBar: AppBar(
//         titleSpacing: 0,
//         title: const Text(
//           'Posts',
//           style: TextStyle(
//             fontSize: 18,
//             fontWeight: FontWeight.bold
//           ),
//         ),
//         centerTitle: false,
//       ),
//       drawer: MyDrawerOrg(scaffoldKey: _scaffoldKey),
//       body: SingleChildScrollView(
//         // Allow the content to scroll
//         padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text(
//               'Character Title',
//               style: TextStyle(
//                 fontSize: 14,
//               ),
//             ),
//             const SizedBox(height: 10),
//             TextField(
//               controller: _characterController,
//               maxLength: 15,
//               decoration: InputDecoration(
//                 prefix: const SizedBox(width: 20),
//                 border:
//                     OutlineInputBorder(borderRadius: BorderRadius.circular(25)),
//                 contentPadding: const EdgeInsets.symmetric(vertical: 6),
//               ),
//             ),
//             const SizedBox(height: 20),
//             const Text(
//               'Looking For',
//               style: TextStyle(
//                 fontSize: 14,
//               ),
//             ),
//             const SizedBox(height: 10),
//             TextField(
//               controller: _lookingforController,
//               maxLength: 30,
//               decoration: InputDecoration(
//                 prefix: const SizedBox(width: 20),
//                 border:
//                     OutlineInputBorder(borderRadius: BorderRadius.circular(25)),
//                 contentPadding: const EdgeInsets.symmetric(vertical: 8),
//               ),
//             ),
//             const SizedBox(height: 20),
//             const Text('Gender'),
//             const SizedBox(height: 20),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: List.generate(3, (index) {
//                 return Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 8.0),
//                   child: GestureDetector(
//                     onTap: () {
//                       selectGender(index);
//                     },
//                     child: CircleAvatar(
//                       radius: 30,
//                       backgroundColor:
//                           selectedIndex == index ? Colors.amber : Colors.white,
//                       child: CircleAvatar(
//                         backgroundColor: Colors.white,
//                         child: SvgPicture.asset(imagePaths[index]),
//                         radius: 27,
//                       ),
//                     ),
//                   ),
//                 );
//               }),
//             ),
//             const SizedBox(height: 25),
//             Row(
//               children: [
//                 const Text('Age Range'),
//                 const Spacer(),
//                 Text(
//                     '${_rangeSliderValue.start.round()} - ${_rangeSliderValue.end.round()}')
//               ],
//             ),
//             SliderTheme(
//               data: SliderTheme.of(context).copyWith(
//                 thumbColor: const Color.fromARGB(255, 147, 135, 25),
//                 activeTrackColor: Colors.black,
//                 inactiveTrackColor: Colors.grey.shade300,
//                 overlayColor: Colors.blue.withOpacity(0.2),
//                 thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
//                 overlayShape: const RoundSliderOverlayShape(overlayRadius: 24),
//               ),
//               child: RangeSlider(
//                 min: 0,
//                 max: 100,
//                 values: _rangeSliderValue,
//                 onChanged: (RangeValues values) {
//                   setState(() {
//                     _rangeSliderValue = values;
//                   });
//                 },
//               ),
//             ),
//             const SizedBox(height: 20),
//             TextField(
//               controller: _lastdateController,
//               decoration: InputDecoration(
//                 hintText: 'Last Date',
//                 prefixIcon: const Icon(Icons.calendar_today),
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(8.0),
//                 ),
//               ),
//               readOnly: true,
//               onTap: _SelectDate,
//             ),
//             const SizedBox(height: 30),
//             Center(
//               child: SizedBox(
//                 width: 200,
//                 child: ElevatedButton(
//                   child: Text(
//                     'Post Now',
//                     style: TextStyle(color: Colors.white),
//                   ),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.black,
//                   ),
//                   onPressed: postData,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
