import '../../domain/entities/recycle_point.dart';

class RecyclePointModel extends RecyclePoint {
  const RecyclePointModel({
    required super.id,
    required super.name,
    required super.type,
    required super.address,
    required super.latitude,
    required super.longitude,
    required super.openingTime,
    required super.closingTime,
    super.websiteUrl,
    super.description,
  });

  factory RecyclePointModel.fromJson(Map<String, dynamic> json) {
    return RecyclePointModel(
      id: json['id'],
      name: json['name'],
      type: json['type'],
      address: json['address'],
      latitude: json['latitude'],
      longitude: json['longitude'],
      openingTime: json['openingTime'],
      closingTime: json['closingTime'],
      websiteUrl: json['websiteUrl'],
      description: json['description'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'openingTime': openingTime,
      'closingTime': closingTime,
      'websiteUrl': websiteUrl,
      'description': description,
    };
  }

  factory RecyclePointModel.fromRecyclePoint(RecyclePoint point) {
    return RecyclePointModel(
      id: point.id,
      name: point.name,
      type: point.type,
      address: point.address,
      latitude: point.latitude,
      longitude: point.longitude,
      openingTime: point.openingTime,
      closingTime: point.closingTime,
      websiteUrl: point.websiteUrl,
      description: point.description,
    );
  }

  RecyclePoint toRecyclePoint() {
    return RecyclePoint(
      id: id,
      name: name,
      type: type,
      address: address,
      latitude: latitude,
      longitude: longitude,
      openingTime: openingTime,
      closingTime: closingTime,
      websiteUrl: websiteUrl,
      description: description,
    );
  }
}