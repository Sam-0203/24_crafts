import 'dart:convert';

import 'package:casting/pages/apiservice/apiconstants.dart';
// ignore: unused_import
import 'package:casting/pages/model/artistmodel/get_artist_data.dart';
import 'package:casting/pages/model/artistmodel/get_org_videos_data.dart';
import 'package:casting/pages/model/orgmodel/artist_details_data.dart';
import 'package:casting/pages/model/orgmodel/artist_list_Data.dart';
import 'package:casting/pages/model/orgmodel/create_acc_data.dart';
import 'package:casting/pages/model/orgmodel/create_post_data.dart';
import 'package:casting/pages/model/orgmodel/get_org_profile_data.dart';
import 'package:casting/pages/model/orgmodel/liked_list_data.dart';
import 'package:casting/pages/model/orgmodel/likeunlike_data.dart';
import 'package:casting/pages/model/orgmodel/org_get_artist_album_data.dart';
import 'package:casting/pages/model/orgmodel/org_msg_to_artist_data.dart';
import 'package:casting/pages/model/orgmodel/org_notification_data.dart';
import 'package:casting/pages/model/orgmodel/org_register_data.dart';
import 'package:casting/pages/model/orgmodel/update_org_profile_data.dart';
import 'package:casting/pages/organization/home_screen_org.dart';
import 'package:casting/utils/snackbar.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:logging/logging.dart';

final Logger _logger = Logger('ApiServices');

class ApiServiceOrg {
//Organization Apis

//createAccount

  // Future<void> createAccOrg(
  //   BuildContext context,
  //   String email,
  //   String password,
  //   String confirm_password,
  //   String login_type,
  //   String account_type,
  // ) async {
  //   try {
  //     final response = await http.post(
  //       Uri.parse('${ApiConstants.baseUrl}${ApiConstants.create_acc_org}'),
  //       headers: <String, String>{
  //         'Content-Type': 'application/json; charset=UTF-8',
  //       },
  //       body: jsonEncode({
  //         'email': email,
  //         'password': password,
  //         'confirm_password': confirm_password,
  //         'login_type': login_type,
  //         'account_type': account_type,
  //       }),
  //     );

  //     if (response.statusCode == 200) {
  //       final data = json.decode(response.body);
  //       final accountResponse = CreateAccountOrg.fromJson(data);

  //       if (accountResponse.status) {
  //         showCustomSnackBar(context, 'Sucessfuly account created');
  //         _logger.info('Response data: ${accountResponse.message}');
  //         Navigator.push(
  //           context,
  //           MaterialPageRoute(builder: (context) => LoginOrg()),
  //         );
  //       } else {
  //         _logger.severe('API returned an error: ${accountResponse.message}');
  //         throw Exception('API error: ${accountResponse.message}');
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

