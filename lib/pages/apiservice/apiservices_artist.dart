// lib/pages/apiservice/apiservices.dart

import 'dart:convert';
import 'package:casting/pages/artistscreens/add_details_artist.dart';
import 'package:casting/pages/artistscreens/home_screen.dart';
import 'package:casting/pages/model/artistmodel/get_album_data.dart';
import 'package:casting/pages/model/artistmodel/get_artist_data.dart';
import 'package:casting/pages/model/artistmodel/get_video_data.dart';
import 'package:casting/pages/model/artistmodel/org_detailed_post_data.dart';
import 'package:casting/pages/model/artistmodel/org_post_list_data.dart';
import 'package:casting/pages/model/artistmodel/register_artist_data.dart';
import 'package:casting/pages/model/artistmodel/update_artist_data.dart';
import 'package:casting/pages/model/orgmodel/org_notification_data.dart';
import 'package:casting/utils/snackbar.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:logging/logging.dart';
import 'apiconstants.dart';

final Logger _logger = Logger('ApiServices');

class ApiServicesArtist {
  final String loginType = 'artist';

//   Future<bool> sendOtp({
//   required BuildContext context,
//   required String mobile,
// }) async {
//   try {
//     final response = await http.post(
//       Uri.parse('${ApiConstants.baseUrl}${ApiConstants.aLogin}'),
//       headers: {'Content-Type': 'application/json'},
//       body: jsonEncode({
//          "account_type": "artist",
//         "login_type": "mobile",
//         "mobile": "+91$mobile",
//       }),
//     );

//     debugPrint("SEND OTP STATUS: ${response.statusCode}");
//     debugPrint("SEND OTP RESPONSE: ${response.body}");

//     final data = jsonDecode(response.body);

//     if (response.statusCode == 200 && data['status'] == true) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(data['message'] ?? 'OTP sent')),
//       );
//       return true;
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(data['message'] ?? 'Failed to send OTP')),
//       );
//       return false;
//     }
//   } catch (e) {
//     debugPrint("SEND OTP ERROR: $e");
//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(content: Text('Something went wrong')),
//     );
//     return false;
//   }
// }

  Future<bool> senOtp(
    BuildContext context,
    String loginType,
    String accountType,
    String mobile,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.sendOTP}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "login_type": loginType,
          "account_type": accountType,
          "mobile": "+91$mobile",
        }),
      );

      debugPrint("SEND OTP RESPONSE: ${response.body}");

      final data = json.decode(response.body);

      if (response.statusCode == 200 && data['status'] == true) {
        return true; // ✅ OTP SENT
      }

      if (!context.mounted) return false;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(data['message'] ?? 'OTP failed')),
      );
      return false;
    } catch (e) {
      debugPrint("SEND OTP ERROR: $e");
      if (!context.mounted) return false;
      showCustomSnackBar(context, 'Something went wrong');
      return false;
    }
  }

  Future<void> verifyOtp(
    BuildContext context,
    String mobile,
    String otp,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.verifyOTP}'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          "mobile": "+91$mobile",
          "otp": otp,
        }),
      );

      debugPrint("VERIFY OTP RESPONSE: ${response.body}");

      // 🚫 Prevent HTML / invalid JSON crash
      if (!response.headers['content-type']!.contains('application/json')) {
        throw Exception('Invalid response from server');
      }

      final data = json.decode(response.body);

      print("verify optp $data");

      // ✅ OTP VERIFIED
      if (response.statusCode == 200 && data['status'] == true) {
        // 🔥 MUST call login again to get token
        await aLogin(
          context,
          'mobile',
          'artist',
          "+91$mobile",
        );
        return;
      }

      // ❌ OTP failed
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(data['message'] ?? 'Invalid OTP')),
      );
    } catch (e) {
      debugPrint("VERIFY OTP ERROR: $e");
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('OTP verification failed')),
      );
    }
  }

  Future<void> aLogin(
    BuildContext context,
    String login_Type,
    String accountType,
    String mobile,
    {String? otp}
  ) async {
    try {
      final payload = <String, dynamic>{
        'login_type': login_Type,
        'account_type': accountType,
        'mobile': mobile,
      };
      if (otp != null && otp.isNotEmpty) {
        payload['otp'] = otp;
      }

      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.aLogin}'),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode(payload),
      );

      print("a login optp $login_Type");

      debugPrint("LOGIN RESPONSE: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);

        if (data['status'] == true &&
            data['data'] != null &&
            data['data']['token'] != null &&
            data['data']['token'].toString().isNotEmpty) {
          final token = data['data']['token'];
          _logger.info('Token: $token');

          await StorageUtil.saveLoginType('mobile');
          await StorageUtil.saveToken(loginType, token);

          print("aLogin $data");

          final profileData =
              await ApiServicesArtist().getProfile("Token $token");
          if (!context.mounted) return;

          if (profileData.isRegistered == true) {
            await StorageUtil.saveArtistName(profileData.fullname);
            await StorageUtil.saveArtistProfile(profileData.profilePic);
            if (!context.mounted) return;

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
        } else {
          throw Exception('Token missing in login response"${response.body}');
        }
      } else {
        throw Exception('Login failed: ${response.body}');
      }
    } catch (e) {
      _logger.severe('LOGIN ERROR: $e');
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Login failed')),
      );
    }
  }

  // Future<String?> verifyOtp(
  //   BuildContext context,
  //   String mobile,
  //   String otp,
  // ) async {
  //   try {
  //     final response = await http.post(
  //       Uri.parse('${ApiConstants.baseUrl}${ApiConstants.verifyOTP}'),
  //       headers: {'Content-Type': 'application/json'},
  //       body: jsonEncode({
  //         "mobile": "+91$mobile",
  //         "otp": otp,
  //       }),
  //     );

  //     debugPrint("VERIFY OTP RESPONSE: ${response.body}");

  //     final data = json.decode(response.body);

  //     if (response.statusCode == 200 &&
  //         data['status'] == true &&
  //         data['data'] != null &&
  //         data['data']['token'] != null) {
  //       print(response.body);
  //       return data['data']['token']; // ✅ RETURN TOKEN
  //     }

  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(content: Text(data['message'] ?? 'Invalid OTP')),
  //     );
  //     return null;
  //   } catch (e) {
  //     debugPrint("VERIFY OTP ERROR: $e");
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(content: Text('OTP verification failed')),
  //     );
  //     return null;
  //   }
  // }

  // // //MOBILE lOGIN
  // Future<void> aLogin(BuildContext context, String login_Type,
  //     String accountType, String mobile) async {
  //   final String loginType = 'artist';
  //   try {
  //     final response = await http.post(
  //       Uri.parse('${ApiConstants.baseUrl}${ApiConstants.aLogin}'),
  //       headers: <String, String>{
  //         'Content-Type': 'application/json; charset=UTF-8',
  //       },
  //       body: jsonEncode({
  //         'login_type': login_Type,
  //         'account_type': accountType,
  //         'mobile': mobile,
  //       }),
  //     );
  //     if (response.statusCode == 200 || response.statusCode == 201) {
  //       final data = json.decode(response.body);
  //       if (data['status']) {
  //         _logger.info('Response data: ${data['data']}');

  //         // Check if 'data' is not null before accessing its properties
  //         if (data['data'] != null && data['data']['token'] != null) {
  //           final token = data['data']['token'];
  //           await StorageUtil.saveLoginType('mobile');

  //           final profileData =
  //               await ApiServicesArtist().getProfile("Token $token");

  //           if (profileData.isRegistered == true) {
  //             final ArtistName = profileData.fullname;
  //             final ArtistProfile = profileData.profilePic;
  //             await StorageUtil.saveArtistName(ArtistName);
  //             await StorageUtil.saveArtistProfile(ArtistProfile);
  //             Navigator.pushAndRemoveUntil(
  //               context,
  //               MaterialPageRoute(builder: (_) => const HomeScreen()),
  //               (route) => false,
  //             );
  //           } else {
  //             Navigator.push(
  //                 context,
  //                 MaterialPageRoute(
  //                     builder: (context) => const AddDetailsArtist()));
  //           }
  //           await StorageUtil.saveToken(loginType, token);
  //           _logger.info('Token: $token');
  //         } else {
  //           _logger.severe('Token is null or data is missing');
  //           throw Exception('Failed to load token');
  //         }
  //       } else {
  //         _logger.severe('API returned an error: ${data['Message']}');
  //         throw Exception('API error: ${data['Message']}');
  //       }
  //     } else {
  //       _logger.severe('Error: ${response.statusCode}');
  //       _logger.severe('Error body: ${response.body}');
  //       throw Exception('Failed to post data: ${response.reasonPhrase}');
  //     }
  //   } catch (e) {
  //     _logger.severe('Exception: $e');
  //     throw Exception('Failed to post data: $e');
  //   }
  // }

  //GOOGLElOGIN
  // Future<void> googleLogin(BuildContext context, String login_Type,
  //     String accountType, String email) async {
  //   final String loginType = 'artist';
  //   try {
  //     final response = await http.post(
  //       Uri.parse('${ApiConstants.baseUrl}${ApiConstants.aLogin}'),
  //       headers: <String, String>{
  //         'Content-Type': 'application/json; charset=UTF-8',
  //       },
  //       body: jsonEncode({
  //         'login_type': login_Type,
  //         'account_type': accountType,
  //         'email': email,
  //       }),
  //     );
  //     if (response.statusCode == 200 || response.statusCode == 201) {
  //       final data = json.decode(response.body);
  //       if (data['status']) {
  //         _logger.info('Response data: ${data['data']}');
  //         // Handle the token or other data here
  //         final token = data['data']['token'];
  //         await StorageUtil.saveLoginType('google');
  //         // await storageUtil.saveToken(token);
  //         await StorageUtil.saveToken(loginType, token);
  //         _logger.info('Token: $token');
  //         print(data);
  //          final profileData =
  //               await ApiServicesArtist().getProfile("Token $token");

  //           if (profileData.isRegistered == true) {
  //             final ArtistName = profileData.fullname;
  //             final ArtistProfile = profileData.profilePic;
  //             await StorageUtil.saveArtistName(ArtistName);
  //             await StorageUtil.saveArtistProfile(ArtistProfile);
  //             Navigator.push(context,
  //                 MaterialPageRoute(builder: (context) => const HomeScreen()));
  //           }else {
  //         Navigator.push(context,
  //             MaterialPageRoute(builder: (context) => AddDetailsArtist()));
  //           }
  //           await StorageUtil.saveToken(loginType, token);
  //       } else {
  //         _logger.severe('API returned an error: ${data['Message']}');
  //         throw Exception('API error: ${data['Message']}');
  //       }
  //     } else {
  //       _logger.severe('Error: ${response.statusCode}');
  //       _logger.severe('Error body: ${response.body}');
  //       throw Exception('Failed to post data: ${response.reasonPhrase}');
  //     }
  //   } catch (e) {
  //     _logger.severe('Exception: $e');
  //     throw Exception('Failed to post data: $e');
  //   }
  // }

  Future<void> googleLogin(BuildContext context, String login_Type,
      String accountType, String email) async {
    final String loginType = 'artist';
    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.aLogin}'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode({
          'login_type': login_Type,
          'account_type': accountType,
          'email': email,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        if (data['status']) {
          _logger.info('Response data: ${data['data']}');

          // Ensure token exists
          if (data['data'] != null && data['data']['token'] != null) {
            final token = data['data']['token'];
            await StorageUtil.saveLoginType('google');

            // Fetch profile data using the token
            final profileData =
                await ApiServicesArtist().getProfile("Token $token");
            if (!context.mounted) return;

            if (profileData.isRegistered == true) {
              // Save additional data
              final artistName = profileData.fullname;
              final artistProfile = profileData.profilePic;
              await StorageUtil.saveArtistName(artistName);
              await StorageUtil.saveArtistProfile(artistProfile);

              // Navigate to HomeScreen
              if (!context.mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const HomeScreen()),
                (route) => false,
              );
            } else {
              // Navigate to AddDetailsArtist if not registered
              if (!context.mounted) return;
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const AddDetailsArtist()));
            }

            // Save the token
            await StorageUtil.saveToken(loginType, token);
            _logger.info('Token: $token');
          } else {
            _logger.severe('Token is null or data is missing');
            throw Exception('Failed to load token');
          }
        } else {
          _logger.severe('API returned an error: ${data['Message']}');
          throw Exception('API error: ${data['Message']}');
        }
      } else {
        _logger.severe('Error: ${response.statusCode}');
        _logger.severe('Error body: ${response.body}');
        throw Exception('Failed to post data: ${response.reasonPhrase}');
      }
    } catch (e) {
      _logger.severe('Exception: $e');
      throw Exception('Failed to post data: $e');
    }
  }

  //fACEBOOKlOGIN
  Future<void> facebookLogin(BuildContext context, String login_Type,
      String accountType, String email) async {
    final String loginType = 'artist';
    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.aLogin}'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode({
          'login_type': login_Type,
          'account_type': accountType,
          'email': email,
        }),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        if (data['status']) {
          _logger.info('Response data: ${data['data']}');
          // Handle the token or other data here
          final token = data['data']['token'];
          // await storageUtil.saveToken(token);
          await StorageUtil.saveToken(loginType, token);
          _logger.info('Token: $token');
          print(data);
          if (!context.mounted) return;
          Navigator.push(
              context, MaterialPageRoute(builder: (context) => HomeScreen()));
        } else {
          _logger.severe('API returned an error: ${data['Message']}');
          throw Exception('API error: ${data['Message']}');
        }
      } else {
        _logger.severe('Error: ${response.statusCode}');
        _logger.severe('Error body: ${response.body}');
        throw Exception('Failed to post data: ${response.reasonPhrase}');
      }
    } catch (e) {
      _logger.severe('Exception: $e');
      throw Exception('Failed to post data: $e');
    }
  }

  //Create Artist

  Future<RegisterArtistData> createArtist(
    BuildContext context,
    String token,
    String loginType,
    String accountType,
    String fullname,
    String mobile,
    String email,
    String gender,
    String age,
    String height,
    String weight,
    String bio,
    String membership,
    String location,
    String certificates,
    String reference,
    bool isRegistered,
    String? profilePic,
  ) async {
    var uri = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.create_artist}');
    var request = http.MultipartRequest('POST', uri)
      ..headers['Authorization'] = token;

    // Add each field individually to the request
    request.fields['login_type'] = loginType;
    request.fields['account_type'] = accountType;
    request.fields['fullname'] = fullname;
    request.fields['mobile'] = mobile;
    request.fields['email'] = email;
    request.fields['gender'] = gender;
    request.fields['age'] = age;
    request.fields['height'] = height;
    request.fields['weight'] = weight;
    request.fields['bio'] = bio;
    request.fields['membership'] = membership;
    request.fields['location'] = location;
    request.fields['certificates'] = certificates;
    request.fields['reference'] = reference;
    request.fields['is_registered'] = isRegistered.toString();

    // Add profile picture as a file if available
    if (profilePic != null && profilePic.isNotEmpty) {
      try {
        var pic = await http.MultipartFile.fromPath('profile_pic', profilePic);
        request.files.add(pic);
        print('Profile pic added: $profilePic');
      } catch (e) {
        print('Error adding profile pic: $e');
      }
    }

    print('Request Fields: ${request.fields}');
    print('Request Headers: ${request.headers}');

    var response = await request.send();
    var responseData = await response.stream.bytesToString();

    print('Response Status: ${response.statusCode}');
    print('Response Headers: ${response.headers}');
    print('Response Body: $responseData');

    print(responseData);

    if (response.statusCode == 200) {
      print(responseData);
      if (!context.mounted) {
        return RegisterArtistData.fromJson(jsonDecode(responseData));
      }
      // Show success SnackBar
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Registered successfully',
            style: TextStyle(color: Colors.white), // Text color
          ),
          backgroundColor: Colors.green, // SnackBar background color
          behavior: SnackBarBehavior
              .floating, // Makes the SnackBar float above the content
          margin: const EdgeInsets.fromLTRB(
              20, 20, 20, 20), // Adjust the margin to simulate gravity
          shape: RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(10), // Optional: Rounded corners
          ),
        ),
      );

      Navigator.of(context).pop();

      // Retrieve the token again
      final artistToken = await StorageUtil.getToken('artist');
      if (artistToken != null) {
        final profileData =
            await ApiServicesArtist().getProfile("Token $artistToken");

        if (profileData.isRegistered == true) {
          final ArtistName = profileData.fullname;
          final ArtistProfile = profileData.profilePic;
          await StorageUtil.saveArtistName(ArtistName);
          await StorageUtil.saveArtistProfile(ArtistProfile);
          // Navigator.push(context,
          //     MaterialPageRoute(builder: (context) => const HomeScreen()));
        }
      } else {
        print('No artist token found.');
      }

      if (!context.mounted) {
        return RegisterArtistData.fromJson(jsonDecode(responseData));
      }
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => const HomeScreen()),
        (Route<dynamic> route) => false, // This removes all previous routes
      );

      return RegisterArtistData.fromJson(jsonDecode(responseData));
    } else {
      throw Exception(
          'Failed to post data: ${response.statusCode} - ${response.reasonPhrase}');
    }
  }

