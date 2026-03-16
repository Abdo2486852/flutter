import 'package:flutter/material.dart';
import '../models/user_profile.dart';

/// Global profile state shared across screens (Home, Profile, etc.).
class ProfileProvider extends ChangeNotifier {
  UserProfile _profile = const UserProfile();

  UserProfile get profile => _profile;

  /// Replace the entire profile (used on Save).
  void updateProfile(UserProfile newProfile) {
    _profile = newProfile;
    notifyListeners();
  }

  /// Quick helpers for individual fields.
  void updateName(String name) {
    _profile = _profile.copyWith(name: name);
    notifyListeners();
  }

  void updateImage(String? path) {
    if (path == null) {
      _profile = _profile.copyWith(clearImage: true);
    } else {
      _profile = _profile.copyWith(imagePath: path);
    }
    notifyListeners();
  }

  void updateBodyType(String bodyType) {
    _profile = _profile.copyWith(bodyType: bodyType);
    notifyListeners();
  }
}
