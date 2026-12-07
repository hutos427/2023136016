import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/weather_info.dart';

/// User gender preference for Korean daily-look recommendations.
enum OutfitGender {
  all('전체', 'A'),
  male('남성', 'M'),
  female('여성', 'F');

  const OutfitGender(this.label, this.musinsaCode);

  final String label;
  final String musinsaCode;
}

/// Visual garment archetype rendered in the Korean daily-look card.
enum OutfitIllustrationKind {
  hotSummer,
  warmShirt,
  mildCardigan,
  coolSweatshirt,
  chillyJacket,
  trenchCoat,
  woolCoat,
  winterPuffer,
  rainyLook,
  snowyLook,
}

/// Curated Korean daily-look card item matched to weather conditions.
class OutfitLookItem {
  const OutfitLookItem({
    required this.title,
    required this.subtitle,
    required this.styleTag,
    required this.kind,
    required this.palette,
    required this.items,
  });

  final String title;
  final String subtitle;
  final String styleTag;
  final OutfitIllustrationKind kind;
  final List<Color> palette;
  final List<String> items;
}

/// External Korean search shortcut for browsing real-time outfit photos.
class OutfitSearchLink {
  const OutfitSearchLink({required this.label, required this.uri});

  final String label;
  final Uri uri;
}

/// Builds Korean daily-look visual cards and external photo search links.
class OutfitLookbookService {
  OutfitLookbookService({Future<bool> Function(Uri uri)? urlLauncher})
    : _urlLauncher = urlLauncher ?? _defaultLaunch;

  final Future<bool> Function(Uri uri) _urlLauncher;

