import 'dart:convert';

import 'package:casting/service/apiservice/apiconstants.dart';
import 'package:casting/model/coremodel/intrest_category_data.dart';
import 'package:casting/model/coremodel/languages_data.dart';
import 'package:casting/model/coremodel/platforms_org_data.dart';
import 'package:http/http.dart' as http;

class ApiServicesCategories {
  Future<List<Intrests>> fetchIntrests() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.intrest_category}'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print(data);
        if (data != null && data['data'] != null) {
          return (data['data'] as List)
              .map((i) => Intrests.fromJson(i))
              .toList();
        } else {
          throw Exception('No data received from server');
        }
      } else {
        print('Server responded with status code ${response.statusCode}');
        throw Exception('Failed to load interests');
      }
    } catch (e) {
      print('Exception occurred: $e');
      throw Exception('Failed to load interests: $e');
    }
  }

  //Languages

  Future<List<Language>> fetchLanguage() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}${ApiConstants.languages}'),
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print(data);
        if (data != null && data['data'] != null) {
          return (data['data'] as List)
              .map((i) => Language.fromJson(i))
              .toList();
        } else {
          throw Exception('No data received from server');
        }
      } else {
        print('Server responded with status code ${response.statusCode}');
        throw Exception('Failed to load languages');
      }
    } catch (e) {
      print('Exception occurred: $e');
      throw Exception('Failed to load languages: $e');
    }
  }

//loginOrg
  Future<List<PlatformData>> fetchPlatformsList() async {
    try {
      final response = await http.get(Uri.parse(
          '${ApiConstants.baseUrl}${ApiConstants.platforms_category}'));

      if (response.statusCode == 200) {
        // Parse the JSON response
        final jsonResponse = json.decode(response.body);
        print(jsonResponse);
        // Create PlatformsOrgData from JSON
        PlatformsOrgData platformsData =
            PlatformsOrgData.fromJson(jsonResponse);

        // Return the list of PlatformData
        return platformsData.data;
      } else {
        throw Exception('Failed to load platforms');
      }
    } catch (e) {
      throw Exception('Failed to load platforms: $e');
    }
  }

  Future<Map<String, dynamic>> get(String endpoint) async {
    final response = await http.get(
      Uri.parse(ApiConstants.baseUrl + endpoint),
      headers: {'Content-Type': 'application/json'},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }

    throw Exception('Network Error: ${response.statusCode}');
  }

  Future<Map<String, dynamic>> post(
    String endpoint, {
    Map<String, String>? headers,
    dynamic body,
  }) async {
    final response = await http.delete(
      Uri.parse(ApiConstants.baseUrl + endpoint),
      headers: {
        'Content-Type': 'application/json',
        if (headers != null) ...headers,
      },
      body: body != null ? jsonEncode(body) : null,
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return jsonDecode(response.body);
    }

    throw Exception('Network Error: ${response.statusCode}');
  }
}
