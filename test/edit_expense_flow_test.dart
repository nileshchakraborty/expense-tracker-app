import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:expense_tracker_app/controllers/home_controller.dart';
import 'package:expense_tracker_app/controllers/settings_controller.dart';
import 'package:expense_tracker_app/views/edit_expense_view.dart';
import 'package:expense_tracker_app/models/expense.dart';

void main() {
  group('Edit Expense Flow', () {
    late HomeController homeController;
    late SettingsController settingsController;
    late Expense expense;

    setUp(() {
      homeController = HomeController();
      settingsController = SettingsController();
      expense = Expense(
        id: '1',
        title: 'Lunch',
        amount: 20.0,
        date: DateTime.now(),
        category: 'Food',
      );
      homeController.expenses.add(expense);
    });

    testWidgets('Edit expense updates the expense', (WidgetTester tester) async {
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: homeController),
            ChangeNotifierProvider.value(value: settingsController),
          ],
          child: MaterialApp(
            home: Builder(
              builder: (context) => ElevatedButton(
                child: Text('Edit'),
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => EditExpenseView(
                      controller: homeController,
                      expense: expense,
                      index: 0,
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Edit'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).first, 'Dinner');
      await tester.tap(find.text('Update'));
      await tester.pumpAndSettle();
      expect(homeController.expenses[0].title, 'Dinner');
    });
  });
}