//getProfile

  Future<GetArtistData> getProfile(String token) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.get_profile_artist}'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': token,
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        // Print the entire API response
        final responseData = data['data'];
        print('API Response: $responseData');
        if (responseData != null) {
          return GetArtistData.fromJson(responseData);
        } else {
          throw Exception('No data received from server');
        }
      } else {
        print("${response.body}");
        throw Exception('Failed to load profile data: ${response.body}');
      }
    } catch (e) {
      throw Exception('Failed to load profile data: $e');
    }
  }

// Future<void> updateArtistProfileWithImage(
//   BuildContext context,
//   String token,
//   Map<String, dynamic> updatedData,
//   XFile? imageFile,
// ) async {
//   try {
//     final uri = Uri.parse("${ApiConstants.baseUrl}${ApiConstants.upadate_profile}");
//     var request = http.MultipartRequest("PATCH", uri);

//     request.headers['Authorization'] = token;

//     // -----------------------------
//     // 1️⃣ Add normal string fields
//     // -----------------------------
//     updatedData.forEach((key, value) {
//       if (value is! List) {
//         request.fields[key] = value.toString();
//       }
//     });

//     // -----------------------------
//     // 2️⃣ Add list fields as MultipartFile.fromString
//     // -----------------------------
//     updatedData.forEach((key, value) {
//       if (value is List) {
//         for (var v in value) {
//           request.files.add(
//             http.MultipartFile.fromString(key, v.toString()),
//           );
//         }
//       }
//     });

