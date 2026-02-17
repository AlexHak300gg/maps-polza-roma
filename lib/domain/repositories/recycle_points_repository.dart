import '../entities/recycle_point.dart';

abstract class RecyclePointsRepository {
  Future<List<RecyclePoint>> getAllPoints();
  Future<RecyclePoint?> getPointById(int id);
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
  });
  Future<RecyclePoint> updatePoint(RecyclePoint point);
  Future<void> deletePoint(int id);
}