  Future<CreateAccountOrg> createAccOrg(
    String email,
    String password,
    String confirmPassword,
    String loginType,
    String accountType,
  ) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.create_acc_org}'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode({
          'email': email,
          'password': password,
          'confirm_password': confirmPassword,
          'login_type': loginType,
          'account_type': accountType,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print(data);
        return CreateAccountOrg.fromJson(data);
      } else {
        _logger.severe('Error: ${response.statusCode}');
        _logger.severe('Error body: ${response.body}');
        throw Exception(response.reasonPhrase);
      }
    } catch (e) {
      _logger.severe('Exception: $e');
      throw Exception(e.toString());
    }
  }

  //loginOrg

  // Future<void> loginOrg(BuildContext context, String accountType,
  //     String login_Type, String email, String password) async {
  //   final String loginType = 'organization';
  //   try {
  //     final response = await http.post(
  //       Uri.parse('${ApiConstants.baseUrl}${ApiConstants.login_org}'),
  //       headers: <String, String>{
  //         'Content-Type': 'application/json; charset=UTF-8',
  //       },
  //       body: jsonEncode({
  //         'account_type': accountType,
  //         'login_type': login_Type,
  //         'email': email,
  //         'password': password,
  //       }),
  //     );

  //     print('API Response Status Code: ${response.statusCode}');
  //     print('API Response Body: ${response.body}');

  //     if (response.statusCode == 200) {
  //       final data = json.decode(response.body);
  //       final status = data['message'];
  //       if (status ==
  //           false) {
  //         showDialog(
  //             context: context,
  //             builder: (BuildContext context) {
  //               return AlertDialog(
  //                 title: const Text('Verification'),
  //                 backgroundColor: Colors.white,
  //                 content: const Text(
  //                   'Your organization is being verified. Please allow 1-2 business days. ',
  //                   style: TextStyle(fontStyle: FontStyle.normal, fontSize: 14),
  //                 ),
  //                 actions: <Widget>[
  //                   TextButton(
  //                     style: TextButton.styleFrom(
  //                       foregroundColor: Colors.white,
  //                       backgroundColor: const Color.fromRGBO(
  //                           208, 170, 43, 1), // Set the background color here
  //                     ),
  //                     onPressed: () {
  //                       Navigator.of(context).pop();
  //                     },
  //                     child: const Text('Ok'),
  //                   ),
  //                 ],
  //               );
  //             });
  //       } else if (data['message'] ==
  //           "Something went wrong in login with email api!!!") {
  //         showCustomSnackBar(context, 'Please enter valid registered email');
  //       } else if (data['message'] ==
  //           "Organization entered incorrect password!!!") {
  //         showCustomSnackBar(context, 'Please enter correct password');
  //       } else {
  //         final token = data['data']['token'];
  //         final profileData =
  //             await ApiServiceOrg().getOrgProfile("Token $token");
  //         print('Fetched Profile Data: $profileData');

  //         final orgName = profileData.data.fullname;
  //         final orgProfile = profileData.data.profilePic;
  //         await StorageUtil.saveOrgName(orgName);
  //         await StorageUtil.saveOrgProfile(orgProfile);

  //         if (profileData.data.isRegistered) {
  //           Navigator.pushAndRemoveUntil(
  //             context,
  //             MaterialPageRoute(builder: (_) => const HomeScreenOrg()),
  //             (route) => false,
  //           );
  //         } else {
  //           Navigator.push(context,
  //               MaterialPageRoute(builder: (context) => AddDetailsOrg()));
  //         }
  //         await StorageUtil.saveToken(loginType, token);
  //         print(token);
  //         print('Token: $token');
  //       }
  //       // } else {
  //       //   throw Exception('API error: ${data['message']}');
  //       // }
  //     } else {
  //       throw Exception(
  //           'Failed to load data, status code: ${response.statusCode}');
  //     }
  //   } catch (e) {
  //     print('Exception in loginOrg: $e');
  //     throw Exception('Failed to post data: $e');
  //   }
  // }

//   Future<void> loginOrg(
//   BuildContext context,
//   String accountType,
//   String login_Type,
//   String email,
//   String password,
// ) async {
//   final String loginType = 'organization';

//   try {
//     final response = await http.post(
//       Uri.parse('${ApiConstants.baseUrl}${ApiConstants.login_org}'),
//       headers: {'Content-Type': 'application/json; charset=UTF-8'},
//       body: jsonEncode({
//         'account_type': accountType,
//         'login_type': login_Type,
//         'email': email,
//         'password': password,
//       }),
//     );

//     print('API Response Status Code: ${response.statusCode}');
//     print('API Response Body: ${response.body}');

//     if (response.statusCode == 200) {
//       final data = json.decode(response.body);

//       /// 🔹 MOVE STATUS CHECK TO TOP
//       if (data['status'] == false) {

//         /// NOT VERIFIED
//         if (data['message'] == "Organization not verified") {
//           showDialog(
//             context: context,
//             builder: (_) => AlertDialog(
//               title: const Text('Verification'),
//               content: const Text(
//                 'Your organization is being verified. Please allow 1-2 business days.',
//               ),
//               actions: [
//                 TextButton(
//                   onPressed: () => Navigator.pop(context),
//                   child: const Text('Ok'),
//                 ),
//               ],
//             ),
//           );
//           return; // ✅ STOP HERE
//         }

//         /// INVALID EMAIL
//         if (data['message'] ==
//             "Something went wrong in login with email api!!!") {
//           showCustomSnackBar(context, 'Please enter valid registered email');
//           return;
//         }

//         /// WRONG PASSWORD
//         if (data['message'] ==
//             "Organization entered incorrect password!!!") {
//           showCustomSnackBar(context, 'Please enter correct password');
//           return;
//         }

//         return; // safety
//       }

//       /// 🔹 SUCCESS FLOW (UNCHANGED)
//       final token = data['data']['token'];

//       final profileData =
//           await ApiServiceOrg().getOrgProfile("Token $token");

//       final orgName = profileData.data.fullname;
//       final orgProfile = profileData.data.profilePic;

//       await StorageUtil.saveOrgName(orgName);
//       await StorageUtil.saveOrgProfile(orgProfile);
//       await StorageUtil.saveToken(loginType, token);