//     // -----------------------------
//     // 3️⃣ Add optional image
//     // -----------------------------
//     if (imageFile != null) {
//       request.files.add(
//         await http.MultipartFile.fromPath(
//           'profile_pic', // must match backend field name
//           imageFile.path,
//         ),
//       );
//     }

//     // -----------------------------
//     // 4️⃣ Send request
//     // -----------------------------
//     final streamedResponse = await request.send();
//     final response = await http.Response.fromStream(streamedResponse);

//     print("Status: ${response.statusCode}");
//     print("Body: ${response.body}");

//     if (response.statusCode != 200 && response.statusCode != 201) {
//       throw Exception('Failed to update profile: ${response.body}');
//     }
//   } catch (e) {
//     print("Update Profile Error: $e");
//     rethrow;
//   }
// }

// updateArtistDetails

  Future<UpdateArtistData> updateProfile(BuildContext context, String token,
      Map<String, dynamic> updatedData) async {
    try {
      List<int> normalizeIdList(dynamic value) {
        if (value is! List) return <int>[];
        final ids = <int>[];
        for (final item in value) {
          if (item is int) {
            ids.add(item);
          } else if (item is Map && item['id'] is int) {
            ids.add(item['id'] as int);
          } else if (item is String) {
            final parsed = int.tryParse(item);
            if (parsed != null) ids.add(parsed);
          }
        }
        return ids;
      }

      final payload = Map<String, dynamic>.from(updatedData);
      final normalizedLanguages = normalizeIdList(payload['languages']);
      final normalizedInterests =
          normalizeIdList(payload['interests'] ?? payload['intersts']);

      if (normalizedLanguages.isNotEmpty) {
        payload['languages'] = normalizedLanguages;
      }
      if (normalizedInterests.isNotEmpty) {
        payload['interests'] = normalizedInterests;
        payload['intersts'] = normalizedInterests;
      }

      final requestBody = json.encode(payload);
      print('Update profile request body: $requestBody');

      final response = await http.patch(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.upadate_profile}'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': token,
        },
        body: requestBody,
      );

      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('API Response editArtistDetails: $data');
        final responseData = data['data'];
        if (responseData != null) {
          String artistName = responseData['fullname'];
          String artistProfile = responseData['profile_pic'];

          await StorageUtil.saveArtistName(artistName);
          await StorageUtil.saveArtistProfile(artistProfile);

          return UpdateArtistData.fromJson(responseData);
        } else {
          throw Exception('No data received from server');
        }
      } else {
        print('Exception: ${response.body}');
        throw Exception('Failed to update profile: ${response.statusCode}');
      }
    } catch (e) {
      print('Exception: $e');
      throw Exception('Failed to update profile: $e');
    }
  }

  Future<UpdateArtistData> updateProfilePicture(
    BuildContext context,
    String token,
    XFile profilePic,
  ) async {
    try {
      final uri =
          Uri.parse('${ApiConstants.baseUrl}${ApiConstants.upadate_profile}');
      var request = http.MultipartRequest('PATCH', uri);

      request.headers['Authorization'] = token;
      request.files.add(
          await http.MultipartFile.fromPath('profile_pic', profilePic.path));

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data != null) {
          // Handle nullable fields in data
          return UpdateArtistData.fromJson(data);
        } else {
          throw Exception('No data received from server');
        }
      } else {
        print('Exception: ${response.body}');
        throw Exception(
            'Failed to update profile picture: ${response.statusCode}');
      }
    } catch (e) {
      print('Exception: $e');
      throw Exception('Failed to update profile picture: $e');
    }
  }

  Future<void> updateCertificate(
    BuildContext context,
    String token,
    XFile certificateFile,
  ) async {
    try {
      final uri =
          Uri.parse('${ApiConstants.baseUrl}${ApiConstants.upadate_profile}');
      var request = http.MultipartRequest('PATCH', uri);

      request.headers['Authorization'] = token;
      request.files.add(await http.MultipartFile.fromPath(
          'certifications', certificateFile.path));

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data != null) {
          // Handle nullable fields in data if needed
          print('Certificate uploaded successfully');
        } else {
          throw Exception('No data received from server');
        }
      } else if (response.statusCode == 413) {
        throw Exception(
          'Certificate file is too large for server upload limit (413).',
        );
      } else {
        throw Exception('Failed to update certificate: ${response.statusCode}');
      }
    } catch (e) {
      print('Exception: $e');
      throw Exception('Failed to update certificate: $e');
    }
  }

  //Getalubumdata
  Future<GetAlbumData?> getAlbum(String token) async {
    try {
      final response = await http.get(
          Uri.parse('${ApiConstants.baseUrl}${ApiConstants.get_album}'),
          headers: {
            'Content-Type': 'application/json; charset=UTF-8',
            'Authorization': token,
          });

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print(data);
        if (data != null) {
          return GetAlbumData.fromJson(data);
        }
      } else {
        print('Failed to load album data');
      }
    } catch (e) {
      print('Error: $e');
    }
    return null;
  }

  //addAlbum
  Future<void> addAlbum(String token, String profilePic) async {
    if (profilePic.isEmpty) {
      throw Exception('Image path is empty');
    }

    final uri = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.add_album}');
    final request = http.MultipartRequest('POST', uri)
      ..headers['Authorization'] = token
      ..files.add(await http.MultipartFile.fromPath('image', profilePic));

    final response = await request.send();
    final responseBody = await response.stream.bytesToString();

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(
        'Failed to upload album image (${response.statusCode}): $responseBody',
      );
    }
  }

