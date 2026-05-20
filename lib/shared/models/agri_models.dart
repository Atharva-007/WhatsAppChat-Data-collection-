enum CropHealthStatus { excellent, good, watch, critical }

class GeoPoint {
  const GeoPoint({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;

  factory GeoPoint.fromJson(Map<String, dynamic> json) {
    return GeoPoint(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    'latitude': latitude,
    'longitude': longitude,
  };
}

class FarmerProfile {
  const FarmerProfile({
    required this.id,
    required this.fullName,
    required this.phone,
    required this.languageCode,
    required this.district,
    required this.state,
  });

  final String id;
  final String fullName;
  final String phone;
  final String languageCode;
  final String district;
  final String state;

  factory FarmerProfile.fromJson(Map<String, dynamic> json) {
    return FarmerProfile(
      id: json['id'] as String,
      fullName: json['full_name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      languageCode: json['language_code'] as String? ?? 'en',
      district: json['district'] as String? ?? '',
      state: json['state'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'full_name': fullName,
    'phone': phone,
    'language_code': languageCode,
    'district': district,
    'state': state,
  };
}

class Farm {
  const Farm({
    required this.id,
    required this.ownerId,
    required this.name,
    required this.crop,
    required this.village,
    required this.boundary,
    required this.acres,
    required this.isActive,
  });

  final String id;
  final String ownerId;
  final String name;
  final String crop;
  final String village;
  final List<GeoPoint> boundary;
  final double acres;
  final bool isActive;

  factory Farm.fromJson(Map<String, dynamic> json) {
    final boundaryJson = (json['boundary'] as List? ?? const []);
    return Farm(
      id: json['id'] as String,
      ownerId: json['owner_id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      crop: json['crop'] as String? ?? '',
      village: json['village'] as String? ?? '',
      boundary: boundaryJson
          .map((item) => GeoPoint.fromJson(Map<String, dynamic>.from(item)))
          .toList(growable: false),
      acres: (json['acres'] as num? ?? 0).toDouble(),
      isActive: json['is_active'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'owner_id': ownerId,
    'name': name,
    'crop': crop,
    'village': village,
    'boundary': boundary.map((point) => point.toJson()).toList(),
    'acres': acres,
    'is_active': isActive,
  };

  Farm copyWith({
    String? id,
    String? ownerId,
    String? name,
    String? crop,
    String? village,
    List<GeoPoint>? boundary,
    double? acres,
    bool? isActive,
  }) {
    return Farm(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      name: name ?? this.name,
      crop: crop ?? this.crop,
      village: village ?? this.village,
      boundary: boundary ?? this.boundary,
      acres: acres ?? this.acres,
      isActive: isActive ?? this.isActive,
    );
  }
}

class AdvisoryCardModel {
  const AdvisoryCardModel({
    required this.id,
    required this.title,
    required this.body,
    required this.priority,
    required this.category,
  });

  final String id;
  final String title;
  final String body;
  final int priority;
  final String category;
}

class ChatMessageModel {
  const ChatMessageModel({
    required this.id,
    required this.text,
    required this.isFarmer,
    required this.createdAt,
    this.imagePath,
  });

  final String id;
  final String text;
  final bool isFarmer;
  final DateTime createdAt;
  final String? imagePath;
}

class WeatherSummary {
  const WeatherSummary({
    required this.temperatureC,
    required this.condition,
    required this.rainChance,
    required this.humidity,
    required this.windKmph,
    required this.alerts,
    required this.forecast,
  });

  final double temperatureC;
  final String condition;
  final double rainChance;
  final int humidity;
  final double windKmph;
  final List<String> alerts;
  final List<ForecastDay> forecast;
}

class ForecastDay {
  const ForecastDay({
    required this.day,
    required this.highC,
    required this.lowC,
    required this.rainChance,
  });

  final String day;
  final double highC;
  final double lowC;
  final double rainChance;
}

class SatelliteInsight {
  const SatelliteInsight({
    required this.ndvi,
    required this.vegetationScore,
    required this.moistureScore,
    required this.stressLabel,
    required this.samples,
  });

  final double ndvi;
  final int vegetationScore;
  final int moistureScore;
  final String stressLabel;
  final List<double> samples;
}

class FarmerNotification {
  const FarmerNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.route,
    required this.read,
  });

  final String id;
  final String title;
  final String body;
  final DateTime createdAt;
  final String route;
  final bool read;
}

class DashboardSnapshot {
  const DashboardSnapshot({
    required this.farms,
    required this.weather,
    required this.advisories,
    required this.satellite,
    required this.notifications,
  });

  final List<Farm> farms;
  final WeatherSummary weather;
  final List<AdvisoryCardModel> advisories;
  final SatelliteInsight satellite;
  final List<FarmerNotification> notifications;
}