//       if (profileData.data.isRegistered) {
//         Navigator.pushAndRemoveUntil(
//           context,
//           MaterialPageRoute(builder: (_) => const HomeScreenOrg()),
//           (route) => false,
//         );
//       } else {
//         Navigator.push(
//           context,
//           MaterialPageRoute(builder: (_) => AddDetailsOrg()),
//         );
//       }
//     } else {
//       throw Exception(
//         'Failed to load data, status code: ${response.statusCode}',
//       );
//     }
//   } catch (e) {
//     print('Exception in loginOrg: $e');
//     throw Exception('Failed to post data: $e');
//   }
// }

  Future<Map<String, dynamic>> loginOrg(
    String accountType,
    String loginType,
    String email,
    String password,
  ) async {
    final response = await http.post(
      Uri.parse('${ApiConstants.baseUrl}${ApiConstants.login_org}'),
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode({
        'account_type': accountType,
        'login_type': loginType,
        'email': email,
        'password': password,
      }),
    );

    print('API Status: ${response.statusCode}');
    print('API Body: ${response.body}');

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception(
        'Failed to load data, status code: ${response.statusCode}',
      );
    }
  }

  Future<OrgRegisterData> registerOrg(
    BuildContext context,
    String token,
    String loginType,
    String fullname,
    String mobile,
    String email,
    String bio,
    String location,
    bool isRegistered,
    String profilePic,
  ) async {
    var uri = Uri.parse('${ApiConstants.baseUrl}${ApiConstants.register_org}');
    var request = http.MultipartRequest('POST', uri)
      ..headers['Authorization'] = token
      ..headers['Content-Type'] = 'multipart/form-data';

    // Adding form data fields
    request.fields['login_type'] = loginType;
    request.fields['fullname'] = fullname;
    request.fields['mobile'] = mobile;
    request.fields['email'] = email;
    request.fields['bio'] = bio;
    request.fields['location'] = location;
    request.fields['is_registered'] = isRegistered.toString();

    // Adding profile picture as form data if available
    if (profilePic.isNotEmpty) {
      try {
        var pic = await http.MultipartFile.fromPath('profile_pic', profilePic);
        request.files.add(pic);
      } catch (e) {
        print('Error adding file: $e');
        throw Exception('Error adding file: $e');
      }
    }

    try {
      var response = await request.send();

      if (response.statusCode == 200) {
        var responseData = await response.stream.bytesToString();
        if (!context.mounted) {
          return OrgRegisterData.fromJson(jsonDecode(responseData));
        }

        _dismissProgressDialog(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Registered successfully',
              style: TextStyle(color: Colors.white), // Text color
            ),
            backgroundColor: Colors.green, // SnackBar background color
            behavior: SnackBarBehavior
                .floating, // Makes the SnackBar float above the content
            margin: EdgeInsets.fromLTRB(
                20, 20, 20, 20), // Adjust the margin to simulate gravity
            shape: RoundedRectangleBorder(
              borderRadius:
                  BorderRadius.circular(10), // Optional: Rounded corners
            ),
          ),
        );

        print(responseData);

        Navigator.of(context).pop();

        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => HomeScreenOrg()),
          (Route<dynamic> route) => false, // This removes all previous routes
        );

        return OrgRegisterData.fromJson(jsonDecode(responseData));
      } else {
        var responseData = await response.stream.bytesToString();
        print(
            'Failed to load: ${response.statusCode} - ${response.reasonPhrase}');
        print('Response data: $responseData');
        throw Exception('Failed to post data: ${response.reasonPhrase}');
      }
    } catch (e) {
      print('Exception caught: $e');
      throw Exception('Exception caught: $e');
    }
  }

  void _dismissProgressDialog(BuildContext context) {
    if (!context.mounted) return;
    Navigator.of(context).pop();
  }

