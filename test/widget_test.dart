import 'package:flutter_test/flutter_test.dart';
import 'package:neka_seda/main.dart';

void main() {
  testWidgets('splash shows brand', (WidgetTester tester) async {
    await tester.pumpWidget(const NekaApp());
    expect(find.text('نکا صدا'), findsWidgets);
  });
}