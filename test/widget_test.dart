
import 'package:flutter_test/flutter_test.dart';
import 'package:kadoyu/main.dart';

void main() {
  testWidgets('KADOYU welcome page tampil', (WidgetTester tester) async {
    await tester.pumpWidget(const KadoyuApp());

    expect(find.text('KADOYU'), findsOneWidget);
    expect(find.text('Welcome to KADOYU'), findsOneWidget);
  });
}
