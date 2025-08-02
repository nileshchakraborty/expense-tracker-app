import 'package:flutter/material.dart';
import '../controllers/home_controller.dart';
import '../models/expense.dart';
import 'package:fl_chart/fl_chart.dart';
import '../controllers/settings_controller.dart';

class ExportExpenseView extends StatelessWidget {
  final HomeController controller;
  final bool showChartOnly;
  ExportExpenseView({required this.controller, this.showChartOnly = false});

  @override
  Widget build(BuildContext context) {
    final expenses = controller.expenses;
    if (showChartOnly) {
      return _buildPieChart(expenses);
    }
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      elevation: 8,
      backgroundColor: SettingsController.lightGreen,
      title: Row(
        children: [
          Icon(Icons.file_download, color: SettingsController.primaryGreen),
          SizedBox(width: 8),
          Text('Export Expenses', style: TextStyle(fontWeight: FontWeight.bold, color: SettingsController.primaryGreen)),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Export feature coming soon!', style: TextStyle(fontSize: 16, color: SettingsController.primaryGreen)),
          SizedBox(height: 16),
          Divider(),
          SizedBox(height: 8),
          _buildPieChart(expenses),
        ],
      ),
      actions: [
        TextButton(
          child: Text('Close', style: TextStyle(color: SettingsController.primaryGreen)),
          style: TextButton.styleFrom(padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8), backgroundColor: SettingsController.lightGreen),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }

  Widget _buildPieChart(List<Expense> expenses) {
    if (expenses.isEmpty) {
      return Center(child: Text('No data for chart'));
    }
    Map<String, double> dataMap = {};
    for (var expense in expenses) {
      dataMap[expense.category] = (dataMap[expense.category] ?? 0) + expense.amount;
    }
    final sections = dataMap.entries.map((entry) {
      return PieChartSectionData(
        value: entry.value,
        title: entry.key,
        color: Colors.indigo,
        radius: 60,
        titleStyle: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
      );
    }).toList();
    return SizedBox(
      height: 150,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Card(
          elevation: 6,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          color: SettingsController.accentGreen,
          child: PieChart(
            PieChartData(
              sections: sections,
              sectionsSpace: 2,
              centerSpaceRadius: 40,
            ),
          ),
        ),
      ),
    );
  }
}
