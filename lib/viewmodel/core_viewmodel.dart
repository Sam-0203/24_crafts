import 'package:casting/pages/apiservice/apiconstants.dart';
import 'package:casting/pages/model/artistmodel/coremodel/delete_model.dart';
import 'package:casting/pages/model/artistmodel/coremodel/privacy_model.dart';
import 'package:casting/repository/core_repo.dart';
import 'package:casting/utils/sealed_class.dart';
import 'package:casting/utils/storageUtil.dart';
import 'package:flutter/material.dart';

class CoreViewModel extends ChangeNotifier {
  final CoreRepository repository;

  ApiState<PrivacyModel> _state = ApiInitial();
  ApiState<PrivacyModel> get state => _state;

  ApiState<DeleteModel> _deleteState = ApiInitial();
  ApiState<DeleteModel> get deleteState => _deleteState;

  SettingsPageType? _currentPage;
  SettingsPageType? get currentPage => _currentPage;

  CoreViewModel(this.repository);

  Future<void> load(SettingsPageType type) async {
    _currentPage = type;
    _state = ApiLoading();
    notifyListeners();

    try {
      final data = await switch (type) {
        SettingsPageType.privacy => repository.fetechPrivacyPolicy(),
        SettingsPageType.terms => repository.fetechTermsConditions(),
        SettingsPageType.help => repository.fetechAboutus(),
      };

      _state = ApiSuccess(data);
      print(data);
    } catch (e) {
      _state = ApiError(e.toString());
    }

    notifyListeners();
  }

  Future<void> deleteArtist() async {
    _deleteState = ApiLoading();
    notifyListeners();

    try {
      final token = await StorageUtil.getToken('artist');
      if (token == null) {
        _deleteState = ApiError('Token not found');
        notifyListeners();
        return;
      }

      final DeleteModel? response = await repository.deleteArtistAccount(
        endpoint: ApiConstants.deleteArtistAcount,
        token: token,
      );

      if (response != null) {
        _deleteState = ApiSuccess(response);
      } else {
        _deleteState = ApiError('No response from server');
      }
    } catch (e) {
      _deleteState = ApiError(e.toString());
    }

    notifyListeners();
  }

  Future<void> deleteOrg() async {
    _deleteState = ApiLoading();
    notifyListeners();

    try {
      final token = await StorageUtil.getToken('organization');
      if (token == null) {
        _deleteState = ApiError('Token not found');
        notifyListeners();
        return;
      }

      final DeleteModel? response = await repository.deleteArtistAccount(
        endpoint: ApiConstants.deleteOrgAcount,
        token: token,
      );

      if (response != null) {
        _deleteState = ApiSuccess(response);
      } else {
        _deleteState = ApiError('No response from server');
      }
    } catch (e) {
      _deleteState = ApiError(e.toString());
    }

    notifyListeners();
  }

  void clearDeleteState() {
    _deleteState = ApiInitial();
    notifyListeners();
  }
}

enum SettingsPageType {
  privacy,
  terms,
  help,
}
