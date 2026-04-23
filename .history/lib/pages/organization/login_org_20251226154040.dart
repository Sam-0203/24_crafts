import 'package:casting/pages/apiservice/apiservices_org.dart';
import 'package:casting/pages/organization/signup_org.dart';
import 'package:casting/pages/user_selection_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

// class LoginOrg extends StatefulWidget {
//   const LoginOrg({super.key});

//   @override
//   State<LoginOrg> createState() => _LoginOrgState();
// }

// class _LoginOrgState extends State<LoginOrg> {
//   final _formKey = GlobalKey<FormState>();
//   TextEditingController emailController = TextEditingController();
//   TextEditingController passwordController = TextEditingController();
//   late Future<void> loginorgFuture;
//    bool _obscureText = true; 

//     void _togglePasswordVisibility() {
//     setState(() {
//       _obscureText = !_obscureText; // Toggle the visibility
//     });
//   }

//   void _loginOrg() {
//     setState(() {
//       loginorgFuture = ApiServiceOrg().loginOrg(context, 'organization',
//           'email', emailController.text, passwordController.text);

//       print(emailController.text);
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text(''),
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back),
//           onPressed: () {
//             Navigator.of(context).pushAndRemoveUntil(
//               MaterialPageRoute(
//                   builder: (context) =>
//                       UserSelctionScreen()), // Replace TargetScreen with your desired screen
//               (Route<dynamic> route) =>
//                   false, // This removes all the previous routes
//             );
//           },
//         ),
//       ),
//       body: Center(
//         child: Form(
//           key: _formKey,
//           child: SingleChildScrollView(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 CircleAvatar(
//                   backgroundColor: Colors.black,
//                   radius: 80,
//                   child: CircleAvatar(
//                     child: SvgPicture.asset('assets/images/signup_logo.svg'),
//                     radius: 75,
//                   ),
//                 ),
//                 const SizedBox(
//                   height: 20,
//                 ),
//                 const Text('Login up with your Email'),
//                 const SizedBox(
//                   height: 20,
//                 ),
//                 Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 20),
//                   child: TextFormField(
//                     controller: emailController,
//                      keyboardType: TextInputType.emailAddress,
//                     decoration: const InputDecoration(
//                       labelText: 'Email',
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.all(Radius.circular(10)),
//                       ),
//                       contentPadding:
//                           EdgeInsets.symmetric(horizontal: 15, vertical: 13),
//                       errorBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.all(Radius.circular(10)),
//                         borderSide: BorderSide(color: Colors.red, width: 2),
//                       ),
//                       focusedErrorBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.all(Radius.circular(10)),
//                         borderSide: BorderSide(color: Colors.red, width: 2),
//                       ),
//                     ),
//                     validator: (value) {
//                       if (value == null || value.isEmpty) {
//                         return 'Please enter your email';
//                       } else if (!RegExp(
//                               r'^[\w-]+(\.[\w-]+)*@[\w-]+(\.[\w-]+)+$')
//                           .hasMatch(value)) {
//                         return 'Please enter a valid email';
//                       }
//                       return null;
//                     },
//                   ),
//                 ),
//                  Padding(
//                   padding: const EdgeInsets.all(10.0),
//                   child: Row(
//                     children: [
//                       Expanded(
//                         child: Padding(
//                           padding: const EdgeInsets.symmetric(horizontal: 10),
//                           child: TextFormField(
//                             controller: passwordController,
//                             obscureText: _obscureText,
//                             decoration: InputDecoration(
//                               labelText: 'Password',
//                               border: const OutlineInputBorder(
//                                 borderRadius: BorderRadius.all(Radius.circular(10)),
//                               ),
//                               contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
//                               errorBorder: const OutlineInputBorder(
//                                 borderRadius: BorderRadius.all(Radius.circular(10)),
//                                 borderSide: BorderSide(color: Colors.red, width: 2),
//                               ),
//                               focusedErrorBorder: const OutlineInputBorder(
//                                 borderRadius: BorderRadius.all(Radius.circular(10)),
//                                 borderSide: BorderSide(color: Colors.red, width: 2),
//                               ),
//                                suffixIcon: IconButton(
//                                 icon: Icon(
//                                   _obscureText ? Icons.visibility_off : Icons.visibility,
//                                   color: Theme.of(context).primaryColor,
//                                 ),
//                                 onPressed: _togglePasswordVisibility,
//                               ),
//                             ),
//                             validator: (value) {
//                               if (value == null || value.isEmpty) {
//                                 return 'Please enter your password';
//                               } else if (value.length < 6) {
//                                 return 'Password must be at least 6 characters long';
//                               }
//                               return null;
//                             },
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 OutlinedButton(
//                   onPressed: () {
//                     if (_formKey.currentState!.validate()) {
//                       _loginOrg();
//                     }
//                   },
//                   style: ButtonStyle(
//                     shape: WidgetStateProperty.all(RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(30.0))),
//                   ),
//                   child: const Text("Login"),
//                 ),
//                 const SizedBox(
//                   height: 40,
//                 ),
//                 Row(
//                   crossAxisAlignment: CrossAxisAlignment.center,
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     const Text('Do not have an account?  '),
//                     GestureDetector(
//                         onTap: () {
//                           Navigator.push(
//                               context,
//                               MaterialPageRoute(
//                                   builder: (context) => SignUpOrg()));
//                         },
//                         child: const Text(
//                           'Create Account',
//                           style: TextStyle(
//                               fontSize: 14,
//                               color: Color.fromARGB(255, 220, 71, 60)),
//                         )),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
