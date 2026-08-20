import 'package:casting/service/apiservice/apiconstants.dart';
import 'package:casting/service/apiservice/apiservices_categories.dart';
import 'package:casting/model/coremodel/delete_model.dart';
import 'package:casting/model/coremodel/privacy_model.dart';
import 'package:flutter/material.dart';

class CoreRepository {
  final ApiServicesCategories api;

  CoreRepository(this.api);

  Future<PrivacyModel> fetechPrivacyPolicy() async {
    final json = await api.get(ApiConstants.privacy_policy);
    print(json);
    return PrivacyModel.fromJson(json);
  }

  Future<PrivacyModel> fetechTermsConditions() async {
    final json = await api.get(ApiConstants.terms_conditions);
    return PrivacyModel.fromJson(json);
  }

  Future<PrivacyModel> fetechAboutus() async {
    final json = await api.get(ApiConstants.about_us);
    return PrivacyModel.fromJson(json);
  }

  
 Future<DeleteModel?> deleteArtistAccount({
    required String endpoint,
    required String token,
  }) async {
    try {
      final json = await api.post(
        endpoint,
        headers: {
          'Authorization': 'Token $token',
          'Content-Type': 'application/json',
        },
      );

      if (json != null) {
        return DeleteModel.fromJson(json);
      }

      return null;
    } catch (e) {
      debugPrint('Delete account error: $e');
      return null;
    }
  }
}
