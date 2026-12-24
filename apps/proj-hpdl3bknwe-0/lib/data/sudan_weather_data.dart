import 'dart:math' as math;

import '../models/weather_city.dart';
import '../utils/arabic_labels.dart';

class _CitySeed {
  const _CitySeed({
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
}

const List<_CitySeed> _seeds = [
  _CitySeed(
    id: 'khartoum',
    name: 'الخرطوم',
    state: 'ولاية الخرطوم',
    condition: WeatherCondition.clear,
    tempC: 31,
    feelsLikeC: 33,
    highC: 32,
    lowC: 17,
    humidity: 24,
    windKmh: 18,
    windDirection: 'شمالية',
    uvIndex: 8,
    visibilityKm: 12,
    advisory: 'أجواء مشمسة نهاراً وباردة نسبياً بعد الغروب؛ الفرق كبير بين حرارة النهار والليل.',
  ),
  _CitySeed(
    id: 'omdurman',
    name: 'أم درمان',
    state: 'ولاية الخرطوم',
    condition: WeatherCondition.partlyCloudy,
    tempC: 30,
    feelsLikeC: 31,
    highC: 32,
    lowC: 18,
    humidity: 28,
    windKmh: 15,
    windDirection: 'شمالية غربية',
    uvIndex: 7,
    visibilityKm: 10,
    advisory: 'سحب متفرقة وطقس لطيف؛ مناسبة للتنقلات المسائية.',
  ),
  _CitySeed(
    id: 'portsudan',
    name: 'بورتسودان',
    state: 'ولاية البحر الأحمر',
    condition: WeatherCondition.partlyCloudy,
    tempC: 28,
    feelsLikeC: 31,
    highC: 29,
    lowC: 22,
    humidity: 62,
    windKmh: 24,
    windDirection: 'شمالية',
    uvIndex: 6,
    visibilityKm: 14,
    advisory: 'رطوبة ساحلية مرتفعة ورياح نشطة؛ الإحساس بالحرارة أعلى من المقياس.',
  ),
  _CitySeed(
    id: 'kassala',
    name: 'كسلا',
    state: 'ولاية كسلا',
    condition: WeatherCondition.clear,
    tempC: 32,
    feelsLikeC: 34,
    highC: 34,
    lowC: 19,
    humidity: 30,
    windKmh: 12,
    windDirection: 'شمالية',
    uvIndex: 8,
    visibilityKm: 11,
    advisory: 'نهار مشمس وحار نسبياً؛ يُنصح بشرب الماء وتجنب الشمس وقت الظهيرة.',
  ),
  _CitySeed(
    id: 'wadmadani',
    name: 'ود مدني',
    state: 'ولاية الجزيرة',
    condition: WeatherCondition.clear,
    tempC: 31,
    feelsLikeC: 33,
    highC: 33,
    lowC: 18,
    humidity: 27,
    windKmh: 14,
    windDirection: 'شمالية شرقية',
    uvIndex: 8,
    visibilityKm: 12,
    advisory: 'طقس مستقر وأجواء صحوة؛ انخفاض ملموس في الحرارة ليلاً.',
  ),
  _CitySeed(
    id: 'elobeid',
    name: 'الأبيض',
    state: 'ولاية شمال كردفان',
    condition: WeatherCondition.dust,
    tempC: 28,
    feelsLikeC: 26,
    highC: 31,
    lowC: 16,
    humidity: 18,
    windKmh: 34,
    windDirection: 'شمالية شرقية',
    uvIndex: 6,
    visibilityKm: 4,
    advisory: 'رياح نشطة تثير الغبار؛ يُفضّل تغطية الفم والأنف وتقليل الخروج.',
  ),
  _CitySeed(
    id: 'elfashir',
    name: 'الفاشر',
    state: 'ولاية شمال دارفور',
    condition: WeatherCondition.clear,
    tempC: 29,
    feelsLikeC: 28,
    highC: 31,
    lowC: 14,
    humidity: 16,
    windKmh: 20,
    windDirection: 'شمالية شرقية',
    uvIndex: 9,
    visibilityKm: 13,
    advisory: 'أجواء صحوة وجافة مع برودة واضحة بعد منتصف الليل.',
  ),
  _CitySeed(
    id: 'nyala',
    name: 'نيالا',
    state: 'ولاية جنوب دارفور',
    condition: WeatherCondition.partlyCloudy,
    tempC: 30,
    feelsLikeC: 30,
    highC: 32,
    lowC: 16,
    humidity: 22,
    windKmh: 16,
    windDirection: 'شمالية شرقية',
    uvIndex: 9,
    visibilityKm: 12,
    advisory: 'سحب متفرقة وطقس دافئ؛ فرص الأمطار ضعيفة.',
  ),
  _CitySeed(
    id: 'damazin',
    name: 'الدمازين',
    state: 'ولاية النيل الأزرق',
    condition: WeatherCondition.lightRain,
    tempC: 27,
    feelsLikeC: 30,
    highC: 30,
    lowC: 19,
    humidity: 68,
    windKmh: 9,
    windDirection: 'جنوبية غربية',
    uvIndex: 5,
    visibilityKm: 7,
    advisory: 'زخات خفيفة متفرقة؛ اصطحب مظلة صغيرة عند الخروج.',
  ),
  _CitySeed(
    id: 'malakal',
    name: 'الملكال',
    state: 'ولاية أعالي النيل',
    condition: WeatherCondition.thunderstorm,
    tempC: 26,
    feelsLikeC: 30,
    highC: 29,
    lowC: 20,
    humidity: 76,
    windKmh: 11,
    windDirection: 'جنوبية',
    uvIndex: 4,
    visibilityKm: 6,
    advisory: 'فرص أمطار رعدية؛ خذ احتياطك عند التنقل وتجنب الأماكن المكشوفة.',
  ),
  _CitySeed(
    id: 'elgeneina',
    name: 'الجنينة',
    state: 'ولاية غرب دارفور',
    condition: WeatherCondition.clear,
    tempC: 30,
    feelsLikeC: 29,
    highC: 32,
    lowC: 15,
    humidity: 18,
    windKmh: 18,
    windDirection: 'شمالية شرقية',
    uvIndex: 9,
    visibilityKm: 13,
    advisory: 'نهار مشمس وجاف وليالٍ باردة؛ الأجواء مستقرة.',
  ),
  _CitySeed(
    id: 'atbara',
    name: 'عطبرة',
    state: 'ولاية نهر النيل',
    condition: WeatherCondition.clear,
    tempC: 30,
    feelsLikeC: 31,
    highC: 32,
    lowC: 16,
    humidity: 22,
    windKmh: 19,
    windDirection: 'شمالية غربية',
    uvIndex: 8,
    visibilityKm: 12,
    advisory: 'طقس صحو ودافئ نهاراً مع نسيم شمالي غربي.',
  ),
  _CitySeed(
    id: 'dongola',
    name: 'دنقلا',
    state: 'الولاية الشمالية',
    condition: WeatherCondition.clear,
    tempC: 26,
    feelsLikeC: 25,
    highC: 28,
    lowC: 12,
    humidity: 20,
    windKmh: 16,
    windDirection: 'شمالية',
    uvIndex: 7,
    visibilityKm: 14,
    advisory: 'أبرد المدن ليلاً؛ أجواء صحوة وجافة طوال اليوم.',
  ),
  _CitySeed(
    id: 'gedaref',
    name: 'القضارف',
    state: 'ولاية القضارف',
    condition: WeatherCondition.cloudy,
    tempC: 29,
    feelsLikeC: 31,
    highC: 32,
    lowC: 19,
    humidity: 44,
    windKmh: 13,
    windDirection: 'شمالية شرقية',
    uvIndex: 7,
    visibilityKm: 10,
    advisory: 'سماء غائمة مع فرص محدودة لأمطار خفيفة.',
  ),
  _CitySeed(
    id: 'sennar',
    name: 'سنار',
    state: 'ولاية سنار',
    condition: WeatherCondition.partlyCloudy,
    tempC: 30,
    feelsLikeC: 33,
    highC: 33,
    lowC: 19,
    humidity: 38,
    windKmh: 12,
    windDirection: 'شمالية غربية',
    uvIndex: 8,
    visibilityKm: 11,
    advisory: 'سحب متفرقة وطقس دافئ؛ الرطوبة معتدلة.',
  ),
  _CitySeed(
    id: 'kadugli',
    name: 'كادوقلي',
    state: 'ولاية جنوب كردفان',
    condition: WeatherCondition.thunderstorm,
    tempC: 27,
    feelsLikeC: 30,
    highC: 30,
    lowC: 18,
    humidity: 58,
    windKmh: 10,
    windDirection: 'جنوبية غربية',
    uvIndex: 6,
    visibilityKm: 8,
    advisory: 'أمطار رعدية متوقعة على فترات؛ انتبه للطرق الترابية.',
  ),
  _CitySeed(
    id: 'zalingei',
    name: 'زالنجي',
    state: 'ولاية وسط دارفور',
    condition: WeatherCondition.dust,
    tempC: 29,
    feelsLikeC: 28,
    highC: 31,
    lowC: 15,
    humidity: 17,
    windKmh: 28,
    windDirection: 'شمالية شرقية',
    uvIndex: 8,
    visibilityKm: 5,
    advisory: 'غبار خفيف مع رياح نشطة؛ الرؤية أقل من المعتاد.',
  ),
];

List<WeatherCity> buildSudanWeather({DateTime? now}) {
  final time = now ?? DateTime.now();
  return [
    for (var index = 0; index < _seeds.length; index++)
      _buildCity(_seeds[index], index, time),
  ];
}

WeatherCity _buildCity(_CitySeed seed, int index, DateTime now) {
  final hourlyPattern = _hourlyPattern(seed.condition);
  final nowValue = _diurnalValue(seed.lowC, seed.highC, now.hour);
  final hourly = <HourForecast>[];

  for (var i = 0; i < 7; i++) {
    final hour = (now.hour + i) % 24;
    final condition = i == 0 ? seed.condition : hourlyPattern[i];
    final rawDelta = _diurnalValue(seed.lowC, seed.highC, hour) - nowValue;
    final jitter = i <= 1 ? 0 : (((index * 5 + i * 3) % 3) - 1);
    final temp = (seed.tempC + rawDelta.round() + jitter)
        .clamp(seed.lowC, seed.highC)
        .toInt();
    hourly.add(
      HourForecast(
        label: i == 0 ? 'الآن' : hourLabel(hour),
        tempC: temp,
        condition: condition,
        precipitationChance: _precipitationChance(condition),
      ),
    );
  }

  final dailyPattern = _dailyPattern(seed.condition);
  const highDelta = [0, 1, -1, 0, 1];
  const lowDelta = [0, 0, 1, 1, 0];
  final daily = <DayForecast>[];

  for (var i = 0; i < 5; i++) {
    final variation = i == 0 ? 0 : ((index + i * 2) % 3) - 1;
    final high = seed.highC + highDelta[i] + variation;
    final low = seed.lowC + lowDelta[i] + (i == 0 ? 0 : (index + i) % 2);
    final label = i == 0
        ? 'اليوم'
        : i == 1
            ? 'غداً'
            : weekdayName(now.add(Duration(days: i)).weekday);
    daily.add(
      DayForecast(
        label: label,
        highC: math.max(high, low + 5),
        lowC: low,
        condition: dailyPattern[i],
      ),
    );
  }

  return WeatherCity(
    id: seed.id,
    name: seed.name,
    state: seed.state,
    condition: seed.condition,
    tempC: seed.tempC,
    feelsLikeC: seed.feelsLikeC,
    highC: seed.highC,
    lowC: seed.lowC,
    humidity: seed.humidity,
    windKmh: seed.windKmh,
    windDirection: seed.windDirection,
    uvIndex: seed.uvIndex,
    visibilityKm: seed.visibilityKm,
    advisory: seed.advisory,
    hourly: List.unmodifiable(hourly),
    daily: List.unmodifiable(daily),
  );
}

double _diurnalValue(int low, int high, int hour) {
  final factor = (math.cos((hour - 15) * math.pi / 12) + 1) / 2;
  return low + (high - low) * factor;
}

int _precipitationChance(WeatherCondition condition) {
  return switch (condition) {
    WeatherCondition.clear => 0,
    WeatherCondition.partlyCloudy => 10,
    WeatherCondition.cloudy => 20,
    WeatherCondition.lightRain => 55,
    WeatherCondition.thunderstorm => 75,
    WeatherCondition.dust => 0,
  };
}

List<WeatherCondition> _hourlyPattern(WeatherCondition base) {
  return switch (base) {
    WeatherCondition.clear => const [
        WeatherCondition.clear,
        WeatherCondition.clear,
        WeatherCondition.partlyCloudy,
        WeatherCondition.partlyCloudy,
        WeatherCondition.clear,
        WeatherCondition.clear,
        WeatherCondition.clear,
      ],
    WeatherCondition.partlyCloudy => const [
        WeatherCondition.partlyCloudy,
        WeatherCondition.partlyCloudy,
        WeatherCondition.clear,
        WeatherCondition.clear,
        WeatherCondition.partlyCloudy,
        WeatherCondition.partlyCloudy,
        WeatherCondition.cloudy,
      ],
    WeatherCondition.cloudy => const [
        WeatherCondition.cloudy,
        WeatherCondition.cloudy,
        WeatherCondition.partlyCloudy,
        WeatherCondition.partlyCloudy,
        WeatherCondition.cloudy,
        WeatherCondition.cloudy,
        WeatherCondition.cloudy,
      ],
    WeatherCondition.lightRain => const [
        WeatherCondition.lightRain,
        WeatherCondition.lightRain,
        WeatherCondition.cloudy,
        WeatherCondition.partlyCloudy,
        WeatherCondition.cloudy,
        WeatherCondition.lightRain,
        WeatherCondition.partlyCloudy,
      ],
    WeatherCondition.thunderstorm => const [
        WeatherCondition.thunderstorm,
        WeatherCondition.thunderstorm,
        WeatherCondition.lightRain,
        WeatherCondition.cloudy,
        WeatherCondition.partlyCloudy,
        WeatherCondition.lightRain,
        WeatherCondition.thunderstorm,
      ],
    WeatherCondition.dust => const [
        WeatherCondition.dust,
        WeatherCondition.dust,
        WeatherCondition.partlyCloudy,
        WeatherCondition.clear,
        WeatherCondition.clear,
        WeatherCondition.partlyCloudy,
        WeatherCondition.clear,
      ],
  };
}

List<WeatherCondition> _dailyPattern(WeatherCondition base) {
  return switch (base) {
    WeatherCondition.clear => const [
        WeatherCondition.clear,
        WeatherCondition.clear,
        WeatherCondition.partlyCloudy,
        WeatherCondition.clear,
        WeatherCondition.clear,
      ],
    WeatherCondition.partlyCloudy => const [
        WeatherCondition.partlyCloudy,
        WeatherCondition.clear,
        WeatherCondition.partlyCloudy,
        WeatherCondition.partlyCloudy,
        WeatherCondition.clear,
      ],
    WeatherCondition.cloudy => const [
        WeatherCondition.cloudy,
        WeatherCondition.partlyCloudy,
        WeatherCondition.lightRain,
        WeatherCondition.cloudy,
        WeatherCondition.partlyCloudy,
      ],
    WeatherCondition.lightRain => const [
        WeatherCondition.lightRain,
        WeatherCondition.cloudy,
        WeatherCondition.partlyCloudy,
        WeatherCondition.lightRain,
        WeatherCondition.cloudy,
      ],
    WeatherCondition.thunderstorm => const [
        WeatherCondition.thunderstorm,
        WeatherCondition.thunderstorm,
        WeatherCondition.lightRain,
        WeatherCondition.cloudy,
        WeatherCondition.partlyCloudy,
      ],
    WeatherCondition.dust => const [
        WeatherCondition.dust,
        WeatherCondition.partlyCloudy,
        WeatherCondition.clear,
        WeatherCondition.clear,
        WeatherCondition.partlyCloudy,
      ],
  };
}
