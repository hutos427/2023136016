# AGENTS.md

## 프로젝트 개요
- 기술 스택: Flutter (Dart)
- 앱 목적: 현재 기온과 날씨 상태를 바탕으로 적절한 옷차림과 준비물을 추천하는 앱
- 패키지 정보: `week15` (`pubspec.yaml`, Dart SDK `^3.14.0`)
- UI 패키지: `package:material_ui/material_ui.dart` (`material_ui: ^1.1.0`)
- 기본 디버그 타깃: Chrome (`.vscode/launch.json`에 `deviceId: "chrome"` 설정)

## 필수 작업 규칙
1. **한국어 UI 및 오류 안내**: 화면에 표시되는 모든 텍스트, 버튼, 로딩 상태, 오류 안내 문구는 사용자가 이해하기 쉬운 자연스러운 한국어로 작성한다. (예: 네트워크 오류 시 "날씨 정보를 불러오지 못했습니다. 잠시 후 다시 시도해주세요.")
2. **예외 상황 방어**: 날씨 데이터를 가져오지 못하거나 값이 비어 있을 때 앱이 강제 종료되지 않도록 기본값(Fallback)과 '다시 시도' 버튼을 반드시 제공한다.
3. **기온 단위 통일**: 모든 온도는 섭씨(°C) 기준으로 소수점 첫째 자리까지 표시한다.

## 저장소 구조
- `lib/main.dart` — 앱 진입점 (`main`, `MyApp` 등)
- `test/widget_test.dart` — 위젯 테스트 (`flutter_test`)
- `web/index.html` — 웹 부트스트랩 진입점
- `pubspec.yaml` — 의존성 및 Flutter 에셋 설정
- `analysis_options.yaml` — 정적 분석 규칙 (`include: package:flutter_lints/flutter.yaml`)
- `.vscode/launch.json` — Chrome 디버그 실행 설정
- `android/`, `ios/`, `linux/`, `macos/`, `windows/` — 플랫폼 러너 디렉터리 (`analysis_options.yaml`에서 분석 제외)

## 주요 명령어

저장소 루트(`c:\src\week15`)에서 실행합니다:

```powershell
# 의존성 설치
flutter pub get

# 정적 분석
flutter analyze

# 위젯 테스트 실행
flutter test

# Chrome 디버그 실행
flutter run -d chrome

# 웹 프로덕션 빌드
flutter build web
```

## 코드 및 테스트 규칙
- `analysis_options.yaml`(`flutter_lints: ^6.0.0`)의 모든 린트 규칙을 준수합니다.
- 위젯 생성자에는 `const`와 `super.key` 사용을 우선합니다.
- `lib/`와 `test/`에는 빌드/생성 파일을 두지 않으며, 플랫폼별 변경이 꼭 필요한 경우가 아니면 생성된 플랫폼 디렉터리를 수정하지 않습니다.
- UI 위젯이나 동작을 변경할 때는 `test/`의 위젯 테스트를 함께 업데이트/추가하고, 작업 완료 전 `flutter analyze`와 `flutter test`가 모두 통과하는지 확인합니다.
- Windows 환경에서 `flutter` 또는 `dart` CLI를 실행하려면 작업 공간 외부의 Flutter SDK 캐시와 사용자 AppData/Pub 캐시에 대한 읽기/쓰기 권한이 필요합니다.
