import 'package:flutter_test/flutter_test.dart';
import '../lib/main.dart'; // main.dart 위치가 다르면 경로를 맞춰주세요.

void main() {
  testWidgets('덧셈 계산(12 + 5 = 17) 및 디스플레이 갱신 검증', (WidgetTester tester) async {
    // 1. Arrange (준비): 계산기 앱을 실행하고 초기 상태 확인
    await tester.pumpWidget(const CalculatorApp());

    // 초기 화면에는 디스플레이의 '0'과 키패드 버튼 '0'이 총 2개 존재함
    expect(find.text('0'), findsNWidgets(2));

    // 2. Act (실행): '1', '2', '+', '5', '=' 버튼을 순서대로 탭
    await tester.tap(find.text('1'));
    await tester.tap(find.text('2'));
    await tester.tap(find.text('+'));
    await tester.tap(find.text('5'));
    await tester.tap(find.text('='));
    await tester.pump(); // 상태 변경 후 화면 다시 그리기

    // 3. Assert (검증): 상단 계산식과 하단 결과값이 PRD 기준대로 표시되는지 확인
    expect(find.text('12.0 + 5 ='), findsOneWidget);
    expect(find.text('17'), findsOneWidget);
  });
}
