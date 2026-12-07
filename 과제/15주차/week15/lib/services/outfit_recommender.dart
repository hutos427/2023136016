import '../models/weather_info.dart';

/// Recommended clothing items, essentials, and summary for a weather snapshot.
class OutfitRecommendation {
  const OutfitRecommendation({
    required this.summary,
    required this.clothes,
    required this.essentials,
    required this.tip,
  });

  final String summary;
  final List<String> clothes;
  final List<String> essentials;
  final String tip;
}

/// Generates clothing and preparation recommendations from [WeatherInfo].
class OutfitRecommender {
  const OutfitRecommender._();

  static OutfitRecommendation recommend(WeatherInfo weather) {
    final double temp = weather.temperatureCelsius;
    final WeatherCondition condition = weather.condition;
    final double windSpeed = weather.windSpeedKmh ?? 0.0;

    final ({String summary, List<String> clothes, String tip}) base =
        _clothingForTemperature(temp);

    final List<String> essentials = _essentialsForWeather(
      temp: temp,
      condition: condition,
      windSpeedKmh: windSpeed,
    );

    final String conditionSummary = _conditionNote(condition, windSpeed);
    final String fullSummary = conditionSummary.isEmpty
        ? base.summary
        : '${base.summary} $conditionSummary';

    return OutfitRecommendation(
      summary: fullSummary,
      clothes: base.clothes,
      essentials: essentials,
      tip: base.tip,
    );
  }

  static ({String summary, List<String> clothes, String tip})
      _clothingForTemperature(double temp) {
    if (temp >= 28.0) {
      return (
        summary: '무더운 날씨예요. 통풍이 잘되는 가벼운 옷차림을 추천해요.',
        clothes: const [
          '민소매 또는 얇은 반팔 티셔츠',
          '반바지 또는 린넨 팬츠',
          '통기성이 좋은 얇은 원피스·스커트',
        ],
        tip: '실내 냉방이 강할 수 있으니 얇은 셔츠나 가디건을 가방에 챙기면 좋아요.',
      );
    }
    if (temp >= 23.0) {
      return (
        summary: '따뜻하거나 약간 더운 날씨예요. 가벼운 여름·초가을 복장이 적당해요.',
        clothes: const [
          '반팔 티셔츠 또는 얇은 반팔 셔츠',
          '면바지, 반바지 또는 얇은 슬랙스',
          '가벼운 운동화나 샌들',
        ],
        tip: '햇볕이 강한 낮에는 얇은 긴팔 셔츠로 자외선을 가려주는 것도 좋습니다.',
      );
    }
    if (temp >= 20.0) {
      return (
        summary: '활동하기 좋은 포근한 날씨예요. 가벼운 긴팔이 잘 어울려요.',
        clothes: const [
          '얇은 긴팔 티셔츠 또는 셔츠',
          '얇은 가디건',
          '청바지 또는 면바지',
        ],
        tip: '해가 지면 선선해질 수 있어 얇게 걸칠 겉옷이 있으면 편합니다.',
      );
    }
    if (temp >= 17.0) {
      return (
        summary: '선선한 날씨예요. 가벼운 겉옷과 긴팔 조합을 추천해요.',
        clothes: const [
          '얇은 니트, 맨투맨 또는 후드티',
          '가벼운 가디건 또는 바람막이',
          '긴 바지(청바지·슬랙스)',
        ],
        tip: '일교차가 클 수 있으니 입고 벗기 편한 겉옷을 선택해 보세요.',
      );
    }
    if (temp >= 12.0) {
      return (
        summary: '제법 쌀쌀한 날씨예요. 자켓 등 든든한 겉옷이 필요해요.',
        clothes: const [
          '자켓, 야상 또는 도톰한 가디건',
          '맨투맨, 니트 또는 셔츠 레이어드',
          '청바지 또는 도톰한 면바지',
        ],
        tip: '아침저녁 체감 온도가 내려가므로 얇은 옷을 여러 겹 겹쳐 입어 보세요.',
      );
    }
    if (temp >= 9.0) {
      return (
        summary: '쌀쌀한 기온이에요. 코트나 점퍼로 체온을 지켜주세요.',
        clothes: const [
          '트렌치코트, 자켓 또는 점퍼',
          '도톰한 니트 또는 기모 맨투맨',
          '긴 바지 및 발목을 덮는 양말',
        ],
        tip: '바람이 불면 더 춥게 느껴질 수 있으니 목을 감쌀 수 있는 상의가 좋아요.',
      );
    }
    if (temp >= 5.0) {
      return (
        summary: '추운 날씨예요. 겨울용 외투와 보온 이너를 챙겨 입으세요.',
        clothes: const [
          '울 코트 또는 경량 패딩',
          '보온 내복(히트텍) + 니트',
          '도톰한 긴 바지',
        ],
        tip: '발과 목이 따뜻하면 체온 유지에 큰 도움이 됩니다.',
      );
    }
    return (
      summary: '매우 추운 겨울 날씨예요. 최대한 따뜻하게 중무장하세요.',
      clothes: const [
        '두꺼운 롱패딩 또는 헤비 아우터',
        '보온 내복 + 두꺼운 니트·플리스',
        '기모 바지 및 따뜻한 양말',
      ],
      tip: '노출되는 부위가 없도록 방한 용품을 꼭 함께 착용하세요.',
    );
  }

