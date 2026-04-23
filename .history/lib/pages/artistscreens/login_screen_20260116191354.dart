import 'package:casting/pages/apiservice/apiservices_artist.dart';
import 'package:casting/pages/artistscreens/add_details_artist.dart';
import 'package:casting/pages/artistscreens/home_screen.dart';
import 'package:casting/utils/storageUtil.dart';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:keyboard_actions/keyboard_actions.dart';


class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController mobileController = TextEditingController();
  final TextEditingController otpController = TextEditingController();
  late final FocusNode _mobileFocus;
  late final FocusNode _otpFocus;

  bool _isOtpSent = false;
  bool _isLoading = false;

  late final GoogleSignIn _googleSignIn;

  @override
  void initState() {
    super.initState();
    _mobileFocus = FocusNode();
    _otpFocus = FocusNode();
    _googleSignIn = GoogleSignIn(scopes: const ['email']);
    _googleSignIn.onCurrentUserChanged.listen((_) {});
    _googleSignIn.signInSilently();
  }

  @override
  void dispose() {
    _mobileFocus.dispose();
    _otpFocus.dispose();
    mobileController.dispose();
    otpController.dispose();
    super.dispose();
  }

  KeyboardActionsConfig _buildKeyboardConfig() {
    return KeyboardActionsConfig(
      keyboardActionsPlatform: KeyboardActionsPlatform.IOS,
      keyboardBarColor: Colors.grey[200],
      nextFocus: true,
      actions: [
        KeyboardActionsItem(
          focusNode: _mobileFocus,
          toolbarButtons: [(node) => _DoneButton(node)],
        ),
        KeyboardActionsItem(
          focusNode: _otpFocus,
          toolbarButtons: [(node) => _DoneButton(node)],
        ),
      ],
    );
  }

  /// ---------------- SEND OTP ----------------
  Future<void> _sendOtp() async {
    final mobile = mobileController.text.trim();
    if (mobile.length != 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid 10-digit mobile number')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final isOtpSent = await ApiServicesArtist().senOtp(
        context,
        'mobile',
        'artist',
        mobile,
      );

      if (isOtpSent) {
        setState(() => _isOtpSent = true);
        _otpFocus.requestFocus();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('OTP sent successfully')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to send OTP')),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _verifyOtp() async {
  final mobile = mobileController.text.trim();
  final otp = otpController.text.trim();

  if (otp.length != 6) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Enter a 6-digit OTP')),
    );
    return;
  }

  setState(() => _isLoading = true);

  try {
    // ✅ Just call verifyOtp
    // verifyOtp internally:
    // 1. verifies OTP
    // 2. calls aLogin()
    // 3. gets token
    // 4. navigates
    await ApiServicesArtist().verifyOtp(
      context,
      mobile,
      otp,
    );
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('OTP verification failed')),
    );
  } finally {
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }
}


  /// ---------------- VERIFY OTP ----------------
  /// 
  /// 
  // Future<void> _verifyOtp() async {
  //   final mobile = mobileController.text.trim();
  //   final otp = otpController.text.trim();

  //   if (otp.length != 6) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(content: Text('Enter a 6-digit OTP')),
  //     );
  //     return;
  //   }

  //   setState(() => _isLoading = true);

  //   try {
  //     final token = await ApiServicesArtist().verifyOtp(
  //       context,
  //       mobile,
  //       otp,
  //     );


  //     // if (token != null) {
  //     //   await handleLoginSuccess(token);
  //     // } else {
  //     //   ScaffoldMessenger.of(context).showSnackBar(
  //     //     const SnackBar(content: Text('Invalid OTP')),
  //     //   );
  //     // }

  //   } catch (e) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(content: Text('OTP verification failed')),
  //     );
  //   } finally {
  //     if (mounted) setState(() => _isLoading = false);
  //   }
  // }

  /// ---------------- LOGIN SUCCESS ----------------
  Future<void> handleLoginSuccess(String token) async {
    await StorageUtil.saveLoginType('mobile');
    await StorageUtil.saveToken('artist', token);

    final profileData = await ApiServicesArtist().getProfile("Token $token");
    if (!mounted) return;

    if (profileData.isRegistered == true) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
        (_) => false,
      );
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const AddDetailsArtist()),
      );
    }
  }

  /// ---------------- GOOGLE LOGIN ----------------
  Future<void> _handleGoogleSignIn() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser != null) {
        await ApiServicesArtist().googleLogin(
          context,
          'google',
          'artist',
          googleUser.email,
        );
      }
    } catch (e) {
      debugPrint('Google Sign-In failed: $e');
    }
  }

  /// ---------------- UI ----------------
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
      body: KeyboardActions(
        config: _buildKeyboardConfig(),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(height: media.size.height * 0.05),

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
                    focusNode: _mobileFocus,
                    controller: mobileController,
                    keyboardType: TextInputType.number,
                    maxLength: 10,
                    decoration: _inputDecoration('Mobile Number'),
                  ),
                  const SizedBox(height: 10),

                  /// OTP FIELD (VISIBLE ONLY AFTER OTP SENT)
                  if (_isOtpSent)
                    TextFormField(
                      focusNode: _otpFocus,
                      controller: otpController,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      decoration: _inputDecoration('Enter OTP'),
                    ),

                  const SizedBox(height: 20),

                  /// BUTTON → SEND OTP / VERIFY OTP
                  RawMaterialButton(
                    onPressed: _isLoading
                        ? null
                        : () {
                            if (!_isOtpSent) {
                              _sendOtp();
                            } else {
                              _verifyOtp();
                            }
                          },
                    fillColor: Colors.black,
                    padding: const EdgeInsets.all(18),
                    shape: const CircleBorder(),
                    child: _isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : Text(
                            _isOtpSent ? 'Verify' : 'Go',
                            style: const TextStyle(color: Colors.white),
                          ),
                  ),
                ],
              ),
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
      contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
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

