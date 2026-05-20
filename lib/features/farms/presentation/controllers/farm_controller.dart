import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/utils/acreage_calculator.dart';
import '../../../../shared/models/agri_models.dart';
import '../../data/repository/supabase_farm_repository.dart';

final farmsProvider = StreamProvider<List<Farm>>((ref) {
  return ref.watch(farmRepositoryProvider).watchFarms();
});

final activeFarmProvider = Provider<Farm?>((ref) {
  final farms = ref.watch(farmsProvider).valueOrNull ?? const [];
  if (farms.isEmpty) return null;
  return farms.firstWhere((farm) => farm.isActive, orElse: () => farms.first);
});

final farmControllerProvider =
    AsyncNotifierProvider<FarmController, List<Farm>>(FarmController.new);

class FarmController extends AsyncNotifier<List<Farm>> {
  @override
  Future<List<Farm>> build() {
    return ref.watch(farmRepositoryProvider).listFarms();
  }

  Future<void> saveFarm({
    required String name,
    required String crop,
    required String village,
    required List<GeoPoint> boundary,
    String? id,
  }) async {
    state = const AsyncLoading<List<Farm>>().copyWithPrevious(state);
    state = await AsyncValue.guard(() async {
      final userId = Supabase.instance.client.auth.currentUser?.id ?? '';
      final existing = state.valueOrNull ?? const <Farm>[];
      final farm = Farm(
        id: id ?? '',
        ownerId: userId,
        name: name,
        crop: crop,
        village: village,
        boundary: boundary,
        acres: AcreageCalculator.acresFromPolygon(boundary),
        isActive: existing.isEmpty,
      );
      await ref.read(farmRepositoryProvider).saveFarm(farm);
      return ref.read(farmRepositoryProvider).listFarms();
    });
  }

  Future<void> switchFarm(String farmId) async {
    await ref.read(farmRepositoryProvider).switchActiveFarm(farmId);
    state = AsyncData(await ref.read(farmRepositoryProvider).listFarms());
  }

  Future<void> deleteFarm(String farmId) async {
    await ref.read(farmRepositoryProvider).deleteFarm(farmId);
    state = AsyncData(await ref.read(farmRepositoryProvider).listFarms());
  }
}
