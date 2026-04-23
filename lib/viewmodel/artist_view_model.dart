import 'package:casting/pages/apiservice/apiservices_artist.dart';
import 'package:casting/pages/model/artistmodel/register_artist_data.dart';
import 'package:flutter/material.dart';

class CreateArtistViewModel extends ChangeNotifier {
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  RegisterArtistData? _createdArtist;
  RegisterArtistData? get createdArtist => _createdArtist;

  final ApiServicesArtist _apiService = ApiServicesArtist();

  Future<void> createArtist(
      BuildContext context,
      String token,
      String loginType,
      String account_type,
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
      bool is_registered,
      String profilePic) async {
    _isLoading = true;
    _error = null;
    _createdArtist = null;
    notifyListeners();

    try {
      _createdArtist = await _apiService.createArtist(
          context,
          token,
          loginType,
          account_type,
          fullname,
          mobile,
          email,
          gender,
          age,
          height,
          weight,
          bio,
          membership,
          location,
          certificates,
          reference,
          is_registered,
          profilePic);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
