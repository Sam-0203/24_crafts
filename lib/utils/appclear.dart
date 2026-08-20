import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// class AppClear {
//   AppClear._();

//   static Future<void> clearAll() async {
//     // 1️⃣ Clear SharedPreferences
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.clear();

//     // 2️⃣ Clear temporary cache directory
//     final tempDir = await getTemporaryDirectory();
//     if (tempDir.existsSync()) {
//       tempDir.deleteSync(recursive: true);
//     }
//   }
// }

class AppClear {
  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove('token_artist');
    await prefs.remove('token_organization');
    await prefs.remove('loginType');
    await prefs.remove('loginMobile');
    await prefs.remove('artist_name');
    await prefs.remove('artist_profile');
    await prefs.remove('org_name');
    await prefs.remove('org_profile');
  }

  static Future<void> clearAll() async {
    try {
      // Clear SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      // Clear temporary directory
      final tempDir = await getTemporaryDirectory();
      if (tempDir.existsSync()) {
        await tempDir.delete(recursive: true);
      }

      // Clear app support/cache directory
      final cacheDir = await getApplicationSupportDirectory();
      if (cacheDir.existsSync()) {
        await cacheDir.delete(recursive: true);
      }
    } catch (e) {
      debugPrint('Error clearing app data: $e');
    }
  }
}
