import '../../../../shared/models/agri_models.dart';

abstract interface class FarmRepository {
  Future<List<Farm>> listFarms();
  Stream<List<Farm>> watchFarms();
  Future<Farm> saveFarm(Farm farm);
  Future<void> deleteFarm(String farmId);
  Future<void> switchActiveFarm(String farmId);
}
