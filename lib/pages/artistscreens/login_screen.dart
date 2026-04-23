import 'dart:async';

import 'package:casting/pages/apiservice/apiservices_artist.dart';
import 'package:casting/utils/snackbar.dart';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:keyboard_actions/keyboard_actions.dart';
import 'package:sms_autofill/sms_autofill.dart';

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
  Timer? _resendTimer;
  int _resendSeconds = 60;
  bool _canResend = false;

  bool _isOtpSent = false;
  bool _isLoading = false;
  String? _otpSentToNumber; // track which number OTP was sent to
  late String _appSignature;

  String _otp = ""; // ✅ Store OTP safely

  late final GoogleSignIn _googleSignIn;

  @override
  void initState() {
    super.initState();
    _mobileFocus = FocusNode();
    _otpFocus = FocusNode();
    _googleSignIn = GoogleSignIn(scopes: const ['email']);
    _googleSignIn.onCurrentUserChanged.listen((_) {});
    _googleSignIn.signInSilently();

    _initAppSignature();
    SmsAutoFill().listenForCode();
  }

  Future<void> _initAppSignature() async {
    _appSignature = await SmsAutoFill().getAppSignature;
    debugPrint("App signature for SMS: $_appSignature");
  }

  @override
  void dispose() {
    _mobileFocus.dispose();
    _otpFocus.dispose();
    mobileController.dispose();
    otpController.dispose();

    SmsAutoFill().unregisterListener();
    _resendTimer?.cancel();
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

// Main code for sending OTP and verifying OTP is now in the respective functions below. The UI will call these functions when needed, and the functions will handle all the logic related to OTP sending and verification, including API calls and state management.
  //---------------- SEND OTP ----------------
  // Future<void> _sendOtp() async {
  //   final mobile = mobileController.text.trim();
  //   if (mobile.length != 10) {
  //     showCustomSnackBar(context, "Enter a valid 10-digit mobile number");
  //     return;
  //   }

  //   setState(() => _isLoading = true);

  //   try {
  //     final isOtpSent = await ApiServicesArtist().senOtp(
  //       context,
  //       'mobile',
  //       'artist',
  //       mobile,
  //     );
  //     if (!mounted) return;

  //     if (isOtpSent) {
  //       setState(() {
  //         _isOtpSent = true;
  //         _otpSentToNumber = mobile;
  //       });
  //       Future.delayed(const Duration(milliseconds: 300), () {
  //         if (!mounted) return;
  //         _otpFocus.requestFocus(); // move cursor to OTP
  //       });
  //       _startResendTimer();
  //       showCustomSnackBar(context, 'OTP sent successfully');
  //     }
  //   } catch (e) {
  //     if (!mounted) return;
  //     showCustomSnackBar(context, 'Failed to send OTP');
  //   } finally {
  //     if (mounted) setState(() => _isLoading = false);
  //   }
  // }

  // /// ---------------- VERIFY OTP ----------------
  // Future<void> _verifyOtp() async {
  //   final mobile = mobileController.text.trim();
  //   final otp = _otp.trim(); // ✅ Use variable instead of controller

  //   if (_otpSentToNumber == null || mobile != _otpSentToNumber) {
  //     showCustomSnackBar(
  //         context, 'You changed the number, please send OTP again');
  //     setState(() {
  //       _isOtpSent = false; // hide OTP field
  //     });
  //     return;
  //   }

  //   if (otp.length != 6) {
  //     showCustomSnackBar(context, 'Enter a 6-digit OTP');
  //     return;
  //   }

  //   setState(() => _isLoading = true);

  //   try {
  //     await ApiServicesArtist().verifyOtp(
  //       context,
  //       mobile,
  //       otp,
  //     );
  //   } catch (e) {
  //     if (!mounted) return;
  //     showCustomSnackBar(context, 'OTP verification failed');
  //   } finally {
  //     if (mounted) setState(() => _isLoading = false);
  //   }
  // }

  Future<void> _sendStaticOTP() async {
    final enteredMobile = mobileController.text.trim();

    if (enteredMobile.length != 10) {
      showCustomSnackBar(
        context,
        'Enter valid 10-digit mobile number',
      );
      return;
    }

    if (!_isOtpSent) {
      await _requestOtp(enteredMobile);
      return;
    }

    if (_otpSentToNumber != enteredMobile) {
      _resetOtpState();
      showCustomSnackBar(context, 'Mobile number changed. Tap Go again');
      return;
    }

    final enteredOtp = _otp.trim();
    if (enteredOtp.length != 6) {
      showCustomSnackBar(context, 'Enter valid 6-digit OTP');
      return;
    }

    setState(() => _isLoading = true);
    try {
      await ApiServicesArtist().aLogin(
        context,
        'mobile',
        'artist',
        '+91$enteredMobile',
        otp: enteredOtp,
      );
    } catch (e) {
      if (!mounted) return;
      showCustomSnackBar(context, 'Temporary static login failed');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _requestOtp(String mobile) async {
    setState(() => _isLoading = true);
    try {
      final isOtpSent = await ApiServicesArtist().senOtp(
        context,
        'mobile',
        'artist',
        mobile,
      );

      if (!mounted || !isOtpSent) return;

      setState(() {
        _isOtpSent = true;
        _otpSentToNumber = mobile;
        _otp = '';
      });
      _startResendTimer();
      _otpFocus.requestFocus();
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _resendOtp() async {
    final enteredMobile = mobileController.text.trim();
    if (enteredMobile.length != 10) {
      _resetOtpState();
      showCustomSnackBar(context, 'Enter valid 10-digit mobile number');
      return;
    }
    await _requestOtp(enteredMobile);
  }

  void _resetOtpState() {
    if (!mounted) return;
    setState(() {
      _isOtpSent = false;
      _otpSentToNumber = null;
      _otp = '';
    });
  }

  void _onMobileChanged(String value) {
    if (!_isOtpSent) return;
    if (value.trim() != _otpSentToNumber) {
      _resetOtpState();
    }
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    _resendSeconds = 60;
    _canResend = false;

    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_resendSeconds == 0) {
        timer.cancel();
        setState(() => _canResend = true);
      } else {
        setState(() => _resendSeconds--);
      }
    });
  }

  /// ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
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
                    onChanged: _onMobileChanged,
                    decoration: _inputDecoration('Mobile Number'),
                  ),
                  const SizedBox(height: 20),

                  if (_isOtpSent) ...[
                    const SizedBox(height: 20),
                    AutofillGroup(
                      child: PinFieldAutoFill(
                        focusNode: _otpFocus,
                        codeLength: 6,
                        currentCode: _otp, // display the OTP safely
                        cursor: Cursor(
                          width: 2,
                          height: 22,
                          color: Colors.black,
                          enabled: true,
                        ),
                        decoration: BoxLooseDecoration(
                          radius: const Radius.circular(12),
                          strokeWidth: 1.5,
                          strokeColorBuilder: FixedColorBuilder(Colors.grey),
                          bgColorBuilder: FixedColorBuilder(Colors.transparent),
                          textStyle: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w600,
                            color: Colors.black,
                          ),
                        ),
                        onCodeChanged: (code) {
                          if (code != null) _otp = code; // store OTP safely
                        },
                        onCodeSubmitted: (code) {},
                        // onCodeSubmitted: (code) {
                        //   if (code != null && code.length == 6) {
                        //     _otp = code;
                        //     _verifyOtp();
                        //   }
                        // },
                      ),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _canResend
                            ? () {
                                _resendOtp();
                              }
                            // ? () async {
                            //     await _sendOtp();
                            //     _startResendTimer();
                            //   }
                            : null,
                        child: Text(
                          _canResend
                              ? 'Resend OTP'
                              : 'Resend OTP ($_resendSeconds s)',
                          style: TextStyle(
                            color: _canResend ? Colors.black : Colors.grey,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 20),

                  /// BUTTON → SEND OTP / VERIFY OTP
                  RawMaterialButton(
                    onPressed: _isLoading ? null : _sendStaticOTP,
                    // onPressed: _isLoading
                    //     ? null
                    //     : () {
                    //         if (!_isOtpSent) {
                    //           _sendOtp();
                    //         } else {
                    //           _verifyOtp();
                    //         }
                    //       },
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