  static List<String> _essentialsForWeather({
    required double temp,
    required WeatherCondition condition,
    required double windSpeedKmh,
  }) {
    final List<String> items = [];

    switch (condition) {
      case WeatherCondition.rain:
        items.addAll(const [
          '우산 (접이식 또는 장우산)',
          '방수 신발 또는 어두운 색 신발',
          '물기를 닦을 작은 손수건',
        ]);
      case WeatherCondition.thunderstorm:
        items.addAll(const [
          '튼튼한 우산 또는 우비',
          '미끄럼 방지·방수 신발',
          '여분 양말 및 전자기기 방수 파우치',
        ]);
      case WeatherCondition.snow:
        items.addAll(const [
          '미끄럼 방지 신발(방한화)',
          '우산 또는 모자 달린 방수 외투',
          '방한 장갑 및 목도리',
        ]);
      case WeatherCondition.fog:
        items.addAll(const [
          '마스크',
          '밝은 색 겉옷(외출 시 시인성 확보)',
        ]);
      case WeatherCondition.clear:
        if (temp >= 20.0) {
          items.addAll(const [
            '자외선 차단제(선크림)',
            '선글라스 또는 모자',
          ]);
        }
      case WeatherCondition.partlyCloudy:
      case WeatherCondition.cloudy:
        break;
    }

    if (temp >= 25.0) {
      items.add('시원한 생수 또는 텀블러');
      items.add('휴대용 손선풍기 또는 물티슈');
    } else if (temp < 5.0) {
      if (!items.contains('방한 장갑 및 목도리')) {
        items.add('목도리 및 장갑');
      }
      items.add('핫팩');
    } else if (temp < 10.0) {
      items.add('가벼운 머플러 또는 립밤');
    }

    if (windSpeedKmh >= 20.0) {
      items.add('바람을 막아줄 겉옷·후드');
    }

    if (items.isEmpty) {
      items.addAll(const [
        '개인 물병(텀블러)',
        '립밤 또는 핸드크림',
        '필요 시 얇은 보조 가방',
      ]);
    }

    return items;
  }

  static String _conditionNote(WeatherCondition condition, double windSpeedKmh) {
    final StringBuffer buffer = StringBuffer();
    switch (condition) {
      case WeatherCondition.rain:
        buffer.write('비 예보가 있어 우산을 꼭 챙기세요.');
      case WeatherCondition.thunderstorm:
        buffer.write('천둥번개를 동반한 비가 예상되니 안전에 유의하세요.');
      case WeatherCondition.snow:
        buffer.write('눈이 내릴 수 있어 미끄럼에 주의하세요.');
      case WeatherCondition.fog:
        buffer.write('안개가 낄 수 있어 시야 확보에 유의하세요.');
      case WeatherCondition.clear:
      case WeatherCondition.partlyCloudy:
      case WeatherCondition.cloudy:
        break;
    }
    if (windSpeedKmh >= 20.0) {
      if (buffer.isNotEmpty) buffer.write(' ');
      buffer.write('바람이 강해 실제보다 더 쌀쌀하게 느껴질 수 있어요.');
    }
    return buffer.toString();
  }
}
