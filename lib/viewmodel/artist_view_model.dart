import 'package:casting/service/apiservice/apiservices_artist.dart';
import 'package:casting/model/artistmodel/register_artist_data.dart';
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
    String profilePic,
    List<int> languages,
    List<int> intersts,
  ) async {
    _isLoading = true;
    _error = null;
    _createdArtist = null;
    notifyListeners();

    try {
      _createdArtist = await _apiService.createArtist(
        context,
        token,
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
        profilePic,
        languages,
        intersts,
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
