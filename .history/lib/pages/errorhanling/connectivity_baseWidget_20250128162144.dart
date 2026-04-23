import 'package:casting/pages/errorhanling/noInternet_screen.dart';
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityBaseWidget extends StatefulWidget {
  final Widget child;

  const ConnectivityBaseWidget({required this.child, Key? key}) : super(key: key);

  @override
  _ConnectivityBaseWidgetState createState() => _ConnectivityBaseWidgetState();
}

class _ConnectivityBaseWidgetState extends State<ConnectivityBaseWidget> {
  final Connectivity _connectivity = Connectivity();
  bool _isConnected = true;


  @override
  void initState() {
    super.initState();
    _checkConnectivity();
    _connectivity.onConnectivityChanged.listen((List<ConnectivityResult> result) {
      setState(() {
        _isConnected = result.isNotEmpty && result[0] != ConnectivityResult.none;
      });
    });
  }

  Future<void> _checkConnectivity() async {
    var result = await _connectivity.checkConnectivity();
    setState(() {
      _isConnected = result != ConnectivityResult.none;
    });
  }

  @override
  Widget build(BuildContext context) {
    return _isConnected ? widget.child : const NoInternetScreen();
  }
}

//   @override
//   void initState() {
//     super.initState();
//     _checkConnectivity();
//     _connectivity.onConnectivityChanged.listen((ConnectivityResult result) {
//       setState(() {
//         _isConnected = result != ConnectivityResult.none;
//       });
//     });
//   }

//   Future<void> _checkConnectivity() async {
//     var result = await _connectivity.checkConnectivity();
//     setState(() {
//       _isConnected = result != ConnectivityResult.none;
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return _isConnected ? widget.child :  NoInternetScreen();
//   }
// }
