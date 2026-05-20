import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/models/agri_models.dart';
import '../../../farms/presentation/controllers/farm_controller.dart';
import '../../data/repository/supabase_satellite_repository.dart';

final satelliteProvider = FutureProvider<SatelliteInsight>((ref) {
  final activeFarm = ref.watch(activeFarmProvider);
  return ref
      .watch(satelliteRepositoryProvider)
      .latestInsight(farmId: activeFarm?.id);
});
