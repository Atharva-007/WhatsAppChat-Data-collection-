import 'package:flutter_test/flutter_test.dart';
import 'package:whatsappchatbot/core/utils/acreage_calculator.dart';
import 'package:whatsappchatbot/shared/models/agri_models.dart';

void main() {
  test('acreage calculator returns zero for incomplete polygons', () {
    final acres = AcreageCalculator.acresFromPolygon(const [
      GeoPoint(latitude: 19.0, longitude: 72.0),
      GeoPoint(latitude: 19.1, longitude: 72.1),
    ]);

    expect(acres, 0);
  });
}
