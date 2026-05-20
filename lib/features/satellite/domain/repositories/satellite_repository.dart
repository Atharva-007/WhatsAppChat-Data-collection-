import '../../../../shared/models/agri_models.dart';

abstract interface class SatelliteRepository {
  Future<SatelliteInsight> latestInsight({String? farmId});
}
