enum WeatherCondition {
  clear('صافٍ'),
  partlyCloudy('غائم جزئياً'),
  cloudy('غائم'),
  lightRain('أمطار خفيفة'),
  thunderstorm('أمطار رعدية'),
  dust('عاصفة رملية');

  const WeatherCondition(this.label);

  final String label;
}

class HourForecast {
  const HourForecast({
    required this.label,
    required this.tempC,
    required this.condition,
    required this.precipitationChance,
  });

  final String label;
  final int tempC;
  final WeatherCondition condition;
  final int precipitationChance;
}

class DayForecast {
  const DayForecast({
    required this.label,
    required this.highC,
    required this.lowC,
    required this.condition,
  });

  final String label;
  final int highC;
  final int lowC;
  final WeatherCondition condition;
}

class WeatherCity {
  const WeatherCity({
    required this.id,
    required this.name,
    required this.state,
    required this.condition,
    required this.tempC,
    required this.feelsLikeC,
    required this.highC,
    required this.lowC,
    required this.humidity,
    required this.windKmh,
    required this.windDirection,
    required this.uvIndex,
    required this.visibilityKm,
    required this.advisory,
    required this.hourly,
    required this.daily,
  });

  final String id;
  final String name;
  final String state;
  final WeatherCondition condition;
  final int tempC;
  final int feelsLikeC;
  final int highC;
  final int lowC;
  final int humidity;
  final int windKmh;
  final String windDirection;
  final int uvIndex;
  final int visibilityKm;
  final String advisory;
  final List<HourForecast> hourly;
  final List<DayForecast> daily;
}
