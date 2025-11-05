import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../core/theme/app_theme.dart';
import '../theme_manager.dart';
import 'about_screen.dart';
import 'privacy_policy_screen.dart';
import 'login_screen.dart';
import '../services/unit_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final UnitService _unitService = UnitService();
  bool _isUnitsLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadUnits();
  }

  Future<void> _loadUnits() async {
    await _unitService.loadUnits();
    setState(() {
      _isUnitsLoaded = true;
    });
  }

  void _handleUnitChange(String setting, String unit) async {
    switch (setting) {
      case 'Temperature':
        await _unitService.saveTempUnit(unit);
        break;
      case 'Wind':
        await _unitService.saveWindUnit(unit);
        break;
      case 'Pressure':
        await _unitService.savePressureUnit(unit);
        break;
    }
    setState(() {});
  }

  void _logout() async {
    try {
      await FirebaseAuth.instance.signOut();
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const LoginScreen()),
          (Route<dynamic> route) => false,
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Logout failed: $e',
                style: const TextStyle(color: Colors.white)),
            backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeManager = Provider.of<ThemeManager>(context);
    final isDarkMode = themeManager.themeMode == ThemeMode.dark;
    final textColor = isDarkMode ? AppColors.textDark : AppColors.lightBgText;

    if (!_isUnitsLoaded) {
      return const Scaffold(
        body:
            Center(child: CircularProgressIndicator(color: AppColors.primary)),
      );
    }

    return Scaffold(
      body: Column(
        children: [
          _buildAppBar(context, textColor),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildSectionTitle('Theme Settings', textColor),
                  _buildThemeSetting(
                      context, isDarkMode, themeManager.toggleTheme),
                  _buildSectionTitle('Units of Measurement', textColor),
                  _buildUnitSetting(
                    context,
                    Icons.device_thermostat,
                    'Temperature',
                    ['Celsius', 'Fahrenheit', 'Kelvin'],
                    _unitService.currentTempUnit,
                    (option) => _handleUnitChange('Temperature', option),
                  ),
                  _buildUnitSetting(
                    context,
                    Icons.air,
                    'Wind',
                    ['km/h', 'mph', 'm/s'],
                    _unitService.currentWindUnit,
                    (option) => _handleUnitChange('Wind', option),
                  ),
                  _buildUnitSetting(
                    context,
                    Icons.compress,
                    'Pressure',
                    ['hPa', 'inHg', 'mmHg'],
                    _unitService.currentPressureUnit,
                    (option) => _handleUnitChange('Pressure', option),
                  ),
                  _buildSectionTitle('Information', textColor),
                  _buildInfoTile(
                    context,
                    Icons.info,
                    'About ForeSight',
                    'Details about the application and the developer.',
                    onTap: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const AboutScreen()));
                    },
                  ),
                  _buildInfoTile(
                    context,
                    Icons.shield,
                    'Privacy Policy',
                    'View our data policy and terms.',
                    onTap: () {
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                  const PrivacyPolicyScreen()));
                    },
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            child: ElevatedButton.icon(
              onPressed: _logout,
              icon: const Icon(Icons.logout),
              label: const Text('Log Out'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThemeSetting(
      BuildContext context, bool isDarkMode, VoidCallback toggleTheme) {
    final textColor = isDarkMode ? AppColors.textDark : AppColors.lightBgText;
    final tileColor =
        isDarkMode ? AppColors.surfaceDark : AppColors.surfaceLight;
    final iconColor = isDarkMode ? AppColors.accent : AppColors.primaryLight;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: tileColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'App Theme',
              style: TextStyle(color: textColor, fontSize: 16),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: Icon(
                    Icons.wb_sunny,
                    color: isDarkMode ? AppColors.gray400 : iconColor,
                  ),
                  onPressed: isDarkMode ? toggleTheme : null,
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: Icon(
                    Icons.dark_mode,
                    color: isDarkMode ? iconColor : AppColors.gray400,
                  ),
                  onPressed: isDarkMode ? null : toggleTheme,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, Color textColor) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            InkWell(
              onTap: () => Navigator.pop(context),
              child: Icon(Icons.arrow_back, color: textColor),
            ),
            const Spacer(),
            Text(
              'Settings',
              style: TextStyle(
                color: textColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const Spacer(),
            const SizedBox(width: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title, Color textColor) {
    return Padding(
      padding: const EdgeInsets.only(top: 24.0, bottom: 12.0),
      child: Text(
        title,
        style: TextStyle(
          color: textColor,
          fontSize: 22,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildUnitSetting(
    BuildContext context,
    IconData icon,
    String title,
    List<String> options,
    String selectedOption,
    void Function(String) onSelect,
  ) {
    final isDarkMode = Theme.of(context).brightness == ThemeMode.dark;
    final textColor = isDarkMode ? AppColors.textDark : AppColors.lightBgText;
    final tileColor =
        isDarkMode ? AppColors.surfaceDark : AppColors.surfaceLight;
    final selectionBg =
        isDarkMode ? AppColors.gray700 : AppColors.lightBlueGray;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: tileColor,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primaryLight, size: 30),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: TextStyle(color: textColor, fontSize: 16),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: selectionBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: options.map((option) {
                  final isSelected = option == selectedOption;
                  return Padding(
                    padding: const EdgeInsets.all(2.0),
                    child: Material(
                      color: isSelected
                          ? AppColors.primaryLight
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(6),
                      child: InkWell(
                        onTap: () => onSelect(option),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 6),
                          child: Text(
                            option,
                            style: TextStyle(
                              color: isSelected ? Colors.white : textColor,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoTile(
      BuildContext context, IconData icon, String title, String description,
      {VoidCallback? onTap}) {
    final isDarkMode = Theme.of(context).brightness == ThemeMode.dark;
    final textColor = isDarkMode ? AppColors.textDark : AppColors.lightBgText;
    final tileColor =
        isDarkMode ? AppColors.surfaceDark : AppColors.surfaceLight;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: tileColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Icon(icon, color: AppColors.primaryLight, size: 30),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                          color: textColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w500),
                    ),
                    if (description.isNotEmpty)
                      Text(
                        description,
                        style:
                            TextStyle(color: AppColors.gray400, fontSize: 13),
                      ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: AppColors.gray500),
            ],
          ),
        ),
      ),
    );
  }
}