//getVideos
  // Future<GetVideoData?> getVideo(String token) async {
  //   try {
  //     final response = await http.get(
  //         Uri.parse('${ApiConstants.baseUrl}${ApiConstants.get_video}'),
  //         headers: {
  //           'Content-Type': 'application/json; charset=UTF-8',
  //           'Authorization': token,
  //         });

  //     if (response.statusCode == 200) {
  //       final data = json.decode(response.body);
  //       print('Video data: $data'); // Log the response data
  //       if (data != null) {
  //         return GetVideoData.fromJson(data);
  //       }
  //     } else {
  //       print('Failed to load video data. Status code: ${response.statusCode}');
  //     }
  //   } catch (e) {
  //     throw Exception('ERROR $e');
  //   }
  //   return null;
  // }

  Future<GetVideoData?> getVideo(String token) async {
    try {
      // Make the HTTP GET request
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.get_video}'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': token,
        },
      );

      // Check if the response status code is 200 (OK)
      if (response.statusCode == 200) {
        // Decode the JSON response
        final data = json.decode(response.body);
        print('Video data: $data'); // Log the response data

        // Check if data is not null and contains expected structure
        if (data != null && data is Map<String, dynamic>) {
          // Here you might want to check if the 'data' field contains any videos
          if (data['data'] != null &&
              data['data'] is List &&
              data['data'].isNotEmpty) {
            return GetVideoData.fromJson(
                data); // Convert to your GetVideoData model
          } else {
            print('No videos found in the response data.');
            // You might want to return a specific object or handle this case
            return GetVideoData(data: []); // Return an empty list
          }
        }
      } else {
        // Log the error if the status code is not 200
        print('Failed to load video data. Status code: ${response.statusCode}');
      }
    } catch (e) {
      // Handle any exceptions that occur during the request
      throw Exception('Error fetching video data: $e');
    }
    return null; // Return null if no data is found or an error occurs
  }

