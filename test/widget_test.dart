import 'package:flutter_test/flutter_test.dart';
import 'package:aluminum_glass_flutter/main.dart';

void main() {
  testWidgets('App loads smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const AluminumDesignerApp());
    expect(find.byType(AluminumDesignerApp), findsOneWidget);
  });
}
