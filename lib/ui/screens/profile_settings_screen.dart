import 'package:flutter/material.dart';

import '../../state/cafe_app_state.dart';
import '../theme/cafe_theme.dart';
import '../widgets/cafe_button.dart';
import '../widgets/cafe_card.dart';
import '../widgets/confirmation_dialog.dart';
import '../widgets/section_band.dart';
import 'auth_screen.dart';

class ProfileSettingsScreen extends StatefulWidget {
  const ProfileSettingsScreen({super.key, required this.state});

  final CafeAppState state;

  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  static const List<String> _sexOptions = ['Male', 'Female', 'Other'];
  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final RegExp _phonePattern = RegExp(r'^[0-9+\-\s()]+$');

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  String _selectedSex = '';
  bool _isSaving = false;
  bool _isLoggingOut = false;

  @override
  void initState() {
    super.initState();
    final profile = widget.state.profile;
    _nameController.text = profile.name;
    _phoneController.text = profile.phone;
    _emailController.text = profile.email;
    _selectedSex = profile.sex;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (_isSaving) return;
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final email = _emailController.text.trim();

    if (name.length < 2) {
      _showMessage('Name must be at least 2 characters');
      return;
    }

    if (phone.isNotEmpty) {
      final digitsOnly = phone.replaceAll(RegExp(r'\D'), '');
      if (!_phonePattern.hasMatch(phone) || digitsOnly.length < 8) {
        _showMessage('Enter a valid phone number (at least 8 digits)');
        return;
      }
    }

    if (!_emailPattern.hasMatch(email)) {
      _showMessage('Enter a valid email address');
      return;
    }

    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Save Changes',
      message: 'Save your updated profile details?',
      confirmLabel: 'Save',
    );
    if (!confirmed || !mounted || _isSaving) return;

    setState(() => _isSaving = true);
    try {
      await widget.state.updateProfile(
        name: name,
        email: email,
        sex: _selectedSex,
        phone: phone,
      );
      if (!mounted) return;
      _showMessage('Profile saved');
    } catch (_) {
      if (!mounted) return;
      _showMessage('Could not save profile. Please try again.');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _logout() async {
    if (_isLoggingOut) return;
    final confirmed = await showConfirmDialog(
      context: context,
      title: 'Log Out',
      message: 'Are you sure you want to log out of this account?',
      confirmLabel: 'Log Out',
      isDanger: true,
    );
    if (!confirmed || !mounted) return;

    setState(() => _isLoggingOut = true);
    try {
      await widget.state.logout();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
          builder: (_) => AuthScreen(state: widget.state),
        ),
        (_) => false,
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoggingOut = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Could not log out. Please try again.')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        final profile = widget.state.profile;

        return Scaffold(
          appBar: AppBar(title: const Text('Profile')),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CafeCard(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: const BoxDecoration(
                          color: CafeColors.softSurface,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          profile.firstName.substring(0, 1),
                          style: const TextStyle(
                            color: CafeColors.espresso,
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              profile.name.isEmpty
                                  ? 'Cafe App Member'
                                  : profile.name,
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              profile.email.isEmpty
                                  ? 'No email saved'
                                  : profile.email,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const SectionBand(title: 'Account Details'),
                CafeCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Display Name',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _nameController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          hintText: 'e.g. Hem Eamsocheat',
                          prefixIcon: Icon(
                            Icons.person_outline_rounded,
                            color: CafeColors.taupe,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Sex',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _sexOptions.map((option) {
                          final selected = _selectedSex == option;
                          return GestureDetector(
                            onTap: () {
                              setState(() => _selectedSex = option);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? CafeColors.espresso
                                    : CafeColors.softSurface,
                                borderRadius: BorderRadius.circular(
                                  CafeTheme.pillRadius,
                                ),
                                border: Border.all(
                                  color: selected
                                      ? CafeColors.espresso
                                      : CafeColors.hairline,
                                  width: CafeTheme.borderWidth,
                                ),
                              ),
                              child: Text(
                                option,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: selected
                                      ? CafeColors.surface
                                      : CafeColors.espresso,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Phone Number',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          hintText: 'e.g. 012 345 678',
                          prefixIcon: Icon(
                            Icons.phone_outlined,
                            color: CafeColors.taupe,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Email',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.done,
                        decoration: const InputDecoration(
                          hintText: 'you@example.com',
                          prefixIcon: Icon(
                            Icons.mail_outline_rounded,
                            color: CafeColors.taupe,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      CafeButton(
                        label: 'Save Changes',
                        onPressed: _isSaving ? null : _saveProfile,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                CafeButton(
                  label: 'Log Out',
                  variant: CafeButtonVariant.danger,
                  onPressed: _isLoggingOut ? null : _logout,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
