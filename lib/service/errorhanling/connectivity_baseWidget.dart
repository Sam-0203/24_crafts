import 'dart:async';

import 'package:casting/service/errorhanling/noInternet_screen.dart';
import 'package:casting/utils/safe_area_preference.dart';
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityBaseWidget extends StatefulWidget with SafeAreaPreference {
  final Widget child;

  const ConnectivityBaseWidget({
    Key? key,
    required this.child,
  }) : super(key: key);

  @override
  bool get safeAreaTop => child is SafeAreaPreference ? (child as SafeAreaPreference).safeAreaTop : true;

  @override
  bool get safeAreaBottom => child is SafeAreaPreference ? (child as SafeAreaPreference).safeAreaBottom : false;

  @override
  State<ConnectivityBaseWidget> createState() => _ConnectivityBaseWidgetState();
}

class _ConnectivityBaseWidgetState extends State<ConnectivityBaseWidget> {
  final Connectivity _connectivity = Connectivity();
  late StreamSubscription<List<ConnectivityResult>> _subscription;

  bool _isConnected = true;

  @override
  void initState() {
    super.initState();
    _checkInitialConnectivity();
    _listenToConnectivityChanges();
  }

  /// Initial connectivity check
  Future<void> _checkInitialConnectivity() async {
    final result = await _connectivity.checkConnectivity();
    _updateConnectionStatus(result);
  }

  /// Listen to connectivity changes
  void _listenToConnectivityChanges() {
    _subscription = _connectivity.onConnectivityChanged.listen((results) {
      _updateConnectionStatus(results);
    });
  }

  /// ✅ Accepts List<ConnectivityResult>
  void _updateConnectionStatus(List<ConnectivityResult> results) {
    final hasInternet =
        results.isNotEmpty && results.any((r) => r != ConnectivityResult.none);

    if (hasInternet != _isConnected) {
      setState(() {
        _isConnected = hasInternet;
      });
    }
  }

  @override
  void dispose() {
    _subscription.cancel(); // 🔥 avoid memory leaks
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _isConnected ? widget.child : const NoInternetScreen();
  }
}