//add videos
  // Future<VideoData?> addVideo(String token, String videoFilePath) async {
  //   final url = Uri.parse(
  //       '${ApiConstants.baseUrl}${ApiConstants.add_videos}');
  //   final request = http.MultipartRequest('POST', url)
  //     ..headers['Authorization'] = token
  //     ..files.add(await http.MultipartFile.fromPath('video', videoFilePath));

  //   try {
  //     final response = await request.send();

  //     // Handle different status codes
  //     if (response.statusCode == 200) {
  //       final responseBody = await response.stream.bytesToString();
  //       final jsonResponse = jsonDecode(responseBody) as Map<String, dynamic>;
  //       return VideoData.fromJson(
  //           jsonResponse); // Convert JSON to VideoData object
  //     } else {
  //       // You can enhance this part to give user-friendly messages based on the status code
  //       String errorMessage =
  //           'Failed to upload video. Status code: ${response.statusCode}';
  //       if (response.statusCode == 400) {
  //         errorMessage = 'Bad request. Please check the video file.';
  //       } else if (response.statusCode == 401) {
  //         errorMessage = 'Unauthorized. Please log in again.';
  //       } else if (response.statusCode == 500) {
  //         errorMessage = 'Server error. Please try again later.';
  //       }
  //       print(errorMessage);
  //       // Optionally throw an exception or return error information
  //     }
  //   } catch (e) {
  //     print('Error uploading video: $e');
  //     // Consider rethrowing or returning an error object
  //   }
  //   return null;
  // }

  Future<void> addVideo(String token, String videoFilePath) async {
    if (videoFilePath.isEmpty) {
      throw Exception('Video path is empty');
    }

    final url = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.add_videos}');
    final request = http.MultipartRequest('POST', url)
      ..headers['Authorization'] = token
      ..files.add(await http.MultipartFile.fromPath('video', videoFilePath));

    final response = await request.send();
    final responseBody = await response.stream.bytesToString();

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(
        'Failed to upload video (${response.statusCode}): $responseBody',
      );
    }
  }

  //orgPostList

  Future<OrgPostListData> orgPostList(
      BuildContext context, String token) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.get_org_post_list}'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': token,
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print(data);
        if (data != null) {
          return OrgPostListData.fromJson(data);
        } else {
          print('API returned an error: ${data['Message']}');
          throw Exception('No data received from server');
        }
      } else {
        print('Server responded with status code ${response.statusCode}');
        print('Response body: ${response.body}');
        throw Exception(
            'Failed to load interests: Server responded with status code ${response.statusCode}');
      }
    } catch (e) {
      print('Exception occurred: $e');
      throw Exception('Failed to load orgpost: $e');
    }
  }

  // OrgDetailedPost

  Future<OrgDetailedPostData?> orgDetailedPost(String token, int postId) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.org_post_detailed}'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': token,
        },
        body: jsonEncode({
          'post_id': postId,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print(data);
        return OrgDetailedPostData.fromJson(data);
      } else {
        throw Exception('Failed to load post details');
      }
    } catch (e) {
      throw Exception('Failed to load post details: $e');
    }
  }

  //artist connect org
  Future<void> artistOrgConnect(
      BuildContext context, String token, int postId) async {
    final response = await http.post(
      Uri.parse('${ApiConstants.baseUrl}${ApiConstants.artist_connect_org}'),
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': token,
      },
      body: jsonEncode({'post_id': postId}),
    );

    // Parse the response
    final responseBody = jsonDecode(response.body);
    if (!context.mounted) return;

    // Check the message in the response
    if (response.statusCode == 200) {
      final message = responseBody['message'];
      if (message == 'Artist connected to post successfully') {
        print(message);
        // Show success message
        showCustomSnackBar(context,
            "You are successfully connected! You will get a notification by the studio.");
        // ScaffoldMessenger.of(context).showSnackBar(
        //   const SnackBar(
        //     content: Text(
        //       'You are successfully connected! You will get a notification by the studio.',
        //       style: TextStyle(color: Colors.white),
        //     ),
        //     behavior: SnackBarBehavior.floating,
        //     duration: const Duration(seconds: 4),
        //     backgroundColor: Colors.black,
        //   ),
        // );
      } else {
        // Handle unexpected message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$message')),
        );
      }
    } else {
      // Handle error status code
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to connect artist to post')),
      );
    }
  }

  Future<OrgNotificationData> artistNotification(
      BuildContext context, String token) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.artist_notification}'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': token,
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('Notification data: $data');

        // Convert response to OrgNotificationData
        return OrgNotificationData.fromJson(data);
      } else {
        print('Failed to load notification data: ${response.body}');
        throw Exception(
            'Failed to load notification data: ${response.statusCode}');
      }
    } catch (e) {
      print('Exception: Failed to load notification data: $e');
      throw Exception('Exception: Failed to load notification data: $e');
    }
  }

//logout
  Future<void> logout(BuildContext context, String token) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.logout}'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': token, // Make sure the token is formatted correctly
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('Logout successful: $data');
        await StorageUtil.removeToken('artist');
        if (!context.mounted) return;
        showCustomSnackBar(context, 'Logged out successfully');
        // Navigator.pushAndRemoveUntil(
        //     context,
        //     MaterialPageRoute(builder: (context) => const UserSelctionScreen()),
        //     (route) => false);
      } else {
        print('Failed to logout: ${response.statusCode}');
        print('Response body: ${response.body}');
        throw Exception(
            'Failed to logout with status code: ${response.statusCode}');
      }
    } catch (e) {
      print('Exception occurred during logout: $e');
      throw Exception('Failed to logout: $e');
    }
  }
}
