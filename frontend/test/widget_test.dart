import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/main.dart';
import 'package:frontend/main.dart';             // existing line (your package name may differ)
import 'package:frontend/application_page.dart'; // add this line

void main() {
  testWidgets(
    'Compass application smoke test',
    (WidgetTester tester) async {
      await tester.pumpWidget(const CompassApp());

      await tester.pumpAndSettle();

      expect(
        find.text('My applications'),
        findsOneWidget,
      );

      expect(
        find.text('New application'),
        findsOneWidget,
      );

      await tester.tap(
        find.text('New application'),
      );

      await tester.pumpAndSettle();

      expect(
        find.byType(NewApplicationPage),
        findsOneWidget,
      );

      expect(
        find.text('Apply for a scholarship'),
        findsOneWidget,
      );
    },
  );
}