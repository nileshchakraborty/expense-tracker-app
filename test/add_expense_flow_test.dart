import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:expense_tracker_app/controllers/home_controller.dart';
import 'package:expense_tracker_app/controllers/settings_controller.dart';
import 'package:expense_tracker_app/views/add_expense_view.dart';

void main() {
  group('Add Expense Flow', () {
    late HomeController homeController;
    late SettingsController settingsController;

    setUp(() {
      homeController = HomeController();
      settingsController = SettingsController();
    });

    testWidgets('Shows encryption key dialog if key is missing', (WidgetTester tester) async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: homeController),
            ChangeNotifierProvider.value(value: settingsController),
          ],
          child: MaterialApp(
            routes: {'/settings': (context) => Scaffold(body: Text('Settings'))},
            home: AddExpenseView(controller: homeController),
          ),
        ),
      );
      await tester.enterText(find.byType(TextFormField).first, 'Test Expense');
      await tester.enterText(find.byType(TextFormField).at(1), '100');
      await tester.tap(find.byIcon(Icons.save));
      await tester.pumpAndSettle();
      expect(find.text('Encryption Key Not Found'), findsOneWidget);
      expect(find.text('Go to Settings'), findsOneWidget);
    });

    testWidgets('Successfully adds expense when encryption key is present', (WidgetTester tester) async {
      // Simulate setting a PIN and key
      settingsController.setPin('1234');
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: homeController),
            ChangeNotifierProvider.value(value: settingsController),
          ],
          child: MaterialApp(
            home: AddExpenseView(controller: homeController),
          ),
        ),
      );
      await tester.enterText(find.byType(TextFormField).first, 'Test Expense');
      await tester.enterText(find.byType(TextFormField).at(1), '100');
      await tester.tap(find.byIcon(Icons.save));
      await tester.pumpAndSettle();
      // Should not show encryption key dialog
      expect(find.text('Encryption Key Not Found'), findsNothing);
      // Expense should be added
      expect(homeController.expenses.any((e) => e.title == 'Test Expense'), isTrue);
    });

    testWidgets('Add Expense UI uses ivory/gray and green only for highlights', (WidgetTester tester) async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: homeController),
            ChangeNotifierProvider.value(value: settingsController),
          ],
          child: MaterialApp(
            home: AddExpenseView(controller: homeController),
          ),
        ),
      );
      final dialog = find.byType(Dialog);
      expect(dialog, findsOneWidget);
      final textFieldFinder = find.byType(TextFormField).first;
      final textFieldElement = tester.element(textFieldFinder);
      final inputDecoratorFinder = find.descendant(
        of: textFieldFinder,
        matching: find.byType(InputDecorator),
      );
      expect(inputDecoratorFinder, findsOneWidget);
      final inputDecoratorWidget = tester.widget<InputDecorator>(inputDecoratorFinder);
      expect(inputDecoratorWidget.decoration.fillColor, const Color(0xFFF5F5F5)); // lightGray
      final titleText = find.text('Add Expense');
      expect(titleText, findsOneWidget);
      final titleWidget = tester.widget<Text>(titleText);
      expect(titleWidget.style?.color, SettingsController.primaryGreen);
    });
  });
}
