import '../../../../shared/models/agri_models.dart';

abstract interface class WeatherRepository {
  Future<WeatherSummary> currentWeather({String? farmId});
}
