import 'package:flutter_test/flutter_test.dart';
import 'package:currency_converter/main.dart';

void main() {
  testWidgets('App starts and shows loading screen', (WidgetTester tester) async {
    await tester.pumpWidget(const CurrencyConverterApp());
    expect(find.text('Převodník měn'), findsOneWidget);
  });
}
