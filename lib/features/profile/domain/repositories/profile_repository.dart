import '../../../../shared/models/agri_models.dart';

abstract interface class ProfileRepository {
  Future<FarmerProfile?> currentProfile();
  Future<FarmerProfile> saveProfile(FarmerProfile profile);
}
