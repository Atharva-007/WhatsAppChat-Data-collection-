import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/models/agri_models.dart';
import '../../data/repository/supabase_profile_repository.dart';

final profileProvider = FutureProvider<FarmerProfile?>((ref) {
  return ref.watch(profileRepositoryProvider).currentProfile();
});
