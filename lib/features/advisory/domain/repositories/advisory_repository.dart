import '../../../../shared/models/agri_models.dart';

abstract interface class AdvisoryRepository {
  Future<List<AdvisoryCardModel>> latestAdvisories({String? farmId});
}