/// ---------------- SMALL WIDGETS ----------------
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

Widget _DoneButton(FocusNode node) {
  return GestureDetector(
    onTap: () => node.unfocus(),
    child: const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Text(
        "Done",
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: Colors.blue,
        ),
      ),
    ),
  );
}


// class LoginScreen extends StatefulWidget {
//   const LoginScreen({super.key});

//   @override
//   State<LoginScreen> createState() => _LoginScreenState();
// }

// class _LoginScreenState extends State<LoginScreen> {
//   final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

//   final TextEditingController mobileController = TextEditingController();
//   final TextEditingController otpController = TextEditingController();
//   late final FocusNode _mobileFocus;
//   late final FocusNode _otpFocus;
  

//   late final GoogleSignIn _googleSignIn;

//   bool _isLoading = false; // lightweight state flag

//   @override
//   void initState() {
//     super.initState();

//     _mobileFocus = FocusNode();
//     _otpFocus = FocusNode();

//     _googleSignIn = GoogleSignIn(scopes: const ['email']);

//     _googleSignIn.onCurrentUserChanged.listen((_) {});
//     _googleSignIn.signInSilently();
//   }

//   @override
//   void dispose() {
//     _mobileFocus.dispose();
//     _otpFocus.dispose();
//     mobileController.dispose();
//     otpController.dispose();
//     super.dispose();
//   }

//   KeyboardActionsConfig _buildKeyboardConfig() {
//     return KeyboardActionsConfig(
//       keyboardActionsPlatform: KeyboardActionsPlatform.IOS,
//       keyboardBarColor: Colors.grey[200],
//       nextFocus: true,
//       actions: [
//         KeyboardActionsItem(
//           focusNode: _mobileFocus,
//           toolbarButtons: [(node) => _DoneButton(node)],
//         ),
//         KeyboardActionsItem(
//           focusNode: _otpFocus,
//           toolbarButtons: [(node) => _DoneButton(node)],
//         ),
//       ],
//     );
//   }

//   Future<void> _login() async {
//     setState(() => _isLoading = true);

//     try {
//       await ApiServicesArtist().aLogin(
//         context,
//         "mobile",
//         "artist",
//         mobileController.text,
//       );
//     } finally {
//       if (mounted) {
//         setState(() => _isLoading = false);
//       }
//     }
//   }

//   Future<void> _handleGoogleSignIn() async {
//     try {
//       final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

//       if (googleUser != null) {
//         await ApiServicesArtist().googleLogin(
//           context,
//           "google",
//           "artist",
//           googleUser.email,
//         );
//       }
//     } catch (e) {
//       debugPrint('Google Sign-In failed: $e');
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final media = MediaQuery.of(context);

//     return Scaffold(
//       appBar: AppBar(
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back),
//           onPressed: () => Navigator.pop(context),
//         ),
//       ),
//       body: KeyboardActions(
//         config: _buildKeyboardConfig(),
//         child: Center(
//           child: SingleChildScrollView(
//             padding: const EdgeInsets.symmetric(horizontal: 20),
//             child: Form(
//               key: _formKey,
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   SizedBox(height: media.size.height * 0.05),

//                   /// LOGO
//                   const _LoginLogo(),

//                   const SizedBox(height: 20),

//                   const Text(
//                     'Welcome!',
//                     style: TextStyle(
//                       fontSize: 20,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),

//                   const SizedBox(height: 20),

