import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../core/config/app_config.dart';
import '../../../../shared/models/agri_models.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../controllers/farm_controller.dart';

class FarmEditorScreen extends ConsumerStatefulWidget {
  const FarmEditorScreen({this.farm, super.key});

  final Farm? farm;

  @override
  ConsumerState<FarmEditorScreen> createState() => _FarmEditorScreenState();
}

class _FarmEditorScreenState extends ConsumerState<FarmEditorScreen> {
  late final TextEditingController _name;
  late final TextEditingController _crop;
  late final TextEditingController _village;
  late List<GeoPoint> _boundary;

  @override
  void initState() {
    super.initState();
    final farm = widget.farm;
    _name = TextEditingController(text: farm?.name ?? '');
    _crop = TextEditingController(text: farm?.crop ?? '');
    _village = TextEditingController(text: farm?.village ?? '');
    _boundary = List<GeoPoint>.from(
      farm?.boundary ??
          const [
            GeoPoint(latitude: 19.0760, longitude: 72.8777),
            GeoPoint(latitude: 19.0775, longitude: 72.8795),
            GeoPoint(latitude: 19.0758, longitude: 72.8810),
          ],
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _crop.dispose();
    _village.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loading = ref.watch(farmControllerProvider).isLoading;
    final config = ref.watch(appConfigProvider);
    final center = _boundary.isEmpty
        ? const LatLng(19.0760, 72.8777)
        : LatLng(_boundary.first.latitude, _boundary.first.longitude);
    final polygonPoints = _boundary
        .map((point) => LatLng(point.latitude, point.longitude))
        .toList(growable: false);

    return Scaffold(
      appBar: AppBar(title: Text('draw_boundary'.tr())),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxWidth < 800;
            final form = _FarmForm(
              name: _name,
              crop: _crop,
              village: _village,
              boundaryCount: _boundary.length,
              loading: loading,
              onClear: () => setState(_boundary.clear),
              onSave: _save,
            );
            final map = ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: config.hasGoogleMapsApiKey
                  ? GoogleMap(
                      initialCameraPosition: CameraPosition(
                        target: center,
                        zoom: 16,
                      ),
                      myLocationButtonEnabled: true,
                      myLocationEnabled: true,
                      polygons: {
                        if (polygonPoints.length >= 3)
                          Polygon(
                            polygonId: const PolygonId('farm_boundary'),
                            points: polygonPoints,
                            fillColor: Theme.of(
                              context,
                            ).colorScheme.primary.withAlpha(55),
                            strokeColor: Theme.of(context).colorScheme.primary,
                            strokeWidth: 3,
                          ),
                      },
                      markers: {
                        for (var i = 0; i < polygonPoints.length; i++)
                          Marker(
                            markerId: MarkerId('point_$i'),
                            position: polygonPoints[i],
                            draggable: true,
                            onDragEnd: (latLng) {
                              setState(() {
                                _boundary[i] = GeoPoint(
                                  latitude: latLng.latitude,
                                  longitude: latLng.longitude,
                                );
                              });
                            },
                          ),
                      },
                      onTap: (latLng) {
                        setState(() {
                          _boundary.add(
                            GeoPoint(
                              latitude: latLng.latitude,
                              longitude: latLng.longitude,
                            ),
                          );
                        });
                      },
                    )
                  : const _MapUnavailable(),
            );

            if (compact) {
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  SizedBox(height: 360, child: map),
                  const SizedBox(height: 16),
                  form,
                ],
              );
            }

            return Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: map),
                  const SizedBox(width: 16),
                  SizedBox(width: 360, child: form),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _save() async {
    await ref
        .read(farmControllerProvider.notifier)
        .saveFarm(
          id: widget.farm?.id,
          name: _name.text.trim(),
          crop: _crop.text.trim(),
          village: _village.text.trim(),
          boundary: _boundary,
        );
    if (mounted) context.pop();
  }
}

class _MapUnavailable extends StatelessWidget {
  const _MapUnavailable();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.map_outlined,
                size: 48,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 12),
              Text(
                'Google Maps is not configured',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              Text(
                'Set GOOGLE_MAPS_API_KEY in .env to draw farm boundaries on the map.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FarmForm extends StatelessWidget {
  const _FarmForm({
    required this.name,
    required this.crop,
    required this.village,
    required this.boundaryCount,
    required this.loading,
    required this.onClear,
    required this.onSave,
  });

  final TextEditingController name;
  final TextEditingController crop;
  final TextEditingController village;
  final int boundaryCount;
  final bool loading;
  final VoidCallback onClear;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: name,
            decoration: const InputDecoration(labelText: 'Farm name'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: crop,
            decoration: const InputDecoration(labelText: 'Crop'),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: village,
            decoration: const InputDecoration(labelText: 'Village'),
          ),
          const SizedBox(height: 16),
          Text('$boundaryCount boundary points'),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: onClear,
            icon: const Icon(Icons.backspace_outlined),
            label: const Text('Clear points'),
          ),
          const SizedBox(height: 12),
          PrimaryButton(
            label: 'save_boundary'.tr(),
            icon: Icons.save_outlined,
            isLoading: loading,
            onPressed: boundaryCount >= 3 ? onSave : null,
          ),
        ],
      ),
    );
  }
}
