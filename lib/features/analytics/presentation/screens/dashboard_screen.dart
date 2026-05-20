import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../routes/app_routes.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/async_value_view.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../../satellite/presentation/widgets/ndvi_chart.dart';
import '../providers/dashboard_provider.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboard = ref.watch(dashboardProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text('dashboard'.tr()),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => context.push(AppRoutes.notifications),
            icon: const Icon(Icons.notifications_outlined),
          ),
          IconButton(
            tooltip: 'Profile',
            onPressed: () => context.push(AppRoutes.profile),
            icon: const Icon(Icons.account_circle_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => ref.invalidate(dashboardProvider),
          child: AsyncValueView(
            value: dashboard,
            onRetry: () => ref.invalidate(dashboardProvider),
            data: (snapshot) {
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  SectionHeader(title: 'active_farms'.tr()),
                  const SizedBox(height: 12),
                  _FarmSummary(snapshot: snapshot),
                  const SizedBox(height: 16),
                  _WeatherSummaryCard(snapshot: snapshot),
                  const SizedBox(height: 16),
                  _AdvisoryList(snapshot: snapshot),
                  const SizedBox(height: 16),
                  _SatelliteCard(snapshot: snapshot),
                  const SizedBox(height: 16),
                  _NotificationPreview(snapshot: snapshot),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _FarmSummary extends StatelessWidget {
  const _FarmSummary({required this.snapshot});

  final dynamic snapshot;

  @override
  Widget build(BuildContext context) {
    final farms = snapshot.farms as List;
    final activeFarm = farms.isEmpty
        ? null
        : farms.firstWhere((farm) => farm.isActive, orElse: () => farms.first);
    return AppCard(
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
            child: const Icon(Icons.agriculture_outlined),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activeFarm?.name ?? 'No farm mapped',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  activeFarm == null
                      ? 'Map your first farm to unlock insights'
                      : '${activeFarm.crop} - ${activeFarm.acres.toStringAsFixed(2)} acres',
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => context.go(AppRoutes.farms),
            icon: const Icon(Icons.map_outlined),
          ),
        ],
      ),
    );
  }
}

class _WeatherSummaryCard extends StatelessWidget {
  const _WeatherSummaryCard({required this.snapshot});

  final dynamic snapshot;

  @override
  Widget build(BuildContext context) {
    final weather = snapshot.weather;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'weather'.tr(),
            action: TextButton(
              onPressed: () => context.go(AppRoutes.weather),
              child: const Text('View'),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                '${weather.temperatureC.toStringAsFixed(0)} C',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: Text(weather.condition)),
              Chip(label: Text('${(weather.rainChance * 100).round()}% rain')),
            ],
          ),
        ],
      ),
    );
  }
}

class _AdvisoryList extends StatelessWidget {
  const _AdvisoryList({required this.snapshot});

  final dynamic snapshot;

  @override
  Widget build(BuildContext context) {
    final advisories = snapshot.advisories as List;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(title: 'advisory'.tr()),
          const SizedBox(height: 12),
          if (advisories.isEmpty)
            Text('empty_state'.tr())
          else
            for (final advisory in advisories.take(3)) ...[
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.tips_and_updates_outlined),
                title: Text(advisory.title),
                subtitle: Text(advisory.body),
              ),
            ],
        ],
      ),
    );
  }
}

class _SatelliteCard extends StatelessWidget {
  const _SatelliteCard({required this.snapshot});

  final dynamic snapshot;

  @override
  Widget build(BuildContext context) {
    final satellite = snapshot.satellite;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'satellite'.tr(),
            action: TextButton(
              onPressed: () => context.go(AppRoutes.satellite),
              child: const Text('View'),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(height: 140, child: NdviChart(samples: satellite.samples)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text('NDVI ${satellite.ndvi.toStringAsFixed(2)}'),
              ),
              Chip(label: Text(satellite.stressLabel)),
            ],
          ),
        ],
      ),
    );
  }
}

class _NotificationPreview extends StatelessWidget {
  const _NotificationPreview({required this.snapshot});

  final dynamic snapshot;

  @override
  Widget build(BuildContext context) {
    final notifications = snapshot.notifications as List;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(title: 'notifications'.tr()),
          const SizedBox(height: 8),
          if (notifications.isEmpty)
            Text('empty_state'.tr())
          else
            for (final item in notifications.take(3))
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  item.read
                      ? Icons.notifications_none
                      : Icons.notifications_active_outlined,
                ),
                title: Text(item.title),
                subtitle: Text(item.body),
              ),
        ],
      ),
    );
  }
}
