import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:expense_tracker_app/controllers/home_controller.dart';
import 'package:expense_tracker_app/controllers/settings_controller.dart';
import 'package:expense_tracker_app/views/add_expense_view.dart';

void main() {
  group('Category Management', () {
    late HomeController homeController;
    late SettingsController settingsController;

    setUp(() {
      homeController = HomeController();
      settingsController = SettingsController();
    });

    testWidgets('Add new category', (WidgetTester tester) async {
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
      await tester.tap(find.byTooltip('Add Category'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Travel');
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.text('Travel'), findsWidgets);
    });
  });
}