//GetOrgProfileData
  Future<GetOrgProfileData> getOrgProfile(String token) async {
    try {
      final response = await http.get(
          Uri.parse('${ApiConstants.baseUrl}${ApiConstants.get_org_profile}'),
          headers: {
            'Content-Type': 'application/json; charset=UTF-8',
            'Authorization': token,
          });

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('Api reponse orggetprofile $data');
        final responseData = data['data'];
        if (responseData != null) {
          print('Api reponse orggetprofile $data');
          String artistName = responseData['fullname'];
          String artistProfile = responseData['profile_pic'];

          await StorageUtil.saveOrgName(artistName);
          await StorageUtil.saveOrgProfile(artistProfile);
          return GetOrgProfileData.fromJson(data);
        } else {
          throw Exception('No data recive from server');
        }
      } else {
        throw Exception('Failed to load profile data: ${response.statusCode}');
      }
    } catch (e) {
      throw ('Failed to load getorgprofile : ${e} ');
    }
  }

  Future<UpdateOrgProfileData> updateOrgProfile(BuildContext context,
      String token, Map<String, dynamic> updatedData) async {
    try {
      final uri = Uri.parse(
          '${ApiConstants.baseUrl}${ApiConstants.update_org_profile}');
      final headers = {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': token,
      };
      final body = json.encode(updatedData);

      print('Request URI: $uri');
      print('Request Headers: $headers');
      print('Request Body: $body');

      final response = await http.patch(
        uri,
        headers: headers,
        body: body,
      );

      print('Response Status Code: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('API Response Data: $data');
        if (data['data'] != null) {
          //  Navigator.of(context).pop(true);

          // Navigator.of(context, rootNavigator: true).push(
          //   MaterialPageRoute(builder: (context) => const ProfilesOrg()),

          // );

          if (context.mounted) {
            showCustomSnackBar(context, 'Updated profile data');
          }
          return UpdateOrgProfileData.fromJson(data);
        } else {
          throw Exception('No data received from server');
        }
      } else {
        throw Exception('Failed to update profile: ${response.statusCode}');
      }
    } catch (e) {
      print('Exception: $e');
      throw Exception('Failed to update profile: $e');
    }
  }

  Future<UpdateOrgProfileData> updateProfilePicture(
    BuildContext context,
    String token,
    XFile profilePic,
  ) async {
    try {
      final uri = Uri.parse(
          '${ApiConstants.baseUrl}${ApiConstants.update_org_profile}');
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
        if (data['data'] != null) {
          // showCustomSnackBar(context, 'Profile picture updated successfully');
          return UpdateOrgProfileData.fromJson(data);
        } else {
          throw Exception('No data received from server');
        }
      } else {
        throw Exception(
            'Failed to update profile picture: ${response.statusCode}');
      }
    } catch (e) {
      print('Exception: $e');
      throw Exception('Failed to update profile picture: $e');
    }
  }

  Future<UpdateOrgProfileData> updateOrgProfileWithImage(
    BuildContext context,
    String token,
    Map<String, dynamic> data,
    XFile? profilePic,
  ) async {
    final uri =
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.update_org_profile}');

    final request = http.MultipartRequest('PATCH', uri);
    request.headers['Authorization'] = token;

    data.forEach((key, value) {
      if (value is List) {
        for (var v in value) {
          request.files.add(
            http.MultipartFile.fromString(key, v.toString()),
          );
        }
      } else {
        request.fields[key] = value.toString();
      }
    });

    if (profilePic != null) {
      request.files.add(
        await http.MultipartFile.fromPath(
          'profile_pic',
          profilePic.path,
        ),
      );
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    print('Response Status: ${response.statusCode}');
    print('Response Body: ${response.body}');

    if (response.statusCode == 200) {
      return UpdateOrgProfileData.fromJson(json.decode(response.body));
    } else {
      throw Exception('Profile update failed: ${response.statusCode}');
    }
  }

//   Future<UpdateOrgProfileData> updateOrgProfileWithImage(
//   BuildContext context,
//   String token,
//   Map<String, dynamic> data,
//   XFile? profilePic,
// ) async {
//   final uri = Uri.parse(
//       '${ApiConstants.baseUrl}${ApiConstants.update_org_profile}');

//   var request = http.MultipartRequest('PATCH', uri);
//   request.headers['Authorization'] = token;

//   data.forEach((key, value) {
//     if (value is List) {
//       for (var v in value) {
//         request.fields.putIfAbsent(key, () => v.toString());
//         request.fields[key] = v.toString();
//       }
//     } else {
//       request.fields[key] = value.toString();
//     }
//   });

//   if (profilePic != null) {
//     request.files.add(
//       await http.MultipartFile.fromPath(
//         'profile_pic',
//         profilePic.path,
//       ),
//     );
//   }

//   final streamedResponse = await request.send();
//   final response = await http.Response.fromStream(streamedResponse);

//   print('Response Status: ${response.statusCode}');
//   print('Response Body: ${response.body}');

