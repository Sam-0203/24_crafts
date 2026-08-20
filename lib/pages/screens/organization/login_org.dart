import 'package:casting/service/apiservice/apiservices_org.dart';
import 'package:casting/pages/screens/organization/add_details_org.dart';
import 'package:casting/pages/screens/organization/home_screen_org.dart';
import 'package:casting/pages/screens/organization/signup_org.dart';
import 'package:casting/pages/splash/user_selection_screen.dart';
import 'package:casting/utils/app_loadbar.dart';
import 'package:casting/utils/appdialog.dart';
import 'package:casting/utils/snackbar.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class LoginOrg extends StatefulWidget {
  const LoginOrg({super.key});

  @override
  State<LoginOrg> createState() => _LoginOrgState();
}

class _LoginOrgState extends State<LoginOrg> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool _obscureText = true;
  bool isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _togglePasswordVisibility() {
    setState(() => _obscureText = !_obscureText);
  }

  Future<void> _loginOrg() async {
    if (isLoading) return;

    setState(() => isLoading = true);

    try {
      final data = await ApiServiceOrg().loginOrg(
        'organization',
        'email',
        emailController.text.trim(),
        passwordController.text.trim(),
      );
      if (!mounted) return;

      /// ❌ FAILURE CASES
      if (data['status'] == false) {
        final message = data['message'];

        /// 🛑 STOP LOADER BEFORE DIALOG
        if (mounted) {
          setState(() => isLoading = false);
        }

        /// ⛔ ORG NOT VERIFIED
        if (message == "Organization not verified") {
          FocusScope.of(context).unfocus();
          await AppDialog.confirm(
              context: context,
              title: 'Verification in Progress',
              message: 'Your organization is currently under verification.\n\n'
                  'Please allow 1–2 business days to complete the process.',
              confirmText: 'Ok', // no cancel
              confirmColor: const Color.fromRGBO(208, 170, 43, 1));
          return;
        }

        /// ❌ INVALID EMAIL
        if (message == "Something went wrong in login with email api!!!") {
          showCustomSnackBar(context, 'Please enter valid registered email');
          return;
        }

        /// ❌ WRONG PASSWORD
        if (message == "Incorrect password") {
          showCustomSnackBar(context, 'Please enter correct password');
          return;
        }

        showCustomSnackBar(context, message);
        return;
      }

      /// ✅ SUCCESS CASE
      final token = data['data']['token'];
      await StorageUtil.saveToken('organization', token);
      if (!mounted) return;

      final profileData = await ApiServiceOrg().getOrgProfile("Token $token");
      if (!mounted) return;

      await StorageUtil.saveOrgName(profileData.data.fullname);
      await StorageUtil.saveOrgProfile(profileData.data.profilePic);
      if (!mounted) return;

      if (mounted) {
        setState(() => isLoading = false);
      }

      if (profileData.data.isRegistered) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreenOrg()),
          (_) => false,
        );
      } else {
        final loginEmail = emailController.text.trim();
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AddDetailsOrg(initialEmail: loginEmail),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      showCustomSnackBar(context, 'Something went wrong');
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () {
            Navigator.of(context).pop();
            // Navigator.of(context).pushAndRemoveUntil(
            //   MaterialPageRoute(builder: (_) => UserSelctionScreen()),
            //   (route) => false,
            // );
          },
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.only(
              bottom: media.viewInsets.bottom,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  /// LOGO
                  CircleAvatar(
                    backgroundColor: Colors.black,
                    radius: 80,
                    child: CircleAvatar(
                      radius: 75,
                      backgroundColor: Colors.white,
                      child: SvgPicture.asset(
                        'assets/images/signup_logo.svg',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                  const Text('Login up with your Email'),
                  const SizedBox(height: 20),

                  /// EMAIL
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: TextFormField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      maxLength: 35,
                      decoration: InputDecoration(
                        labelText: 'Email',
                        counterText: '',
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 15, vertical: 13),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: Colors.black,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: Colors.black,
                            width: 1,
                          ),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: Colors.black, // 👈 no red
                          ),
                        ),
                        focusedErrorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: Colors.black, // 👈 focused error color
                            width: 1,
                          ),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your email';
                        }
                        final emailRegex =
                            RegExp(r'^[\w-]+(\.[\w-]+)*@[\w-]+(\.[\w-]+)+$');
                        if (!emailRegex.hasMatch(value)) {
                          return 'Please enter a valid email';
                        }
                        return null;
                      },
                    ),
                  ),

                  /// PASSWORD
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: TextFormField(
                        controller: passwordController,
                        obscureText: _obscureText,
                        maxLength: 32,
                        decoration: InputDecoration(
                          labelText: 'Password',
                          counterText: '',
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 15,
                            vertical: 13,
                          ),

                          /// DEFAULT BORDER
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: Colors.black,
                            ),
                          ),

                          /// NORMAL
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: Colors.black,
                            ),
                          ),

                          /// FOCUSED
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: Colors.black,
                              width: 1,
                            ),
                          ),

                          /// ERROR (NO RED)
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: Colors.black,
                            ),
                          ),

                          /// FOCUSED ERROR
                          focusedErrorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: const BorderSide(
                              color: Colors.black,
                              width: 1,
                            ),
                          ),

                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureText
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                            ),
                            color: Colors.black,
                            onPressed: _togglePasswordVisibility,
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your password';
                          }

                          if (value.length < 6) {
                            return 'Password must be at least 6 characters';
                          }

                          return null;
                        },
                      ),
                    ),
                  ),

                  /// LOGIN BUTTON
                  OutlinedButton(
                    onPressed: isLoading
                        ? null
                        : () {
                            if (_formKey.currentState!.validate()) {
                              _loginOrg();
                            }
                          },
                    style: OutlinedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 40, vertical: 12),
                    ),
                    child: isLoading ? AppLoadbar() : const Text('Login'),
                  ),

                  const SizedBox(height: 40),

                  /// SIGN UP
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Do not have an account?  '),
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const SignUpOrg()),
                          );
                        },
                        child: const Text(
                          'Create Account',
                          style: TextStyle(
                            fontSize: 14,
                            color: Color(0xFFDC473C),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
