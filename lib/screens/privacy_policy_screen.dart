import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text('Privacy Policy', style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Data Collection and Usage',
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary),
            ),
            const SizedBox(height: 16),
            Text(
              'ForeSight only collects location data required to display local weather information. We do not store or share any personal identifying information (PII) of the user.',
              style: TextStyle(fontSize: 16, color: AppColors.gray400),
            ),
            const SizedBox(height: 16),
            Text(
              'All rights to this application are reserved by Uğur YALIN, 2025. Contact: yalinugur00@gmail.com for inquiries.',
              style: TextStyle(fontSize: 16, color: AppColors.gray400),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
