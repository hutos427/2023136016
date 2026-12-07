import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

import 'package:week15/main.dart';
import 'package:week15/models/weather_info.dart';
import 'package:week15/services/outfit_lookbook_service.dart';
import 'package:week15/services/outfit_recommender.dart';
import 'package:week15/services/weather_service.dart';
import 'package:week15/widgets/outfit_illustration.dart';

void main() {
  http.Response jsonResponse(Map<String, Object?> data, [int status = 200]) {
    return http.Response(
      jsonEncode(data),
      status,
      headers: const {'content-type': 'application/json; charset=utf-8'},
    );
  }

  group('WeatherInfo formatting', () {
    test('formats Celsius temperature to one decimal place', () {
      expect(WeatherInfo.formatCelsius(18), '18.0°C');
      expect(WeatherInfo.formatCelsius(5.46), '5.5°C');
      expect(WeatherInfo.formatCelsius(-2.1), '-2.1°C');
    });
  });

  group('OutfitRecommender', () {
    test('recommends winter clothing and essentials when cold and snowing', () {
      final WeatherInfo coldSnow = WeatherInfo(
        cityName: '서울',
        temperatureCelsius: 1.5,
        condition: WeatherCondition.snow,
        updatedAt: DateTime(2026, 12, 8),
      );

      final OutfitRecommendation rec = OutfitRecommender.recommend(coldSnow);

      expect(rec.clothes.join(' '), contains('패딩'));
      expect(rec.essentials.join(' '), contains('장갑'));
      expect(rec.essentials.join(' '), contains('미끄럼 방지'));
    });

    test('recommends light clothing and sunscreen when hot and clear', () {
      final WeatherInfo hotClear = WeatherInfo(
        cityName: '대구',
        temperatureCelsius: 30.2,
        condition: WeatherCondition.clear,
        updatedAt: DateTime(2026, 7, 15),
      );

      final OutfitRecommendation rec = OutfitRecommender.recommend(hotClear);

      expect(rec.clothes.join(' '), contains('반팔'));
      expect(rec.essentials.join(' '), contains('자외선 차단제'));
    });
  });

  group('OutfitLookbookService', () {
    test('builds Korean daily-look cards and search links for weather', () {
      final OutfitLookbookService service = OutfitLookbookService();
      final result = service.buildLookbook(
        WeatherInfo(
          cityName: '서울',
          temperatureCelsius: 10.2,
          condition: WeatherCondition.clear,
          updatedAt: DateTime(2026, 11, 10),
        ),
      );

      expect(result.looks.length, 2);
      expect(result.looks.first.title, contains('트렌치코트'));
      expect(result.links.length, 2);
      expect(result.links.first.uri.host, 'search.naver.com');
      expect(
        result.links.first.uri.queryParameters['query'],
        contains('트렌치코트'),
      );
      expect(result.links.last.uri.host, 'www.musinsa.com');
    });

    test('openSearchLink returns false safely when launcher throws', () async {
      final OutfitLookbookService service = OutfitLookbookService(
        urlLauncher: (_) async => throw Exception('launch failed'),
      );

      final bool ok = await service.openSearchLink(
        Uri.https('search.naver.com', '/search.naver'),
      );
      expect(ok, isFalse);
    });
  });

  group('WeatherOutfitHomePage widget tests', () {
    testWidgets('displays Korean UI, Celsius temperature, and rain essentials', (
      WidgetTester tester,
    ) async {
      final MockClient client = MockClient((http.Request request) async {
        return jsonResponse({
          'current': {
            'temperature_2m': 21.34,
            'apparent_temperature': 20,
            'relative_humidity_2m': 78,
            'weather_code': 61,
            'wind_speed_10m': 12.4,
          },
        });
      });

      await tester.pumpWidget(
        MyApp(weatherService: WeatherService(client: client)),
      );
      await tester.pumpAndSettle();

      expect(find.text('오늘의 옷차림 추천'), findsOneWidget);
      expect(find.text('서울'), findsWidgets);
      expect(find.text('비'), findsOneWidget);
      expect(find.text('21.3°C'), findsOneWidget);
      expect(find.text('체감온도 20.0°C'), findsOneWidget);
      expect(find.text('추천 옷차림'), findsOneWidget);

      await tester.drag(find.byType(ListView).first, const Offset(0, -500));
      await tester.pumpAndSettle();
      expect(find.text('오늘의 한국 데일리룩 스타일'), findsOneWidget);
      expect(find.byType(OutfitIllustration), findsWidgets);
      expect(find.text('추천 준비물'), findsOneWidget);
      expect(find.textContaining('우산'), findsWidgets);
    });

    testWidgets('shows fallback, Korean error message, and retry on failure', (
      WidgetTester tester,
    ) async {
      int callCount = 0;
      final MockClient client = MockClient((http.Request request) async {
        callCount++;
        if (callCount == 1) {
          return http.Response('', 500);
        }
        return jsonResponse({
          'current': {
            'temperature_2m': 14.2,
            'apparent_temperature': 13.0,
            'relative_humidity_2m': 45,
            'weather_code': 0,
            'wind_speed_10m': 6.0,
          },
        });
      });

      await tester.pumpWidget(
        MyApp(weatherService: WeatherService(client: client)),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('날씨 정보를 불러오지 못했습니다. 잠시 후 다시 시도해주세요.'),
        findsOneWidget,
      );
      expect(find.text('18.0°C'), findsOneWidget);
      expect(find.text('기본값'), findsOneWidget);
      expect(find.text('다시 시도'), findsOneWidget);

      await tester.tap(find.text('다시 시도'));
      await tester.pumpAndSettle();

      expect(
        find.text('날씨 정보를 불러오지 못했습니다. 잠시 후 다시 시도해주세요.'),
        findsNothing,
      );
      expect(find.text('14.2°C'), findsOneWidget);
      expect(find.text('맑음'), findsOneWidget);
      expect(find.text('기본값'), findsNothing);
    });

    testWidgets('handles empty/malformed current payload safely with fallback', (
      WidgetTester tester,
    ) async {
      final MockClient client = MockClient((http.Request request) async {
        return jsonResponse({'current': {}});
      });

      await tester.pumpWidget(
        MyApp(weatherService: WeatherService(client: client)),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('날씨 정보를 불러오지 못했습니다. 잠시 후 다시 시도해주세요.'),
        findsOneWidget,
      );
      expect(find.text('18.0°C'), findsOneWidget);
      expect(find.text('다시 시도'), findsOneWidget);
    });

    testWidgets('switches city and reloads weather', (
      WidgetTester tester,
    ) async {
      final MockClient client = MockClient((http.Request request) async {
        final String lat = request.url.queryParameters['latitude'] ?? '';
        final double temp = lat.startsWith('35.17') ? 29.4 : 16.0;
        return jsonResponse({
          'current': {
            'temperature_2m': temp,
            'apparent_temperature': temp,
            'relative_humidity_2m': 55,
            'weather_code': 0,
            'wind_speed_10m': 5.0,
          },
        });
      });

      await tester.pumpWidget(
        MyApp(weatherService: WeatherService(client: client)),
      );
      await tester.pumpAndSettle();

      expect(find.text('16.0°C'), findsOneWidget);

      await tester.tap(find.text('부산'));
      await tester.pumpAndSettle();

      expect(find.text('29.4°C'), findsOneWidget);
    });

    testWidgets('searches custom region, selects it, and removes custom chip', (
      WidgetTester tester,
    ) async {
      final MockClient client = MockClient((http.Request request) async {
        if (request.url.host == 'geocoding-api.open-meteo.com') {
          final String q = request.url.queryParameters['name'] ?? '';
          if (q == '수원시') {
            return jsonResponse({
              'results': [
                {
                  'name': '수원시',
                  'latitude': 37.27818,
                  'longitude': 127.03164,
                  'admin1': '경기도',
                  'country': '대한민국',
                  'population': 1234582,
                },
              ],
            });
          }
          return jsonResponse({
            'results': [
              {
                'name': '수원',
                'latitude': 35.35881,
                'longitude': 126.53487,
                'admin1': '전라북도',
                'admin2': '고창군',
                'country': '대한민국',
              },
            ],
          });
        }

        final String lat = request.url.queryParameters['latitude'] ?? '';
        final double temp = lat.startsWith('37.27') ? 3.2 : 17.5;
        return jsonResponse({
          'current': {
            'temperature_2m': temp,
            'apparent_temperature': temp,
            'relative_humidity_2m': 40,
            'weather_code': 0,
            'wind_speed_10m': 5.0,
          },
        });
      });

      await tester.pumpWidget(
        MyApp(weatherService: WeatherService(client: client)),
      );
      await tester.pumpAndSettle();

      expect(find.text('17.5°C'), findsOneWidget);

      await tester.enterText(find.byType(TextField), '수원');
      await tester.tap(find.text('검색'));
      await tester.pumpAndSettle();

      expect(find.text('수원시'), findsOneWidget);
      expect(find.text('경기도 · 대한민국'), findsOneWidget);

      await tester.tap(find.text('수원시'));
      await tester.pumpAndSettle();

      expect(find.text('3.2°C'), findsOneWidget);
      expect(find.widgetWithText(InputChip, '수원시'), findsOneWidget);

      await tester.tap(find.byTooltip('지역 삭제'));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(InputChip, '수원시'), findsNothing);
      expect(find.text('17.5°C'), findsOneWidget);
    });

    testWidgets('shows Korean error and retry when region search fails', (
      WidgetTester tester,
    ) async {
      final MockClient client = MockClient((http.Request request) async {
        if (request.url.host == 'geocoding-api.open-meteo.com') {
          return http.Response('', 500);
        }
        return jsonResponse({
          'current': {
            'temperature_2m': 18.0,
            'weather_code': 0,
          },
        });
      });

      await tester.pumpWidget(
        MyApp(weatherService: WeatherService(client: client)),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), '도쿄');
      await tester.tap(find.text('검색'));
      await tester.pumpAndSettle();

      expect(
        find.text('지역 검색 결과를 불러오지 못했습니다. 잠시 후 다시 시도해주세요.'),
        findsOneWidget,
      );
      expect(find.text('다시 시도'), findsOneWidget);
    });

    testWidgets(
      'opens lookbook detail dialog and launches external Korean search links',
      (WidgetTester tester) async {
        final MockClient client = MockClient((http.Request request) async {
          return jsonResponse({
            'current': {
              'temperature_2m': 10.5,
              'apparent_temperature': 9.0,
              'relative_humidity_2m': 50,
              'weather_code': 0,
              'wind_speed_10m': 7.0,
            },
          });
        });

        Uri? launchedUri;
        bool shouldSucceed = true;
        final OutfitLookbookService lookbookService = OutfitLookbookService(
          urlLauncher: (Uri uri) async {
            launchedUri = uri;
            return shouldSucceed;
          },
        );

        await tester.pumpWidget(
          MyApp(
            weatherService: WeatherService(client: client),
            lookbookService: lookbookService,
          ),
        );
        await tester.pumpAndSettle();

        await tester.drag(find.byType(ListView).first, const Offset(0, -380));
        await tester.pumpAndSettle();

        expect(find.text('오버핏 트렌치코트 코디'), findsOneWidget);
        await tester.tap(find.text('오버핏 트렌치코트 코디'));
        await tester.pumpAndSettle();

        expect(find.text('닫기'), findsOneWidget);
        await tester.tap(find.text('닫기'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('네이버 최신 코디 사진'));
        await tester.pumpAndSettle();
        expect(launchedUri?.host, 'search.naver.com');

        shouldSucceed = false;
        await tester.tap(find.text('무신사 스타일 검색'));
        await tester.pumpAndSettle();
        expect(launchedUri?.host, 'www.musinsa.com');
        expect(
          find.text('외부 링크를 열지 못했습니다. 잠시 후 다시 시도해주세요.'),
          findsOneWidget,
        );
      },
    );
  });
}
