import 'package:flutter/foundation.dart';

import '../repositories/profile_repository.dart';

class ProfileProvider extends ChangeNotifier {
  ProfileProvider(this._repository);

  final ProfileRepository _repository;

  String get pickupArea => _repository.pickupArea;
  bool get notificationsEnabled => _repository.notificationsEnabled;

  Future<void> setPickupArea(String area) async {
    await _repository.setPickupArea(area);
    notifyListeners();
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    await _repository.setNotificationsEnabled(enabled);
    notifyListeners();
  }

  void reset() {
    _repository.reset();
    notifyListeners();
  }
}
