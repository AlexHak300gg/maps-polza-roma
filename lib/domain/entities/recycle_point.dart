import 'package:equatable/equatable.dart';

class RecyclePoint extends Equatable {
  final int id;
  final String name;
  final String type;
  final String address;
  final double latitude;
  final double longitude;
  final String openingTime;
  final String closingTime;
  final String? websiteUrl;
  final String? description;

  const RecyclePoint({
    required this.id,
    required this.name,
    required this.type,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.openingTime,
    required this.closingTime,
    this.websiteUrl,
    this.description,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        type,
        address,
        latitude,
        longitude,
        openingTime,
        closingTime,
        websiteUrl,
        description,
      ];

  RecyclePoint copyWith({
    int? id,
    String? name,
    String? type,
    String? address,
    double? latitude,
    double? longitude,
    String? openingTime,
    String? closingTime,
    String? websiteUrl,
    String? description,
  }) {
    return RecyclePoint(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      address: address ?? this.address,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      openingTime: openingTime ?? this.openingTime,
      closingTime: closingTime ?? this.closingTime,
      websiteUrl: websiteUrl ?? this.websiteUrl,
      description: description ?? this.description,
    );
  }

  String get fullWorkingHours {
    return '$openingTime - $closingTime';
  }

  String get coordinatesText {
    return '${latitude.toStringAsFixed(6)}, ${longitude.toStringAsFixed(6)}';
  }

  @override
  String toString() {
    return 'RecyclePoint(id: $id, name: $name, type: $type, address: $address, latitude: $latitude, longitude: $longitude, openingTime: $openingTime, closingTime: $closingTime, websiteUrl: $websiteUrl, description: $description)';
  }
}