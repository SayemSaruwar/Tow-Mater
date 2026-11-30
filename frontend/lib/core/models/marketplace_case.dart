import 'device_type.dart';

class MarketplaceCase {
  const MarketplaceCase({
    required this.id,
    required this.deviceName,
    required this.condition,
    required this.area,
    required this.distanceKm,
    required this.expectedBdt,
    required this.type,
  });

  final String id;
  final String deviceName;
  final String condition;
  final String area;
  final double distanceKm;
  final int expectedBdt;
  final DeviceType type;

  MarketplaceCase copyWith({
    String? id,
    String? deviceName,
    String? condition,
    String? area,
    double? distanceKm,
    int? expectedBdt,
    DeviceType? type,
  }) {
    return MarketplaceCase(
      id: id ?? this.id,
      deviceName: deviceName ?? this.deviceName,
      condition: condition ?? this.condition,
      area: area ?? this.area,
      distanceKm: distanceKm ?? this.distanceKm,
      expectedBdt: expectedBdt ?? this.expectedBdt,
      type: type ?? this.type,
    );
  }
}
