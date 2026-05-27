import 'package:flutter_test/flutter_test.dart';
import 'package:ahahahimia/main.dart';

void main() {
  testWidgets('Проверка запуска приложения', (WidgetTester tester) async {
    // Рендерим нашу игру
    await tester.pumpWidget(const AhahahimiaApp());

    // Проверяем, что на экране отображается заголовок игры
    expect(find.text('АХАХАХИМИЯ 🧪'), findsOneWidget);
  });
}