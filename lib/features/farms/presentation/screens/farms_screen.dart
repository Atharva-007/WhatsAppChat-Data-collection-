import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../routes/app_routes.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/async_value_view.dart';
import '../../../../shared/widgets/section_header.dart';
import '../controllers/farm_controller.dart';

class FarmsScreen extends ConsumerWidget {
  const FarmsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final farms = ref.watch(farmControllerProvider);
    return Scaffold(
      appBar: AppBar(title: Text('farms'.tr())),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(AppRoutes.farmEditor),
        icon: const Icon(Icons.add_location_alt_outlined),
        label: Text('create_farm'.tr()),
      ),
      body: SafeArea(
        child: AsyncValueView(
          value: farms,
          onRetry: () => ref.invalidate(farmControllerProvider),
          data: (items) {
            if (items.isEmpty) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.map_outlined, size: 48),
                      const SizedBox(height: 12),
                      Text('empty_state'.tr()),
                      const SizedBox(height: 16),
                      FilledButton.icon(
                        onPressed: () => context.push(AppRoutes.farmEditor),
                        icon: const Icon(Icons.add),
                        label: Text('create_farm'.tr()),
                      ),
                    ],
                  ),
                ),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length + 1,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return SectionHeader(title: 'active_farms'.tr());
                }
                final farm = items[index - 1];
                return AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              farm.name,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                          ),
                          if (farm.isActive)
                            Chip(
                              label: const Text('Active'),
                              avatar: Icon(
                                Icons.check_circle,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text('${farm.crop} - ${farm.village}'),
                      const SizedBox(height: 4),
                      Text('${farm.acres.toStringAsFixed(2)} acres'),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () =>
                                context.push(AppRoutes.farmEditor, extra: farm),
                            icon: const Icon(Icons.edit_location_alt_outlined),
                            label: Text('draw_boundary'.tr()),
                          ),
                          OutlinedButton.icon(
                            onPressed: farm.isActive
                                ? null
                                : () => ref
                                      .read(farmControllerProvider.notifier)
                                      .switchFarm(farm.id),
                            icon: const Icon(Icons.swap_horiz_outlined),
                            label: const Text('Switch'),
                          ),
                          IconButton(
                            tooltip: 'Delete',
                            onPressed: () => ref
                                .read(farmControllerProvider.notifier)
                                .deleteFarm(farm.id),
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
