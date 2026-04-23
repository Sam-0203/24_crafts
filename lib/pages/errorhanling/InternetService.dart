import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

  class InternetService {
    // Singleton
    InternetService._internal();
    static final InternetService _instance = InternetService._internal();
    factory InternetService() => _instance;

    final Connectivity _connectivity = Connectivity();
    final StreamController<bool> _controller = StreamController<bool>.broadcast();

    Stream<bool> get connectionStream => _controller.stream;

    void initialize() {
      _connectivity.onConnectivityChanged.listen((result) {
        final isConnected = result != ConnectivityResult.none;
        _controller.add(isConnected);
      });
    }

    void dispose() {
      _controller.close();
    }
  }
