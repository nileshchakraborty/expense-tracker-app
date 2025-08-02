import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:expense_tracker_app/controllers/home_controller.dart';
import 'package:expense_tracker_app/controllers/settings_controller.dart';
import 'package:expense_tracker_app/views/add_expense_view.dart';

void main() {
  group('Navigation Flow', () {
    late HomeController homeController;
    late SettingsController settingsController;

    setUp(() {
      homeController = HomeController();
      settingsController = SettingsController();
    });

    testWidgets('Navigate to Settings from encryption key dialog', (WidgetTester tester) async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: homeController),
            ChangeNotifierProvider.value(value: settingsController),
          ],
          child: MaterialApp(
            routes: {'/settings': (context) => Scaffold(body: Text('Settings Screen'))},
            home: AddExpenseView(controller: homeController),
          ),
        ),
      );
      await tester.enterText(find.byType(TextFormField).first, 'Test Expense');
      await tester.enterText(find.byType(TextFormField).at(1), '100');
      await tester.tap(find.byIcon(Icons.save));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Go to Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Settings Screen'), findsOneWidget);
    });
  });
}

