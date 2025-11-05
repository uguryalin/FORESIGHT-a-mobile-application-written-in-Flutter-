import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../core/theme/app_theme_data.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (uri.scheme == 'mailto') {
        ScaffoldMessenger.of(navigatorKey.currentContext!).showSnackBar(
          const SnackBar(
              content: Text('Could not open email client.',
                  style: TextStyle(color: Colors.white)),
              backgroundColor: Colors.red),
        );
      } else {
        throw Exception('Could not launch $url');
      }
    }
  }

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    final Color dynamicTextColor =
        isDarkMode ? AppColors.textDark : AppColors.lightBgText;
    final Color primaryColor =
        isDarkMode ? AppColors.primary : AppColors.primaryLight;
    final Color tileColor =
        isDarkMode ? AppColors.surfaceDark : AppColors.surfaceLight;

    return Scaffold(
      appBar: AppBar(
        title:
            Text('About ForeSight', style: TextStyle(color: dynamicTextColor)),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        iconTheme: IconThemeData(color: dynamicTextColor),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ForeSight Weather Application',
              style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: primaryColor),
            ),
            const SizedBox(height: 16),
            Text(
              'This application was developed by Uğur Yalın in October 2025 as a dedicated project solution for modern mobile weather forecasting.',
              style: TextStyle(
                  fontSize: 16, color: dynamicTextColor.withOpacity(0.8)),
            ),
            const SizedBox(height: 32),
            _buildInfoRow(Icons.verified_user, 'Version',
                '1.0.0 (Build 202510)', dynamicTextColor, primaryColor),
            _buildInfoRow(Icons.email, 'Contact Email', 'yalinugur00@gmail.com',
                dynamicTextColor, primaryColor),
            const SizedBox(height: 32),
            Divider(
                color:
                    isDarkMode ? AppColors.gray700 : AppColors.lightBlueGray),
            const SizedBox(height: 24),
            Text(
              'Developer Contact',
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: dynamicTextColor),
            ),
            const SizedBox(height: 16),
            _buildLinkButton(
              context,
              'GitHub Profile',
              Icons.code,
              () => _launchUrl('https://github.com/uguryalin'),
              isDarkMode,
            ),
            _buildLinkButton(
              context,
              'LinkedIn Profile',
              Icons.link,
              () => _launchUrl(
                  'https://www.linkedin.com/in/uğur-yalin-b87a50284'),
              isDarkMode,
            ),
            _buildLinkButton(
              context,
              'Send Email',
              Icons.mail,
              () => _launchUrl('mailto:yalinugur00@gmail.com'),
              isDarkMode,
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String title, String value,
      Color textColor, Color primaryColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: primaryColor, size: 20),
          const SizedBox(width: 16),
          SizedBox(
            width: 120,
            child: Text(title,
                style:
                    TextStyle(fontWeight: FontWeight.bold, color: textColor)),
          ),
          Expanded(
            child: Text(value,
                style: TextStyle(color: textColor.withOpacity(0.7))),
          ),
        ],
      ),
    );
  }

  Widget _buildLinkButton(BuildContext context, String title, IconData icon,
      VoidCallback onTap, bool isDarkMode) {
    final primaryColor =
        isDarkMode ? AppColors.primary : AppColors.primaryLight;
    final borderColor =
        isDarkMode ? AppColors.gray700 : AppColors.lightBlueGray;
    final foregroundColor = isDarkMode ? Colors.white : AppColors.lightBgText;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0),
      child: OutlinedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, color: primaryColor),
        label: Text(title, style: TextStyle(color: foregroundColor)),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: borderColor),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      ),
    );
  }
}
