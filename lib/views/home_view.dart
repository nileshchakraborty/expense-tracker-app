import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/home_controller.dart';
import '../controllers/settings_controller.dart';
import 'add_expense_view.dart';
import 'edit_expense_view.dart';
import 'settings_view.dart';
import 'export_expense_view.dart';
import 'expense_tracker_title.dart';
import 'expense_list_view.dart';

class HomeView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<HomeController>(context);
    return Scaffold(
      appBar: AppBar(
        title: ExpenseTrackerTitle(),
        elevation: 2,
        backgroundColor: SettingsController.primaryGreen,
        foregroundColor: Colors.white,
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [SettingsController.primaryGreen, SettingsController.accentGreen]),
                borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
                boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.account_circle, size: 40, color: SettingsController.primaryGreen),
                  ),
                  SizedBox(height: 12),
                  Text('Welcome!', style: TextStyle(fontSize: 20, color: Colors.white, fontWeight: FontWeight.bold)),
                  Text('Expense Tracker', style: TextStyle(fontSize: 16, color: Colors.white70)),
                ],
              ),
            ),
            ListTile(
              leading: Icon(Icons.home, color: SettingsController.primaryGreen),
              title: Text('Home', style: TextStyle(fontWeight: FontWeight.w500, color: SettingsController.primaryGreen)),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: Icon(Icons.add, color: SettingsController.primaryGreen),
              title: Text('Add Expense', style: TextStyle(fontWeight: FontWeight.w500, color: SettingsController.primaryGreen)),
              onTap: () {
                Navigator.pop(context);
                showDialog(
                  context: context,
                  builder: (context) => AddExpenseView(controller: controller),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.settings, color: SettingsController.primaryGreen),
              title: Text('Settings', style: TextStyle(fontWeight: FontWeight.w500, color: SettingsController.primaryGreen)),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => SettingsView()),
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.file_download, color: SettingsController.primaryGreen),
              title: Text('Export', style: TextStyle(fontWeight: FontWeight.w500, color: SettingsController.primaryGreen)),
              onTap: () {
                Navigator.pop(context);
                showDialog(
                  context: context,
                  builder: (context) => ExportExpenseView(controller: controller),
                );
              },
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ExpenseTrackerTitle(),
            SizedBox(height: 16),
            Expanded(
              child: Card(
                elevation: 6,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                color: SettingsController.lightGreen,
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: ExpenseListView(controller: controller),
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showDialog(
          context: context,
          builder: (context) => AddExpenseView(controller: controller),
        ),
        backgroundColor: SettingsController.primaryGreen,
        child: Icon(Icons.add, color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 4,
      ),
    );
  }

  Widget _buildLandingPage() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 32, horizontal: 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.green.shade200, Colors.teal.shade100],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(Icons.wallet, size: 60, color: Colors.green.shade700),
          SizedBox(height: 12),
          Text('Welcome to Expense Tracker!', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.green.shade900)),
          SizedBox(height: 8),
          Text('Track your expenses, visualize your spending, and stay in control of your budget.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.black87)),
        ],
      ),
    );
  }
}
