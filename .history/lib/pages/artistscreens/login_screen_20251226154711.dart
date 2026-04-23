import 'package:casting/pages/apiservice/apiservices_artist.dart';
import 'package:flutter/cupertino.dart';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_sign_in/google_sign_in.dart';


class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController mobileController = TextEditingController();
  final TextEditingController otpController = TextEditingController();

  late final GoogleSignIn _googleSignIn;

  bool _isLoading = false; // lightweight state flag

  @override
  void initState() {
    super.initState();

    _googleSignIn = GoogleSignIn(scopes: const ['email']);

    _googleSignIn.onCurrentUserChanged.listen((_) {});
    _googleSignIn.signInSilently();
  }

  @override
  void dispose() {
    mobileController.dispose();
    otpController.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    setState(() => _isLoading = true);

    try {
      await ApiServicesArtist().aLogin(
        context,
        "mobile",
        "artist",
        mobileController.text,
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleGoogleSignIn() async {
    try {
      final GoogleSignInAccount? googleUser =
          await _googleSignIn.signIn();

      if (googleUser != null) {
        await ApiServicesArtist().googleLogin(
          context,
          "google",
          "artist",
          googleUser.email,
        );
      }
    } catch (e) {
      debugPrint('Google Sign-In failed: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(height: media.size.height * 0.05),

                /// LOGO
                const _LoginLogo(),

                const SizedBox(height: 20),

                const Text(
                  'Welcome!',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                /// MOBILE FIELD
                TextFormField(
                  controller: mobileController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  maxLength: 10,
                  decoration: _inputDecoration('Mobile Number'),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter mobile number';
                    }
                    if (value.length != 10) {
                      return 'Enter 10 digit mobile number';
                    }
                    return null;
                  },
                  onFieldSubmitted: (_) =>
                      FocusScope.of(context).unfocus(),
                ),

                const SizedBox(height: 10),

                /// OTP FIELD
                TextFormField(
                  controller: otpController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  maxLength: 4,
                  decoration: _inputDecoration('Enter OTP'),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Enter OTP';
                    }
                    if (value.length != 4) {
                      return 'Enter 4 digit OTP';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 20),

                /// GO BUTTON
                RawMaterialButton(
                  onPressed: _isLoading
                      ? null
                      : () {
                          if (_formKey.currentState!.validate()) {
                            _login();
                          }
                        },
                  fillColor: Colors.black,
                  elevation: 2,
                  padding: const EdgeInsets.all(18),
                  shape: const CircleBorder(),
                  child: _isLoading
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Go',
                          style: TextStyle(color: Colors.white),
                        ),
                ),

                const SizedBox(height: 20),

                /// DIVIDER
                const _OrDivider(),

                const SizedBox(height: 20),

                /// GOOGLE LOGIN
                GestureDetector(
                  onTap: _isLoading ? null : _handleGoogleSignIn,
                  child: const _GoogleButton(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      counterText: '',
      border: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      contentPadding:
          const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      errorBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
        borderSide: BorderSide(color: Colors.red, width: 2),
      ),
      focusedErrorBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
        borderSide: BorderSide(color: Colors.red, width: 2),
      ),
    );
  }
}

/* -------------------- SMALL WIDGETS (Performance Boost) -------------------- */

class _LoginLogo extends StatelessWidget {
  const _LoginLogo();

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 80,
      backgroundColor: Colors.black,
      child: CircleAvatar(
        radius: 73,
        backgroundColor: Colors.white,
        child: SvgPicture.asset(
          'assets/images/login_logo.svg',
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(child: Divider(thickness: 1)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: Text('Or'),
        ),
        Expanded(child: Divider(thickness: 1)),
      ],
    );
  }
}

class _GoogleButton extends StatelessWidget {
  const _GoogleButton();

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 22,
      backgroundColor: Colors.black,
      child: CircleAvatar(
        radius: 21,
        backgroundColor: Colors.white,
        child: SvgPicture.asset(
          'assets/icons/google.svg',
          width: 20,
          height: 20,
        ),
      ),
    );
  }
}

// class LoginScreen extends StatefulWidget {
//   const LoginScreen({super.key});

//   @override
//   State<LoginScreen> createState() => _LoginScreenState();
// }

// class _LoginScreenState extends State<LoginScreen> {
//   final _formKey = GlobalKey<FormState>();
//   TextEditingController mobileController = TextEditingController();
//   TextEditingController otpController = TextEditingController();
//   late Future<void> loginFuture;
//   late Future<void> facebookLoginFuture;
//   late Future<void> google_login;

//   late GoogleSignIn _googleSignIn;

//   @override
//   void initState() {
//     super.initState();
//     _googleSignIn = GoogleSignIn(
//       scopes: ['email'],
//       // clientId: '340919949279-ml832aocpl04ligccjs0tvrsges8d506.apps.googleusercontent.com', // Add your Google Client ID here
//     );
//     _googleSignIn.onCurrentUserChanged.listen((GoogleSignInAccount? account) {
//       setState(() {});
//     });
//     _googleSignIn.signInSilently();
//   }

//   @override
//   void dispose() {
//     mobileController.dispose();
//     otpController.dispose();
//     super.dispose();
//   }

