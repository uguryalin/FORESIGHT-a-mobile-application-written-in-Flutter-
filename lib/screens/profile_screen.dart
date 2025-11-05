import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../core/theme/app_colors.dart';
import 'change_password_screen.dart';

const List<String> availableAvatars = [
  'assets/images/avatar_default.png',
  'assets/images/avatar_male.png',
  'assets/images/avatar_female.png',
];

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final User? currentUser = FirebaseAuth.instance.currentUser;
  late final TextEditingController _usernameController;

  String _selectedAvatarUrl = availableAvatars[0];
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _usernameController =
        TextEditingController(text: currentUser?.displayName ?? 'My Profile');
  }

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  void _saveChanges() async {
    final newUsername = _usernameController.text.trim();

    if (currentUser == null || newUsername.isEmpty) {
      _showSnackBar('error: user not found.', Colors.red);
      return;
    }
    if (newUsername == currentUser!.displayName) {
      _showSnackBar('error: No changes made to username.', AppColors.gray700);
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      await currentUser!.updateDisplayName(newUsername);

      if (mounted) {
        _showSnackBar(
            'User name updated successfully!', AppColors.primaryLight);
      }
    } on FirebaseAuthException catch (e) {
      String errorMessage = 'Update failed: ${e.message}';
      if (mounted) {
        _showSnackBar(errorMessage, Colors.red);
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar('unknown error occurred.', Colors.red);
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white)),
        backgroundColor: color,
      ),
    );
  }

  void _showAvatarSelectionDialog() {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final dialogBg =
        isDarkMode ? AppColors.surfaceDark : AppColors.surfaceLight;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          decoration: BoxDecoration(
            color: dialogBg,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(25.0)),
          ),
          padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Choose Your Avatar',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                ),
              ),
              const SizedBox(height: 25),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: availableAvatars.map((path) {
                  return _buildAvatarOption(path);
                }).toList(),
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAvatarOption(String path) {
    final isSelected = path == _selectedAvatarUrl;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final selectionColor =
        isDarkMode ? AppColors.primary : AppColors.primaryLight;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedAvatarUrl = path;
        });
        Navigator.pop(context);
      },
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isSelected ? selectionColor : AppColors.gray700,
                width: isSelected ? 4 : 2,
              ),
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: selectionColor.withOpacity(0.5),
                        blurRadius: 8,
                      )
                    ]
                  : null,
            ),
            child: ClipOval(
              child: Image.asset(
                path,
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            path == availableAvatars[0]
                ? 'Default'
                : (path == availableAvatars[1] ? 'Male' : 'Female'),
            style: TextStyle(
              color: isSelected ? selectionColor : AppColors.gray400,
              fontWeight: FontWeight.w500,
            ),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDarkMode ? AppColors.textDark : AppColors.lightText;
    final inputColor =
        isDarkMode ? AppColors.surfaceDark : AppColors.surfaceLight;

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
                  const SizedBox(height: 16),
                  Column(
                    children: [
                      Container(
                        width: 128,
                        height: 128,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: inputColor,
                          border: Border.all(
                              color: AppColors.primaryLight, width: 3),
                        ),
                        child: ClipOval(
                          child: Image.asset(
                            _selectedAvatarUrl,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _usernameController.text,
                        style: TextStyle(
                          color: textColor,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: 400,
                        child: OutlinedButton(
                          onPressed: _showAvatarSelectionDialog,
                          style: OutlinedButton.styleFrom(
                            side:
                                const BorderSide(color: AppColors.primaryLight),
                            foregroundColor: AppColors.primaryLight,
                            backgroundColor:
                                AppColors.primaryLight.withOpacity(0.1),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text('Change Picture'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  _buildEditableField(
                      'Username', _usernameController, Icons.edit),
                  const SizedBox(height: 16),
                  _buildPasswordButton(),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            child: ElevatedButton(
              onPressed: _isSaving ? null : _saveChanges,
              child: _isSaving
                  ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 3),
                    )
                  : const Text('Save Changes'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, Color textColor) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            InkWell(
              onTap: () => Navigator.pop(context),
              child: Icon(Icons.arrow_back, color: textColor),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                'Profile',
                style: TextStyle(
                  color: textColor,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.left,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEditableField(
      String label, TextEditingController controller, IconData icon) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final inputColor =
        isDarkMode ? AppColors.surfaceDark : AppColors.surfaceLight;
    final textColor = isDarkMode ? AppColors.textDark : AppColors.lightText;
    final hintColor = isDarkMode
        ? AppColors.gray700
        : AppColors.primaryLight.withOpacity(0.6);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4.0, bottom: 8.0),
          child: Text(
            label,
            style: TextStyle(
                color: textColor, fontSize: 16, fontWeight: FontWeight.w500),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: inputColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color:
                    isDarkMode ? AppColors.gray700 : AppColors.lightBlueGray),
          ),
          child: TextField(
            controller: controller,
            style: TextStyle(color: textColor),
            decoration: InputDecoration(
              isDense: true,
              contentPadding:
                  const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
              border: InputBorder.none,
              suffixIcon: Icon(icon, color: hintColor),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordButton() {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final inputColor =
        isDarkMode ? AppColors.surfaceDark : AppColors.surfaceLight;
    final textColor = isDarkMode ? AppColors.textDark : AppColors.lightText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4.0, bottom: 8.0),
          child: Text(
            'Password',
            style: TextStyle(
                color: textColor, fontSize: 16, fontWeight: FontWeight.w500),
          ),
        ),
        InkWell(
          onTap: () {
            Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (context) => const ChangePasswordScreen()));
          },
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
            decoration: BoxDecoration(
              color: inputColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color:
                      isDarkMode ? AppColors.gray700 : AppColors.lightBlueGray),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Change password',
                  style: TextStyle(color: textColor, fontSize: 16),
                ),
                Icon(
                  Icons.arrow_forward_ios,
                  color: AppColors.gray400,
                  size: 18,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