  static Future<bool> _defaultLaunch(Uri uri) {
    return launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
      webOnlyWindowName: '_blank',
    );
  }

  /// Launches an external search URL safely without throwing on failure.
  Future<bool> openSearchLink(Uri uri) async {
    try {
      return await _urlLauncher(uri);
    } catch (_) {
      return false;
    }
  }

  /// Returns curated Korean lookbook items and real-time search links.
  ({List<OutfitLookItem> looks, List<OutfitSearchLink> links}) buildLookbook(
    WeatherInfo weather, {
    OutfitGender gender = OutfitGender.all,
  }) {
    final double temp = weather.temperatureCelsius;
    final WeatherCondition condition = weather.condition;
    final bool isFemale = gender == OutfitGender.female;

    final List<OutfitLookItem> looks = [];

    if (condition == WeatherCondition.rain ||
        condition == WeatherCondition.thunderstorm) {
      looks.add(
        OutfitLookItem(
          title: isFemale ? '레인 아우터 · 레인부츠 코디' : '레인 아우터 · 우산 코디',
          subtitle: isFemale
              ? '방수 레인코트 + 슬림 팬츠 + 레인부츠'
              : '방수 바람막이 + 어두운 팬츠 + 방수 슈즈',
          styleTag: '비 오는 날 데일리룩',
          kind: OutfitIllustrationKind.rainyLook,
          palette: const [
            Color(0xFF4F5D52),
            Color(0xFF2B2F36),
            Color(0xFF7CA7D9),
          ],
          items: isFemale
              ? const ['A라인 방수 레인코트', '슬림 코튼 팬츠', '롱 레인부츠·우산']
              : const ['방수 바람막이', '어두운 긴 바지', '투명 우산'],
        ),
      );
    } else if (condition == WeatherCondition.snow) {
      looks.add(
        OutfitLookItem(
          title: isFemale ? '눈 오는 날 숏패딩 · 스커트 룩' : '눈 오는 날 숏패딩 코디',
          subtitle: isFemale
              ? '크림 크롭 패딩 + 니트 비니 + 기모 롱스커트'
              : '크림 패딩 + 니트 비니 + 따뜻한 긴 바지',
          styleTag: '눈 오는 날 데일리룩',
          kind: OutfitIllustrationKind.snowyLook,
          palette: const [
            Color(0xFFEAE6DF),
            Color(0xFF3A4454),
            Color(0xFF8FA8C8),
          ],
          items: isFemale
              ? const ['보온 크롭 숏패딩', '방울 니트 비니·머플러', '기모 롱스커트']
              : const ['보온 숏패딩', '니트 비니·머플러', '미끄럼 방지 부츠'],
        ),
      );
    }

    looks.addAll(_temperatureLooks(temp, gender));

    final List<OutfitSearchLink> links = _buildSearchLinks(weather, gender);
    return (looks: looks.take(2).toList(growable: false), links: links);
  }

  static List<OutfitLookItem> _temperatureLooks(
    double temp,
    OutfitGender gender,
  ) {
    final bool isFemale = gender == OutfitGender.female;
    final bool isMale = gender == OutfitGender.male;

    if (temp >= 28.0) {
      if (isFemale) {
        return const [
          OutfitLookItem(
            title: '크롭 반팔 · 린넨 스커트 코디',
            subtitle: '화이트 크롭 티셔츠 + 베이지 린넨 스커트',
            styleTag: '한여름 시원한 룩',
            kind: OutfitIllustrationKind.hotSummer,
            palette: [Color(0xFFF5F5F2), Color(0xFFD8CCB8), Color(0xFF3A3A3C)],
            items: ['크롭 반팔 티셔츠', '린넨 A라인 스커트', '선글라스·샌들'],
          ),
          OutfitLookItem(
            title: '시원한 반팔 블라우스 · 스커트',
            subtitle: '스카이블루 반팔 블라우스 + 크림 롱스커트',
            styleTag: '여름 데일리 룩',
            kind: OutfitIllustrationKind.warmShirt,
            palette: [Color(0xFF9AC0E0), Color(0xFFEDE8DC), Color(0xFF4A4E54)],
            items: ['반팔 린넨 블라우스', '크림 플리츠 롱스커트', '스트랩 샌들'],
          ),
        ];
      }
      return const [
        OutfitLookItem(
          title: '오버핏 반팔 · 린넨 팬츠',
          subtitle: '화이트 반팔티 + 베이지 린넨 반바지',
          styleTag: '한여름 미니멀 룩',
          kind: OutfitIllustrationKind.hotSummer,
          palette: [Color(0xFFF5F5F2), Color(0xFFD8CCB8), Color(0xFF3A3A3C)],
          items: ['오버핏 반팔 티셔츠', '린넨 반바지', '선글라스'],
        ),
        OutfitLookItem(
          title: '시원한 반팔 셔츠 코디',
          subtitle: '스카이블루 반팔 셔츠 + 크림 팬츠',
          styleTag: '여름 데일리 룩',
          kind: OutfitIllustrationKind.warmShirt,
          palette: [Color(0xFF9AC0E0), Color(0xFFEDE8DC), Color(0xFF4A4E54)],
          items: ['오픈카라 반팔 셔츠', '얇은 면 팬츠', '스니커즈'],
        ),
      ];
    }

    if (temp >= 23.0) {
      if (isFemale) {
        return const [
          OutfitLookItem(
            title: '반팔 블라우스 · 롱스커트 코디',
            subtitle: '스카이블루 반팔 블라우스 + 크림 플리츠 스커트',
            styleTag: '초여름 캐주얼 룩',
            kind: OutfitIllustrationKind.warmShirt,
            palette: [Color(0xFF9AC0E0), Color(0xFFEDE8DC), Color(0xFF4A4E54)],
            items: ['반팔 코튼 블라우스', '크림 플리츠 롱스커트', '화이트 스니커즈'],
          ),
          OutfitLookItem(
            title: '크롭 티셔츠 · 데님 스커트',
            subtitle: '가벼운 반팔티 + 연청 A라인 스커트',
            styleTag: '심플 데일리 룩',
            kind: OutfitIllustrationKind.hotSummer,
            palette: [Color(0xFFF5F5F2), Color(0xFF7CA7D9), Color(0xFF3A3A3C)],
            items: ['크롭 반팔 티셔츠', '데님 미디 스커트', '얇은 가디건(실내용)'],
          ),
        ];
      }
      return const [
        OutfitLookItem(
          title: '반팔 셔츠 · 면바지 코디',
          subtitle: '오픈카라 반팔 셔츠 + 크림 치노 팬츠',
          styleTag: '초여름 캐주얼 룩',
          kind: OutfitIllustrationKind.warmShirt,
          palette: [Color(0xFF9AC0E0), Color(0xFFEDE8DC), Color(0xFF4A4E54)],
          items: ['반팔 코튼 셔츠', '크림 치노 팬츠', '화이트 스니커즈'],
        ),
        OutfitLookItem(
          title: '화이트 티셔츠 · 반바지',
          subtitle: '가벼운 반팔티 + 릴렉스 팬츠',
          styleTag: '심플 데일리 룩',
          kind: OutfitIllustrationKind.hotSummer,
          palette: [Color(0xFFF5F5F2), Color(0xFFD8CCB8), Color(0xFF3A3A3C)],
          items: ['반팔 티셔츠', '면 반바지', '가벼운 얇은 셔츠'],
        ),
      ];
    }

    if (temp >= 20.0) {
      if (isFemale) {
        return const [
          OutfitLookItem(
            title: '크롭 가디건 · 플리츠 스커트',
            subtitle: '오트밀 니트 가디건 + 화이트 티 + 롱스커트',
            styleTag: '포근한 간절기 룩',
            kind: OutfitIllustrationKind.mildCardigan,
            palette: [Color(0xFFD8CFC2), Color(0xFF4F6D8E), Color(0xFFF4F3EF)],
            items: ['크롭 니트 가디건', '슬림 이너 티셔츠', '플리츠 롱스커트'],
          ),
          OutfitLookItem(
            title: '카라 맨투맨 · 롱스커트 코디',
            subtitle: '차콜 맨투맨 + 화이트 카라 + 블랙 롱스커트',
            styleTag: '성수동 미니멀 룩',
            kind: OutfitIllustrationKind.coolSweatshirt,
            palette: [Color(0xFF3E424B), Color(0xFFF2F2EE), Color(0xFF23252A)],
            items: ['크루넥 맨투맨', '화이트 카라 레이어드', '플리츠 롱스커트'],
          ),
        ];
      }
      return const [
        OutfitLookItem(
          title: '가디건 · 데님 데일리룩',
          subtitle: '오트밀 니트 가디건 + 화이트 티 + 데님',
          styleTag: '포근한 간절기 룩',
          kind: OutfitIllustrationKind.mildCardigan,
          palette: [Color(0xFFD8CFC2), Color(0xFF4F6D8E), Color(0xFFF4F3EF)],
          items: ['얇은 니트 가디건', '긴팔 이너 티셔츠', '스트레이트 데님'],
        ),
        OutfitLookItem(
          title: '레이어드 맨투맨 코디',
          subtitle: '차콜 맨투맨 + 화이트 셔츠 + 슬랙스',
          styleTag: '성수동 미니멀 룩',
          kind: OutfitIllustrationKind.coolSweatshirt,
          palette: [Color(0xFF3E424B), Color(0xFFF2F2EE), Color(0xFF23252A)],
          items: ['크루넥 맨투맨', '화이트 셔츠 레이어드', '와이드 슬랙스'],
        ),
      ];
    }

    if (temp >= 17.0) {
      if (isFemale) {
        return const [
          OutfitLookItem(
            title: '맨투맨 · 플리츠 스커트 코디',
            subtitle: '차콜 스웨트셔츠 + 화이트 카라 + 롱스커트',
            styleTag: '선선한 날씨 데일리룩',
            kind: OutfitIllustrationKind.coolSweatshirt,
            palette: [Color(0xFF3E424B), Color(0xFFF2F2EE), Color(0xFF23252A)],
            items: ['맨투맨 또는 니트', '플리츠 롱스커트', '로퍼·스니커즈'],
          ),
          OutfitLookItem(
            title: '니트 가디건 · 롱스커트',
            subtitle: '오트밀 가디건 + 긴팔 티셔츠 + 롱스커트',
            styleTag: '캠퍼스 데일리 룩',
            kind: OutfitIllustrationKind.mildCardigan,
            palette: [Color(0xFFD8CFC2), Color(0xFF4F6D8E), Color(0xFFF4F3EF)],
            items: ['니트 가디건', '긴팔 티셔츠', '플리츠 롱스커트'],
          ),
        ];
      }
      return const [
        OutfitLookItem(
          title: '맨투맨 · 슬랙스 레이어드',
          subtitle: '차콜 스웨트셔츠 + 화이트 티 + 와이드 슬랙스',
          styleTag: '선선한 날씨 데일리룩',
          kind: OutfitIllustrationKind.coolSweatshirt,
          palette: [Color(0xFF3E424B), Color(0xFFF2F2EE), Color(0xFF23252A)],
          items: ['맨투맨 또는 니트', '와이드 슬랙스', '로퍼·스니커즈'],
        ),
        OutfitLookItem(
          title: '가디건 · 스트레이트 데님',
          subtitle: '오트밀 가디건 + 긴팔 티셔츠 + 청바지',
          styleTag: '캠퍼스 데일리 룩',
          kind: OutfitIllustrationKind.mildCardigan,
          palette: [Color(0xFFD8CFC2), Color(0xFF4F6D8E), Color(0xFFF4F3EF)],
          items: ['니트 가디건', '긴팔 티셔츠', '청바지'],
        ),
      ];
    }

    if (temp >= 12.0) {
      if (isFemale) {
        return const [
          OutfitLookItem(
            title: '크롭 트위드 자켓 · 와이드 팬츠',
            subtitle: '네이비 트위드 자켓 + 베이지 니트 + 와이드 팬츠',
            styleTag: '간절기 아우터 룩',
            kind: OutfitIllustrationKind.chillyJacket,
            palette: [Color(0xFF2A3950), Color(0xFFDCCBB5), Color(0xFF394D69)],
            items: ['크롭 트위드 자켓', '베이지 니트', '하이웨이스트 와이드 팬츠'],
          ),
          OutfitLookItem(
            title: '벨티드 트렌치코트 · 롱스커트',
            subtitle: '카멜 트렌치코트 + 아이보리 이너 + 롱스커트',
            styleTag: '도심 가을 룩',
            kind: OutfitIllustrationKind.trenchCoat,
            palette: [Color(0xFFC5A880), Color(0xFFF3EFE6), Color(0xFF27282C)],
            items: ['벨티드 트렌치코트', '얇은 터틀넥', '블랙 플리츠 롱스커트'],
          ),
        ];
      }
      return const [
        OutfitLookItem(
          title: '네이비 블루종 · 데님 코디',
          subtitle: '네이비 자켓 + 베이지 니트 + 생지 데님',
          styleTag: '간절기 아우터 룩',
          kind: OutfitIllustrationKind.chillyJacket,
          palette: [Color(0xFF2A3950), Color(0xFFDCCBB5), Color(0xFF394D69)],
          items: ['블루종·해링턴 자켓', '베이지 니트', '데님 팬츠'],
        ),
        OutfitLookItem(
          title: '트렌치코트 · 터틀넥',
          subtitle: '카멜 트렌치코트 + 아이보리 이너 + 슬랙스',
          styleTag: '도심 가을 룩',
          kind: OutfitIllustrationKind.trenchCoat,
          palette: [Color(0xFFC5A880), Color(0xFFF3EFE6), Color(0xFF27282C)],
          items: ['트렌치코트', '얇은 터틀넥', '블랙 슬랙스'],
        ),
      ];
    }

    if (temp >= 9.0) {
      if (isFemale) {
        return const [
          OutfitLookItem(
            title: '벨티드 트렌치코트 코디',
            subtitle: '베이지 트렌치코트 + 아이보리 니트 + 롱스커트',
            styleTag: '쌀쌀한 날 클래식 룩',
            kind: OutfitIllustrationKind.trenchCoat,
            palette: [Color(0xFFC5A880), Color(0xFFF3EFE6), Color(0xFF27282C)],
            items: ['벨티드 트렌치코트', '아이보리 니트', '블랙 플리츠 롱스커트'],
          ),
          OutfitLookItem(
            title: '트위드 자켓 · 와이드 팬츠',
            subtitle: '네이비 크롭 자켓 + 도톰한 니트 + 와이드 팬츠',
            styleTag: '실용적인 캐주얼 룩',
            kind: OutfitIllustrationKind.chillyJacket,
            palette: [Color(0xFF2A3950), Color(0xFFDCCBB5), Color(0xFF394D69)],
            items: ['도톰한 트위드 자켓', '니트 레이어드', '와이드 팬츠'],
          ),
        ];
      }
      return const [
        OutfitLookItem(
          title: '오버핏 트렌치코트 코디',
          subtitle: '베이지 트렌치코트 + 아이보리 니트 + 블랙 슬랙스',
          styleTag: '쌀쌀한 날 클래식 룩',
          kind: OutfitIllustrationKind.trenchCoat,
          palette: [Color(0xFFC5A880), Color(0xFFF3EFE6), Color(0xFF27282C)],
          items: ['트렌치코트', '아이보리 니트', '블랙 슬랙스'],
        ),
        OutfitLookItem(
          title: '자켓 · 니트 레이어드',
          subtitle: '네이비 자켓 + 도톰한 니트 + 긴 바지',
          styleTag: '실용적인 캐주얼 룩',
          kind: OutfitIllustrationKind.chillyJacket,
          palette: [Color(0xFF2A3950), Color(0xFFDCCBB5), Color(0xFF394D69)],
          items: ['도톰한 자켓', '니트 레이어드', '데님 팬츠'],
        ),
      ];
    }

    if (temp >= 5.0) {
      if (isFemale) {
        return const [
          OutfitLookItem(
            title: '벨티드 울 코트 · 스커트 코디',
            subtitle: '차콜 벨티드 코트 + 그레이 니트 + 다크 롱스커트',
            styleTag: '겨울 모던 데일리룩',
            kind: OutfitIllustrationKind.woolCoat,
            palette: [Color(0xFF42464D), Color(0xFF9EA3AB), Color(0xFF202226)],
            items: ['벨티드 울 코트', '보온 이너 + 니트', '기모 플리츠 롱스커트'],
          ),
          OutfitLookItem(
            title: '크롭 숏패딩 · 스커트 보온 룩',
            subtitle: '크림 크롭 패딩 + 비니 + 따뜻한 롱스커트',
            styleTag: '보온 중심 데일리룩',
            kind: OutfitIllustrationKind.snowyLook,
            palette: [Color(0xFFEAE6DF), Color(0xFF3A4454), Color(0xFF8FA8C8)],
            items: ['크롭 경량 패딩', '니트 비니·도톰한 니트', '기모 롱스커트'],
          ),
        ];
      }
      return [
        OutfitLookItem(
          title: isMale ? '차콜 맥코트 · 니트 코디' : '차콜 울 코트 · 니트 코디',
          subtitle: '차콜 울 코트 + 그레이 니트 + 다크 슬랙스',
          styleTag: '겨울 모던 데일리룩',
          kind: OutfitIllustrationKind.woolCoat,
          palette: const [
            Color(0xFF42464D),
            Color(0xFF9EA3AB),
            Color(0xFF202226),
          ],
          items: const ['울 코트', '보온 이너 + 니트', '도톰한 슬랙스'],
        ),
        const OutfitLookItem(
          title: '경량·숏패딩 보온 룩',
          subtitle: '크림 패딩 + 니트 + 따뜻한 긴 바지',
          styleTag: '보온 중심 데일리룩',
          kind: OutfitIllustrationKind.snowyLook,
          palette: [Color(0xFFEAE6DF), Color(0xFF3A4454), Color(0xFF8FA8C8)],
          items: ['경량 패딩', '도톰한 니트', '기모 바지'],
        ),
      ];
    }

    if (isFemale) {
      return const [
        OutfitLookItem(
          title: '크롭 푸퍼 패딩 · 와이드 팬츠',
          subtitle: '볼륨 숏패딩 + 니트 머플러 + 기모 와이드 팬츠',
          styleTag: '한파 대비 방한 룩',
          kind: OutfitIllustrationKind.winterPuffer,
          palette: [Color(0xFF1F2229), Color(0xFFD9D0C3), Color(0xFF565B66)],
          items: ['두꺼운 크롭 푸퍼 패딩', '목도리·장갑', '기모 와이드 팬츠'],
        ),
        OutfitLookItem(
          title: '벨티드 울 코트 · 롱스커트',
          subtitle: '차콜 울 코트 + 두꺼운 니트 + 기모 롱스커트',
          styleTag: '단정한 겨울 룩',
          kind: OutfitIllustrationKind.woolCoat,
          palette: [Color(0xFF42464D), Color(0xFF9EA3AB), Color(0xFF202226)],
          items: ['벨티드 울 코트', '보온 내복 + 니트', '기모 롱스커트·머플러'],
        ),
      ];
    }

    return const [
      OutfitLookItem(
        title: '블랙 롱패딩 · 목도리 코디',
        subtitle: '볼륨 푸퍼 패딩 + 니트 머플러 + 기모 팬츠',
        styleTag: '한파 대비 방한 룩',
        kind: OutfitIllustrationKind.winterPuffer,
        palette: [Color(0xFF1F2229), Color(0xFFD9D0C3), Color(0xFF565B66)],
        items: ['두꺼운 롱패딩·푸퍼', '목도리·장갑', '기모 바지'],
      ),
      OutfitLookItem(
        title: '울 코트 · 머플러 레이어드',
        subtitle: '차콜 울 코트 + 보온 내복 + 두꺼운 니트',
        styleTag: '단정한 겨울 룩',
        kind: OutfitIllustrationKind.woolCoat,
        palette: [Color(0xFF42464D), Color(0xFF9EA3AB), Color(0xFF202226)],
        items: ['울 코트', '보온 내복 + 니트', '머플러'],
      ),
    ];
  }

  static List<OutfitSearchLink> _buildSearchLinks(
    WeatherInfo weather,
    OutfitGender gender,
  ) {
    final double temp = weather.temperatureCelsius;
    final WeatherCondition condition = weather.condition;

    final String itemKeyword;
    if (condition == WeatherCondition.rain ||
        condition == WeatherCondition.thunderstorm) {
      itemKeyword = '비오는날 바람막이 코디';
    } else if (condition == WeatherCondition.snow) {
      itemKeyword = '눈오는날 패딩 코디';
    } else if (temp >= 28.0) {
      itemKeyword = gender == OutfitGender.female
          ? '여름 반팔 린넨스커트 코디'
          : '여름 반팔 반바지 코디';
    } else if (temp >= 23.0) {
      itemKeyword = '여름 반팔 셔츠 코디';
    } else if (temp >= 20.0) {
      itemKeyword = '가디건 데일리룩 코디';
    } else if (temp >= 17.0) {
      itemKeyword = '맨투맨 데일리룩 코디';
    } else if (temp >= 12.0) {
      itemKeyword = '간절기 자켓 코디';
    } else if (temp >= 9.0) {
      itemKeyword = '트렌치코트 코디';
    } else if (temp >= 5.0) {
      itemKeyword = '겨울 울코트 코디';
    } else {
      itemKeyword = '겨울 패딩 코디';
    }

    final String genderPrefix = switch (gender) {
      OutfitGender.male => '남자 ',
      OutfitGender.female => '여자 ',
      OutfitGender.all => '',
    };

    final String naverQuery = '$genderPrefix$itemKeyword 한국 데일리룩';
    final String musinsaKeyword = _musinsaKeyword(temp, condition);

    return [
      OutfitSearchLink(
        label: '네이버 최신 코디 사진',
        uri: Uri.https('search.naver.com', '/search.naver', {
          'where': 'image',
          'query': naverQuery,
        }),
      ),
      OutfitSearchLink(
        label: '무신사 스타일 검색',
        uri: Uri.https('www.musinsa.com', '/search/goods', {
          'keyword': musinsaKeyword,
          'gf': gender.musinsaCode,
        }),
      ),
    ];
  }

  static String _musinsaKeyword(double temp, WeatherCondition condition) {
    if (condition == WeatherCondition.rain ||
        condition == WeatherCondition.thunderstorm) {
      return '바람막이';
    }
    if (condition == WeatherCondition.snow || temp < 5.0) {
      return '패딩';
    }
    if (temp >= 28.0) return '오버핏 반팔';
    if (temp >= 23.0) return '반팔 셔츠';
    if (temp >= 20.0) return '가디건';
    if (temp >= 17.0) return '맨투맨';
    if (temp >= 12.0) return '블루종 자켓';
    if (temp >= 9.0) return '트렌치코트';
    return '울 코트';
  }
}
