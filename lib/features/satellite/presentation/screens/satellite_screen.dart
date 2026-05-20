import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/async_value_view.dart';
import '../../../../shared/widgets/section_header.dart';
import '../providers/satellite_provider.dart';
import '../widgets/ndvi_chart.dart';

class SatelliteScreen extends ConsumerWidget {
  const SatelliteScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final insight = ref.watch(satelliteProvider);
    return Scaffold(
      appBar: AppBar(title: Text('satellite'.tr())),
      body: SafeArea(
        child: AsyncValueView(
          value: insight,
          onRetry: () => ref.invalidate(satelliteProvider),
          data: (value) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              SectionHeader(title: 'NDVI visualization'),
              const SizedBox(height: 12),
              AppCard(
                child: SizedBox(
                  height: 220,
                  child: NdviChart(samples: value.samples),
                ),
              ),
              const SizedBox(height: 16),
              GridView.count(
                crossAxisCount: MediaQuery.sizeOf(context).width > 700 ? 3 : 1,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 2.8,
                children: [
                  _MetricTile(
                    label: 'Vegetation score',
                    value: '${value.vegetationScore}/100',
                    icon: Icons.grass_outlined,
                  ),
                  _MetricTile(
                    label: 'Moisture analytics',
                    value: '${value.moistureScore}/100',
                    icon: Icons.water_drop_outlined,
                  ),
                  _MetricTile(
                    label: 'Stress indicator',
                    value: value.stressLabel,
                    icon: Icons.monitor_heart_outlined,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          Icon(icon, size: 30),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label),
                Text(
                  value,
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