//   void _login() {
//     setState(() {
//       loginFuture = ApiServicesArtist()
//           .aLogin(context, "mobile", "artist", mobileController.text);
//     });
//   }

//   Future<void> _handleGoogleSignIn() async {
//     try {
//       final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

//       if (googleUser != null) {
//         final email = googleUser.email;
//         await ApiServicesArtist()
//             .googleLogin(context, "google", "artist", email);
//       }
//     } catch (error) {
//       print(error);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text(''),
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back),
//           onPressed: () {
//             Navigator.of(context).pop(); // Go back to the previous screen
//           },
//         ),
//       ),
//       body: Center(
//         child: SingleChildScrollView(
//           padding: const EdgeInsets.symmetric(horizontal: 20),
//           child: Form(
//             key: _formKey,
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 const SizedBox(
//                     height: 40), // Add some top padding for better spacing
//                 CircleAvatar(
//                   backgroundColor: Colors.black,
//                   radius: 80.0,
//                   child: CircleAvatar(
//                     child: SvgPicture.asset('assets/images/login_logo.svg'),
//                     radius: 73.0,
//                   ),
//                 ),
//                 const SizedBox(height: 20),
//                 const Text(
//                   'Welcome!',
//                   style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
//                 ),
//                 const SizedBox(height: 20),
//                 Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 4),
//                     child: TextFormField(
//                       controller: mobileController,
//                       keyboardType: TextInputType.number,
//                       textInputAction: TextInputAction.done,
//                       maxLength: 10,
//                       decoration: const InputDecoration(
//                         labelText: 'Mobile Number',
//                         counterText: '',
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.all(Radius.circular(10)),
//                         ),
//                         contentPadding:
//                             EdgeInsets.symmetric(vertical: 12, horizontal: 8),
//                         errorBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.all(Radius.circular(10)),
//                           borderSide: BorderSide(color: Colors.red, width: 2),
//                         ),
//                         focusedErrorBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.all(Radius.circular(10)),
//                           borderSide: BorderSide(color: Colors.red, width: 2),
//                         ),
//                       ),
//                       validator: (value) {
//                         if (value == null || value.isEmpty) {
//                           return 'Please enter mobile number';
//                         } else if (value.length != 10) {
//                           return 'Enter 10 digit mobile number';
//                         }
//                         return null;
//                       },
//                       onFieldSubmitted: (value) {
//                         // This gets called when "Done" is pressed
//                         FocusScope.of(context)
//                             .unfocus(); // Dismisses the keyboard
//                         print('Mobile Number Submitted: $value');
//                       },
//                     )
                
//                 ),
//                 SizedBox(height: 10),
//                 Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 4),
//                   child: TextFormField(
//                     keyboardType: TextInputType.number,
//                     textInputAction: TextInputAction.done,
//                     controller: otpController,
//                     maxLength: 4,
//                     decoration: const InputDecoration(
//                       labelText: 'Enter OTP',
//                       counterText: '',
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.all(Radius.circular(10)),
//                       ),
//                       contentPadding:
//                           EdgeInsets.symmetric(vertical: 12, horizontal: 8),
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
//                         return 'Enter OTP';
//                       } else if (value.length != 4) {
//                         return 'Enter 4 digit OTP';
//                       }
//                       return null;
//                     },
//                   ),
//                 ),
//                 Padding(
//                   padding: const EdgeInsets.all(20.0),
//                   child: RawMaterialButton(
//                     onPressed: () {
//                       if (_formKey.currentState!.validate()) {
//                         _login();
//                         // Navigator.push(context, MaterialPageRoute(builder: (context) => AddDetailsArtist()));
//                       }
//                     },
//                     elevation: 2.0,
//                     fillColor: Colors.black,
//                     padding: const EdgeInsets.all(18.0),
//                     shape: const CircleBorder(),
//                     child: const Text(
//                       'Go',
//                       style: TextStyle(color: Colors.white),
//                     ),
//                   ),
//                 ),
//                 const Padding(
//                   padding: EdgeInsets.all(20),
//                   child: Row(
//                     children: [
//                       Expanded(
//                         child: Divider(
//                           color: Colors.black,
//                           thickness: 1,
//                         ),
//                       ),
//                       Padding(
//                         padding: EdgeInsets.symmetric(horizontal: 8.0),
//                         child: Text(
//                           'Or',
//                           style: TextStyle(fontSize: 14),
//                         ),
//                       ),
//                       Expanded(
//                         child: Divider(
//                           color: Colors.black,
//                           thickness: 1,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 Center(
//                   child: Row(
//                     crossAxisAlignment: CrossAxisAlignment.center,
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       GestureDetector(
//                         onTap: _handleGoogleSignIn,
//                         child: CircleAvatar(
//                           radius: 22, // Decreased from 26 to 22
//                           backgroundColor: Colors.black,
//                           child: CircleAvatar(
//                             radius: 21, // Decreased from 25 to 21
//                             backgroundColor: Colors.white,
//                             child: SvgPicture.asset(
//                               'assets/icons/google.svg',
//                               width:
//                                   20, // Optional: Adjust the width of the SVG if needed
//                               height:
//                                   20, // Optional: Adjust the height of the SVG if needed
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
