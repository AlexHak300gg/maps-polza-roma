import '../../domain/entities/recycle_point.dart';
import '../../domain/repositories/recycle_points_repository.dart';
import '../database/app_database.dart';

class RecyclePointsRepositoryImpl implements RecyclePointsRepository {
  final AppDatabase _database;

  RecyclePointsRepositoryImpl({required AppDatabase database})
      : _database = database;

  RecyclePoint _mapPointFromData(Map<String, dynamic> data) {
    return RecyclePoint(
      id: data['id'],
      name: data['name'],
      type: data['type'],
      address: data['address'],
      latitude: data['latitude'],
      longitude: data['longitude'],
      openingTime: data['opening_time'],
      closingTime: data['closing_time'],
      websiteUrl: data['website_url'],
      description: data['description'],
    );
  }

  @override
  Future<List<RecyclePoint>> getAllPoints() async {
    final pointsData = await _database.getAllRecyclePoints();
    return pointsData.map(_mapPointFromData).toList();
  }

  @override
  Future<RecyclePoint?> getPointById(int id) async {
    final pointData = await _database.getRecyclePointById(id);
    if (pointData == null) return null;
    return _mapPointFromData(pointData);
  }

  @override
  Future<RecyclePoint> addPoint({
    required String name,
    required String type,
    required String address,
    required double latitude,
    required double longitude,
    required String openingTime,
    required String closingTime,
    String? websiteUrl,
    String? description,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;

    final pointData = {
      'name': name,
      'type': type,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'opening_time': openingTime,
      'closing_time': closingTime,
      'website_url': websiteUrl,
      'description': description,
      'created_at': now,
    };

    final id = await _database.insertRecyclePoint(pointData);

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

  @override
  Future<RecyclePoint> updatePoint(RecyclePoint point) async {
    final pointData = {
      'name': point.name,
      'type': point.type,
      'address': point.address,
      'latitude': point.latitude,
      'longitude': point.longitude,
      'opening_time': point.openingTime,
      'closing_time': point.closingTime,
      'website_url': point.websiteUrl,
      'description': point.description,
    };

    await _database.updateRecyclePoint(point.id, pointData);

    return point;
  }

  @override
  Future<void> deletePoint(int id) async {
    await _database.deleteRecyclePoint(id);
  }
}