import 'package:flutter_test/flutter_test.dart';
import 'package:week3_first_app/main.dart';

void main() {
  testWidgets('calculator shows a zero on start', (tester) async {
    await tester.pumpWidget(const MainApp());

    expect(find.text('0'), findsWidgets);
  });
}
