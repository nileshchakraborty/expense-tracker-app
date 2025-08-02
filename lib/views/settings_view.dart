import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/settings_controller.dart';

class SettingsView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final controller = Provider.of<SettingsController>(context);
    final pinController = TextEditingController();
    return Scaffold(
      appBar: AppBar(
        title: Text('Settings', style: TextStyle(fontWeight: FontWeight.bold)),
        elevation: 2,
        backgroundColor: Colors.green.shade700, // Consistent green shade for header
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                elevation: 6,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                color: Colors.green.shade50, // Consistent card color
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.lock, color: Colors.green.shade700, size: 28),
                          SizedBox(width: 8),
                          Text('Security', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: Colors.green.shade700)),
                        ],
                      ),
                      SizedBox(height: 20),
                      TextField(
                        controller: pinController,
                        decoration: InputDecoration(
                          labelText: controller.pin == null ? 'Set PIN' : 'Change PIN',
                          prefixIcon: Icon(Icons.pin, color: Colors.green.shade700),
                          filled: true,
                          fillColor: Colors.green.shade100,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.green.shade200)),
                        ),
                        obscureText: true,
                      ),
                      SizedBox(height: 12),
                      ElevatedButton(
                        child: Text(controller.pin == null ? 'Set PIN' : 'Update PIN'),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green.shade700, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                        onPressed: () async {
                          final pin = pinController.text.trim();
                          if (pin.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Please enter a PIN.')));
                            return;
                          }
                          await controller.setPin(pin);
                          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('PIN set successfully!')));
                        },
                      ),
                      SizedBox(height: 16),
                      Row(
                        children: [
                          Switch(
                            value: controller.biometricEnabled,
                            onChanged: (val) {
                              // Add biometric toggle logic here
                            },
                            activeColor: Colors.green.shade700,
                          ),
                          SizedBox(width: 8),
                          Text('Enable Biometric', style: TextStyle(fontWeight: FontWeight.w500, color: Colors.green.shade700)),
                        ],
                      ),
                      SizedBox(height: 16),
                      ElevatedButton.icon(
                        icon: Icon(Icons.save, color: Colors.white),
                        label: Text('Save', style: TextStyle(fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          backgroundColor: Colors.green.shade700,
                          padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          elevation: 4,
                        ),
                        onPressed: () {
                          // Add save logic here
                        },
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 24),
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                color: Colors.green.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.info_outline, color: Colors.green.shade700, size: 28),
                          SizedBox(width: 8),
                          Text('App Info', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, color: Colors.green.shade700)),
                        ],
                      ),
                      SizedBox(height: 16),
                      Text('Version: 1.0.0', style: TextStyle(fontWeight: FontWeight.w500, color: Colors.green.shade700)),
                      SizedBox(height: 8),
                      Text('Developed by Nilesh Chakraborty', style: TextStyle(color: Colors.green.shade700)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
