import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/async_value_view.dart';
import '../../../../shared/widgets/section_header.dart';
import '../providers/weather_provider.dart';

class WeatherScreen extends ConsumerWidget {
  const WeatherScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weather = ref.watch(weatherProvider);
    return Scaffold(
      appBar: AppBar(title: Text('weather'.tr())),
      body: SafeArea(
        child: AsyncValueView(
          value: weather,
          onRetry: () => ref.invalidate(weatherProvider),
          data: (summary) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${summary.temperatureC.toStringAsFixed(0)} C',
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(summary.condition),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        Chip(
                          avatar: const Icon(Icons.water_drop_outlined),
                          label: Text(
                            '${(summary.rainChance * 100).round()}% rain',
                          ),
                        ),
                        Chip(
                          avatar: const Icon(Icons.opacity_outlined),
                          label: Text('${summary.humidity}% humidity'),
                        ),
                        Chip(
                          avatar: const Icon(Icons.air_outlined),
                          label: Text('${summary.windKmph} km/h'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SectionHeader(title: '7-day forecast'),
              const SizedBox(height: 12),
              for (final day in summary.forecast)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: AppCard(
                    child: Row(
                      children: [
                        Expanded(child: Text(day.day)),
                        Text(
                          '${day.lowC.toStringAsFixed(0)} / ${day.highC.toStringAsFixed(0)} C',
                        ),
                        const SizedBox(width: 12),
                        Text('${(day.rainChance * 100).round()}%'),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              SectionHeader(title: 'Alerts'),
              const SizedBox(height: 12),
              if (summary.alerts.isEmpty)
                AppCard(child: Text('empty_state'.tr()))
              else
                for (final alert in summary.alerts)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: AppCard(
                      child: Row(
                        children: [
                          const Icon(Icons.warning_amber_outlined),
                          const SizedBox(width: 12),
                          Expanded(child: Text(alert)),
                        ],
                      ),
                    ),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
