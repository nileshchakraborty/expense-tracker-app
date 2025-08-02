import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:expense_tracker_app/controllers/home_controller.dart';
import 'package:expense_tracker_app/controllers/settings_controller.dart';
import 'package:expense_tracker_app/views/expense_list_view.dart';
import 'package:expense_tracker_app/models/expense.dart';

void main() {
  group('Expense List and Export', () {
    late HomeController homeController;
    late SettingsController settingsController;

    setUp(() {
      homeController = HomeController();
      settingsController = SettingsController();
      homeController.expenses.addAll([
        Expense(id: '1', title: 'Lunch', amount: 20.0, date: DateTime.now(), category: 'Food'),
        Expense(id: '2', title: 'Taxi', amount: 15.0, date: DateTime.now(), category: 'Transport'),
      ]);
    });

    testWidgets('Displays expense list', (WidgetTester tester) async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: homeController),
            ChangeNotifierProvider.value(value: settingsController),
          ],
          child: MaterialApp(
            home: ExpenseListView(controller: homeController),
          ),
        ),
      );
      expect(find.text('Lunch'), findsOneWidget);
      expect(find.text('Taxi'), findsOneWidget);
      expect(find.byType(Card), findsNWidgets(2));
      expect(find.byType(ListTile), findsNWidgets(2));
    });

    testWidgets('Export button exists and is green', (WidgetTester tester) async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: homeController),
            ChangeNotifierProvider.value(value: settingsController),
          ],
          child: MaterialApp(
            home: ExpenseListView(controller: homeController),
          ),
        ),
      );
      final fab = find.byType(FloatingActionButton);
      expect(fab, findsOneWidget);
      final fabWidget = tester.widget<FloatingActionButton>(fab);
      expect(fabWidget.backgroundColor, SettingsController.primaryGreen);
      expect(find.byIcon(Icons.file_download), findsOneWidget);
    });

    testWidgets('Expense card UI uses ivory/gray and green only for highlights', (WidgetTester tester) async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: homeController),
            ChangeNotifierProvider.value(value: settingsController),
          ],
          child: MaterialApp(
            home: ExpenseListView(controller: homeController),
          ),
        ),
      );
      final card = tester.widget<Card>(find.byType(Card).first);
      expect(card.color, const Color(0xFFEEEEEE)); // mediumGray
      final listTile = tester.widget<ListTile>(find.byType(ListTile).first);
      expect((listTile.trailing as Text).style?.color, SettingsController.primaryGreen);
      expect((listTile.title as Text).style?.color, const Color(0xFF757575)); // darkGray
      expect((listTile.subtitle as Text).style?.color, const Color(0xFF757575)); // darkGray
    });
  });
}