//   if (response.statusCode == 200) {
//     return UpdateOrgProfileData.fromJson(json.decode(response.body));
//   } else {
//     throw Exception('Profile update failed: ${response.statusCode}');
//   }
// }

  Future<ArtistListData> artistList(BuildContext context, String token,
      Map<String, List<String>>? filters) async {
    try {
      final url =
          Uri.parse('${ApiConstants.baseUrl}${ApiConstants.artist_list}');

      // Construct query parameters based on filters
      Map<String, String> queryParams = {};
      if (filters != null) {
        if (filters['Interest'] != null && filters['Interest']!.isNotEmpty) {
          queryParams['interests'] = filters['Interest']!.join(',');
        }
        if (filters['Gender'] != null && filters['Gender']!.isNotEmpty) {
          queryParams['gender'] = filters['Gender']!
              .map((g) => g.toLowerCase())
              .join(','); // Convert to lowercase
        }

        if (filters['Language'] != null && filters['Language']!.isNotEmpty) {
          queryParams['languages'] = filters['Language']!.join(',');
        }
      }

      print("Query Parameters: $queryParams"); // Debugging line

      final response = await http.get(
        url.replace(queryParameters: queryParams),
        headers: {
          'Authorization': token,
          'Content-Type': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return ArtistListData.fromJson(data);
      } else {
        throw Exception('Failed to load artist data: ${response.statusCode}');
      }
    } catch (e) {
      print('Error fetching artist list: $e');
      throw Exception('Error fetching artist list: $e');
    }
  }

  //create post
  Future<CreatePostData?> createPost(
      BuildContext context,
      String token,
      String character_title,
      String looking_for,
      String gender,
      String age,
      String last_date) async {
    final response = await http.post(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.create_post}'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': token,
        },
        body: jsonEncode(
          {
            'character_title': character_title,
            'looking_for': looking_for,
            'gender': gender,
            'age': age,
            'last_date': last_date
          },
        ));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      print(data);
      final accountResponse = CreatePostData.fromJson(data);

      if (accountResponse.status) {
        _logger.info('Response data: ${accountResponse.message}');
        print(accountResponse);
      } else {
        _logger.severe('API returned an error: ${accountResponse.message}');
        throw Exception('API error: ${accountResponse.message}');
      }
    } else {
      _logger.severe('Error: ${response.statusCode}');
      _logger.severe('Error body: ${response.body}');
      throw Exception('Failed to post data: ${response.reasonPhrase}');
    }
    return null;
  }

  //Like_unlike artist profile by org
  Future<LikeUnlikeData> like_unlike_action(
      BuildContext context, String token, int artist_id) async {
    try {
      final response = await http.post(
          Uri.parse(
              '${ApiConstants.baseUrl}${ApiConstants.like_unlike_profile}'),
          headers: {
            'Content-Type': 'application/json; charset=UTF-8',
            'Authorization': token,
          },
          body: json.encode({'artist_id': artist_id}));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('resposneData $data');
        return LikeUnlikeData.fromJson(data);
      } else {
        throw Exception('Failed to load profile data: ${response.statusCode}');
      }
    } catch (e) {
      throw ('Failed to post data : ${e} ');
    }
  }

  //Liked List Data

  Future<LikedListData> likedList(BuildContext context, String token) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.liked_list}'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': token,
        },
      );
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('likedList $data');
        final responseData = data['data'];

        if (responseData != null) {
          return LikedListData.fromJson(data);
        } else {
          throw Exception('No data received from server');
        }
      } else {
        print('Failed to load liked data ${response.body}');
        throw Exception('Failed to load liked data ${response.statusCode}');
      }
    } catch (e) {
      print('Failed to load liked data $e');
      throw Exception('Failed to load liked data $e');
    }
  }

  //Artist Detailed api
  Future<ArtistDetilsData> getArtistProfile(
      BuildContext context, String token, int artist_id) async {
    try {
      final response = await http.post(
          Uri.parse(
              '${ApiConstants.baseUrl}${ApiConstants.artist_detiled_profie}'),
          headers: {
            'Content-Type': 'application/json; charset=UTF-8',
            'Authorization': token,
          },
          body: json.encode({'artist_id': artist_id}));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('artistData $data');
        final responseData = data['data'];
        if (responseData != null) {
          return ArtistDetilsData.fromJson(data);
        } else {
          throw Exception('No data recive from server');
        }
      } else {
        throw Exception(
            'Failed to load artistData data ${response.statusCode}');
      }
    } catch (e) {
      print('ex:Failed to load artistData data${e}');
      throw ('ex:Failed to load artistData data${e}');
    }
  }

  //get orgartistalubum
  Future<OrgGetArtistAlbum> orgArtistGetalbum(
      BuildContext context, String token, int artist_id) async {
    try {
      final response = await http.post(
          Uri.parse(
              '${ApiConstants.baseUrl}${ApiConstants.org_artist_getalbum}'),
          headers: {
            'Content-Type': 'application/json; charset=UTF-8',
            'Authorization': token,
          },
          body: json.encode({'artist_id': artist_id}));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('artistData: $data');
        return OrgGetArtistAlbum.fromJson(data);
      } else {
        throw Exception('Failed to load artist data: ${response.statusCode}');
      }
    } catch (e) {
      print('Exception: Failed to load artist data $e');
      throw Exception('Failed to load artist data $e');
    }
  }

  //get orgartistalubum
  Future<GetOrgVideosData> orgArtistVideos(
      BuildContext context, String token, int artist_id) async {
    try {
      final response = await http.post(
          Uri.parse(
              '${ApiConstants.baseUrl}${ApiConstants.org_artist_getvideos}'),
          headers: {
            'Content-Type': 'application/json; charset=UTF-8',
            'Authorization': token,
          },
          body: json.encode({'artist_id': artist_id}));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('artistData: $data');
        return GetOrgVideosData.fromJson(data);
      } else {
        throw Exception('Failed to load artist data: ${response.statusCode}');
      }
    } catch (e) {
      print('Exception: Failed to load artist data $e');
      throw Exception('Failed to load artist data $e');
    }
  }

  //Coonnection to artist
  Future<OrgMsgtoArtistData> orgMessagetoArtist(
      BuildContext context, String token, int artistId, String message) async {
    try {
      final response = await http.post(
        Uri.parse(
            '${ApiConstants.baseUrl}${ApiConstants.org_message_to_artist}'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': token,
        },
        body: json.encode({
          'artist_id': artistId,
          'message': message,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print('Notification data: $data');
        if (context.mounted) {
          Navigator.of(context).pop();
        }
        // ScaffoldMessenger.of(context).showSnackBar(
        //   SnackBar(
        //     content: Text(
        //       'Sent message successfully',
        //       style: TextStyle(color: Colors.white), // Text color
        //     ),
        //     backgroundColor: Colors.green, // SnackBar background color
        //     behavior: SnackBarBehavior
        //         .floating, // Makes the SnackBar float above the content
        //     margin: EdgeInsets.fromLTRB(
        //         20, 20, 20, 20), // Adjust the margin to simulate gravity
        //     shape: RoundedRectangleBorder(
        //       borderRadius:
        //           BorderRadius.circular(10), // Optional: Rounded corners
        //     ),
        //   ),
        // );

        // Convert response to OrgNotificationData
        return OrgMsgtoArtistData.fromJson(data);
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

//OrgNotification
  Future<OrgNotificationData> orgNotification(
      BuildContext context, String token) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.org_notification}'),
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

  //Org Logout

//   Future<void> orgLogout(BuildContext context, String token) async {
//     final response = await http.get(
//       Uri.parse('${ApiConstants.baseUrl}${ApiConstants.org_logout}'),
//       headers: {
//         'Content-Type': 'application/json; charset=UTF-8',
//         'Authorization': token,
//       },
//     );

//     if (response.statusCode == 200) {
//       final data = jsonDecode(response.body);
//       print(data);

//       // Clear stored token
//       await StorageUtil.removeToken('organization');
//       await StorageUtil.removeOrgName();
//       await StorageUtil.removeOrgProfile();

//       // Navigate to login screen or show a confirmation dialog
//       Navigator.pushAndRemoveUntil(
//           context,
//           MaterialPageRoute(builder: (context) => UserSelctionScreen()),
//           (route) => false);

//       // Show a snackbar confirmation
//       showCustomSnackBar(context, 'Logged out successfully');
//     } else {
//       // Handle error
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Logout failed: ${response.reasonPhrase}')),
//       );
//     }
//   }
// }

  Future<bool> orgLogout(String token) async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.org_logout}'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'Authorization': token,
        },
      );

      if (response.statusCode == 200) {
        // Optionally parse response if needed
        debugPrint('Org logout successful');
        return true;
      } else {
        debugPrint(
            'Org logout failed: ${response.statusCode} - ${response.reasonPhrase}');
        return false;
      }
    } catch (e) {
      debugPrint('Org logout error: $e');
      return false;
    }
  }
}
