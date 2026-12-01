import '../seed/seed_data.dart';

abstract class ProfileRepository {
  String get pickupArea;
  bool get notificationsEnabled;
  Future<void> setPickupArea(String area);
  Future<void> setNotificationsEnabled(bool enabled);
  void reset();
}

class MockProfileRepository implements ProfileRepository {
  String _pickupArea = SeedData.pickupAreas.first; // 'Mirpur North'
  bool _notificationsEnabled = true;

  @override
  String get pickupArea => _pickupArea;

  @override
  bool get notificationsEnabled => _notificationsEnabled;

  @override
  Future<void> setPickupArea(String area) async {
    _pickupArea = area;
  }

  @override
  Future<void> setNotificationsEnabled(bool enabled) async {
    _notificationsEnabled = enabled;
  }

  @override
  void reset() {
    _pickupArea = SeedData.pickupAreas.first;
    _notificationsEnabled = true;
  }
}
