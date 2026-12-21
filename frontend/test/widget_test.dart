import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/main.dart';
import 'package:frontend/student/application_page.dart';

void main() {
  testWidgets(
    'Compass application smoke test',
    (WidgetTester tester) async {
      await tester.pumpWidget(const CompassApp());
      await tester.pumpAndSettle();

      // The app now starts on Home, so open the Applications tab first.
      await tester.tap(find.byIcon(Icons.assignment_outlined));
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