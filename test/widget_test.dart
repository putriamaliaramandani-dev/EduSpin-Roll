import 'package:flutter_test/flutter_test.dart';
import 'package:eduspin_app/main.dart';

void main() {
  testWidgets('EduSpin & Roll renders cleanly', (WidgetTester tester) async {
    await tester.pumpWidget(const EduSpinFlutterApp());
    await tester.pumpAndSettle();

    expect(find.text('EduSpin & Roll'), findsOneWidget);
  });
}