//                   /// MOBILE FIELD
//                   TextFormField(
//                     focusNode: _mobileFocus,
//                     controller: mobileController,
//                     keyboardType: TextInputType.number,
//                     textInputAction: TextInputAction.next,
//                     maxLength: 10,
//                     decoration: _inputDecoration('Mobile Number'),
//                     validator: (value) {
//                       if (value == null || value.isEmpty) {
//                         return 'Please enter mobile number';
//                       }
//                       if (value.length != 10) {
//                         return 'Enter 10 digit mobile number';
//                       }
//                       return null;
//                     },
//                     onFieldSubmitted: (_) => _otpFocus.requestFocus(),

//                     // onFieldSubmitted: (_) => FocusScope.of(context).unfocus(),
//                   ),

//                   const SizedBox(height: 10),

//                   /// OTP FIELD
//                   TextFormField(
//                     focusNode: _otpFocus,
//                     controller: otpController,
//                     keyboardType: TextInputType.phone,
//                     textInputAction: TextInputAction.done,
//                     maxLength: 4,
//                     decoration: _inputDecoration('Enter OTP'),
//                     validator: (value) {
//                       if (value == null || value.isEmpty) {
//                         return 'Enter OTP';
//                       }
//                       if (value.length != 4) {
//                         return 'Enter 4 digit OTP';
//                       }
//                       return null;
//                     },
//                   ),

//                   const SizedBox(height: 20),

//                   /// GO BUTTON
//                   RawMaterialButton(
//                     onPressed: _isLoading
//                         ? null
//                         : () {
//                             if (_formKey.currentState!.validate()) {
//                               _login();
//                             }
//                           },
//                     fillColor: Colors.black,
//                     elevation: 2,
//                     padding: const EdgeInsets.all(18),
//                     shape: const CircleBorder(),
//                     child: _isLoading
//                         ? const SizedBox(
//                             width: 22,
//                             height: 22,
//                             child: CircularProgressIndicator(
//                               strokeWidth: 2,
//                               color: Colors.white,
//                             ),
//                           )
//                         : const Text(
//                             'Go',
//                             style: TextStyle(color: Colors.white),
//                           ),
//                   ),

//                   // const SizedBox(height: 20),

//                   /// DIVIDER
//                   // const _OrDivider(),

//                   // const SizedBox(height: 20),

//                   /// GOOGLE LOGIN
//                   // GestureDetector(
//                   //   onTap: _isLoading ? null : _handleGoogleSignIn,
//                   //   child: const _GoogleButton(),
//                   // ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   InputDecoration _inputDecoration(String label) {
//     return InputDecoration(
//       labelText: label,
//       counterText: '',
//       border: const OutlineInputBorder(
//         borderRadius: BorderRadius.all(Radius.circular(10)),
//       ),
//       contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
//       errorBorder: const OutlineInputBorder(
//         borderRadius: BorderRadius.all(Radius.circular(10)),
//         borderSide: BorderSide(color: Colors.red, width: 2),
//       ),
//       focusedErrorBorder: const OutlineInputBorder(
//         borderRadius: BorderRadius.all(Radius.circular(10)),
//         borderSide: BorderSide(color: Colors.red, width: 2),
//       ),
//     );
//   }
// }

// /* -------------------- SMALL WIDGETS (Performance Boost) -------------------- */

// class _LoginLogo extends StatelessWidget {
//   const _LoginLogo();

//   @override
//   Widget build(BuildContext context) {
//     return CircleAvatar(
//       radius: 80,
//       backgroundColor: Colors.black,
//       child: CircleAvatar(
//         radius: 73,
//         backgroundColor: Colors.white,
//         child: SvgPicture.asset(
//           'assets/images/login_logo.svg',
//           fit: BoxFit.contain,
//         ),
//       ),
//     );
//   }
// }

// class _OrDivider extends StatelessWidget {
//   const _OrDivider();

//   @override
//   Widget build(BuildContext context) {
//     return const Row(
//       children: [
//         Expanded(child: Divider(thickness: 1)),
//         Padding(
//           padding: EdgeInsets.symmetric(horizontal: 8),
//           child: Text('Or'),
//         ),
//         Expanded(child: Divider(thickness: 1)),
//       ],
//     );
//   }
// }

// class _GoogleButton extends StatelessWidget {
//   const _GoogleButton();

//   @override
//   Widget build(BuildContext context) {
//     return CircleAvatar(
//       radius: 22,
//       backgroundColor: Colors.black,
//       child: CircleAvatar(
//         radius: 21,
//         backgroundColor: Colors.white,
//         child: SvgPicture.asset(
//           'assets/icons/google.svg',
//           width: 20,
//           height: 20,
//         ),
//       ),
//     );
//   }
// }

// Widget _DoneButton(FocusNode node) {
//   return GestureDetector(
//     onTap: () => node.unfocus(),
//     child: Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16),
//       child: Text(
//         "Done",
//         style: const TextStyle(
//           fontSize: 16,
//           fontWeight: FontWeight.w700,
//           color: Colors.blue,
//         ),
//       ),
//     ),
//   );
// }
