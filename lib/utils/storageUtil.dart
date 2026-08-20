import 'package:shared_preferences/shared_preferences.dart';

class StorageUtil {
  static Future<void> saveToken(String loginType, String token) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('token_$loginType', token);
  }

  static Future<String?> getToken(String loginType) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('token_$loginType');
  }

  static Future<void> removeToken(String loginType) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    print('Removing token for loginType: $loginType');
    await prefs.remove('token_$loginType');
  }

  // Save organization name
  static Future<void> saveOrgName(String orgName) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('org_name', orgName);
  }

  // Get organization name
  static Future<String?> getOrgName() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('org_name');
  }

// Remove Org Name
  static Future<void> removeOrgName() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('org_name'); // Pass the key to remove
  }

  // Save Artist name
  static Future<void> saveArtistName(String artistName) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('artist_name', artistName);
  }

  // Get Artist name
  static Future<String?> getArtistName() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('artist_name');
  }

  // Remove Artist Name
  static Future<void> removeArtistName() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('artist_name'); // Pass the key to remove
  }

  // Save artist profile picture URL
  static Future<void> saveArtistProfile(String profileUrl) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('artist_profile', profileUrl);
  }

  // Get artist profile picture URL
  static Future<String?> getArtistProfile() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('artist_profile');
  }

  // Remove artist profile picture URL
  static Future<void> removeArtistProfile() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('artist_profile');
  }

  // Save organization profile
  static Future<void> saveOrgProfile(String orgProfile) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('org_profile', orgProfile);
  }

  // Get organization profile
  static Future<String?> getOrgProfile() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('org_profile');
  }

  // Remove prg profile picture URL
  static Future<void> removeOrgProfile() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('org_profile');
  }

  // Save organization profile
  static Future<void> saveLoginType(String orgProfile) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('loginType', orgProfile);
  }

  // Get organization profile
  static Future<String?> getLoginType() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('loginType');
  }

  // Save login mobile number (10 digits, without country code)
  static Future<void> saveLoginMobile(String mobile) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('loginMobile', mobile);
  }

  // Get login mobile number
  static Future<String?> getLoginMobile() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('loginMobile');
  }

  // Save bool value (example: onboarding_done)
  static Future<void> setBool(String key, bool value) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  // Get bool value
  static Future<bool?> getBool(String key) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool(key);
  }
}
