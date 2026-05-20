import '../../shared/models/agri_models.dart';

class AcreageCalculator {
  const AcreageCalculator._();

  static double acresFromPolygon(List<GeoPoint> polygon) {
    if (polygon.length < 3) return 0;

    const earthRadiusMeters = 6378137.0;
    final originLat = polygon.first.latitude * degreesToRadians;
    final points = polygon
        .map((point) {
          final x =
              earthRadiusMeters *
              point.longitude *
              degreesToRadians *
              cosApprox(originLat);
          final y = earthRadiusMeters * point.latitude * degreesToRadians;
          return (x: x, y: y);
        })
        .toList(growable: false);

    var area = 0.0;
    for (var i = 0; i < points.length; i++) {
      final current = points[i];
      final next = points[(i + 1) % points.length];
      area += current.x * next.y - next.x * current.y;
    }
    final squareMeters = area.abs() / 2;
    return squareMeters / 4046.8564224;
  }

  static const degreesToRadians = 0.017453292519943295;

  static double cosApprox(double radians) {
    // Accurate enough for small farm polygons while avoiding an extra import.
    final x2 = radians * radians;
    return 1 - x2 / 2 + x2 * x2 / 24 - x2 * x2 * x2 / 720;
  }
}
