import 'dart:async';

import 'package:casting/service/apiservice/apiservices_artist.dart';
import 'package:casting/utils/snackbar.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  late final FocusNode _mobileFocus;
  late final FocusNode _otpFocus;
  Timer? _resendTimer;
  int _resendSeconds = 60;
  bool _canResend = false;

  bool _isOtpSent = false;
  bool _isLoading = false;
  String? _otpSentToNumber;
  late String _appSignature;

  String _otp = "";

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
    SmsAutoFill().code.listen((code) {
      if (!mounted) return;
      if (code.length == 6) {
        setState(() => _otp = code);
        _verifyOtp();
      }
    });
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

  // ---------------- VALIDATE MOBILE ----------------
  bool _validateMobile(String mobile,
      {String errorMsg = "Enter a valid 10-digit mobile number"}) {
    if (mobile.length != 10) {
      showCustomSnackBar(context, errorMsg);
      return false;
    }
    return true;
  }

  // ---------------- CORE OTP REQUEST (single source of truth) ----------------
  Future<void> _requestOtp(String mobile) async {
    setState(() => _isLoading = true);
    try {
      final isOtpSent = await ApiServicesArtist().senOtp(context, mobile);
      if (!mounted || !isOtpSent) return;

      setState(() {
        _isOtpSent = true;
        _otpSentToNumber = mobile;
        _otp = '';
      });
      _startResendTimer();

      Future.delayed(const Duration(milliseconds: 300), () {
        if (mounted) _otpFocus.requestFocus();
      });
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ---------------- SEND OTP (initial) ----------------
  Future<void> _sendOtp() async {
    final mobile = mobileController.text.trim();
    if (!_validateMobile(mobile)) return;

    await _requestOtp(mobile);

    if (mounted && _isOtpSent) {
      // OTP send success is handled by the flow state; no snackbar needed here.
    }
  }

  // ---------------- RESEND OTP ----------------
  Future<void> _resendOtp() async {
    final mobile = mobileController.text.trim();
    if (!_validateMobile(mobile,
        errorMsg: 'Enter valid 10-digit mobile number')) {
      _resetOtpState();
      return;
    }
    await _requestOtp(mobile);
  }

  // ---------------- VERIFY OTP ----------------
  Future<void> _verifyOtp() async {
    final mobile = mobileController.text.trim();
    final otp = _otp.trim();

    if (_otpSentToNumber == null || mobile != _otpSentToNumber) {
      showCustomSnackBar(
          context, 'You changed the number, please send OTP again');
      setState(() => _isOtpSent = false);
      return;
    }

    if (otp.length != 6) {
      showCustomSnackBar(context, 'Enter a 6-digit OTP');
      return;
    }

    setState(() => _isLoading = true);

    try {
      await ApiServicesArtist().verifyOtp(context, mobile, otp);
    } catch (e) {
      if (!mounted) return;
      showCustomSnackBar(context, 'OTP verification failed');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // ---------------- RESET OTP STATE ----------------
  void _resetOtpState() {
    if (!mounted) return;
    setState(() {
      _isOtpSent = false;
      _otpSentToNumber = null;
      _otp = '';
    });
  }

  // ---------------- ON MOBILE CHANGED ----------------
  void _onMobileChanged(String value) {
    if (_isOtpSent && value.trim() != _otpSentToNumber) {
      _resetOtpState();
    }
  }

  // ---------------- RESEND TIMER ----------------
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

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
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

                  // MOBILE FIELD
                  TextFormField(
                    focusNode: _mobileFocus,
                    controller: mobileController,
                    keyboardType: TextInputType.number,
                    maxLength: 10,
                    onChanged: _onMobileChanged,
                    inputFormatters: [
                      // Allow only digits
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    decoration: _inputDecoration('Mobile Number'),
                  ),
                  const SizedBox(height: 20),

                  // OTP FIELD
                  if (_isOtpSent) ...[
                    const SizedBox(height: 20),
                    AutofillGroup(
                      child: PinFieldAutoFill(
                        focusNode: _otpFocus,
                        codeLength: 6,
                        currentCode: _otp,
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
                          if (code != null) setState(() => _otp = code);
                        },
                        onCodeSubmitted: (code) {
                          if (code.length == 6) {
                            _otp = code;
                            _verifyOtp();
                          }
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _canResend ? _resendOtp : null,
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

                  // BUTTON → SEND OTP / VERIFY OTP
                  RawMaterialButton(
                    onPressed: _isLoading
                        ? null
                        : (_isOtpSent ? _verifyOtp : _sendOtp),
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
      contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),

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
    );
  }
}

// ---------------- SMALL WIDGETS ----------------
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
