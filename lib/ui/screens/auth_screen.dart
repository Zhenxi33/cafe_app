import 'package:flutter/material.dart';

import '../../state/cafe_app_state.dart';
import '../theme/brutalist_theme.dart';
import '../widgets/brutalist_badge.dart';
import '../widgets/brutalist_button.dart';
import 'home_menu_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.state});

  final CafeAppState state;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isSignUp = false;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    final saved = widget.state.profile;
    if (saved.name.isNotEmpty) _nameController.text = saved.name;
    if (saved.email.isNotEmpty) _emailController.text = saved.email;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final email = _emailController.text.trim();
    final rawName = _nameController.text.trim();
    final derivedName = rawName.isNotEmpty
        ? rawName
        : (email.contains('@') ? email.split('@').first : 'Coffee Lover');

    await widget.state.loginOrSignUp(name: derivedName, email: email);

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => HomeMenuScreen(state: widget.state),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: const BoxDecoration(
                  color: BrutalistColors.concrete,
                  border: Border(
                    bottom: BorderSide(
                      color: BrutalistColors.black,
                      width: BrutalistTheme.borderWidth,
                    ),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const BrutalistBadge(label: 'AUTH // LOCAL ACCESS'),
                    const SizedBox(height: 12),
                    Text(
                      _isSignUp ? 'CREATE ACCOUNT' : 'MEMBER LOGIN',
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _isSignUp
                          ? 'Register locally to save favorites, cart, and orders.'
                          : 'Sign in to access your saved cafe profile.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: _ModeCell(
                      label: 'LOGIN',
                      selected: !_isSignUp,
                      hasRightBorder: true,
                      onTap: () => setState(() => _isSignUp = false),
                    ),
                  ),
                  Expanded(
                    child: _ModeCell(
                      label: 'SIGN UP',
                      selected: _isSignUp,
                      hasRightBorder: false,
                      onTap: () => setState(() => _isSignUp = true),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_isSignUp) ...[
                        Text(
                          'FULL NAME',
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _nameController,
                          textInputAction: TextInputAction.next,
                          decoration: const InputDecoration(
                            hintText: 'e.g. Sokha Dara',
                          ),
                          validator: (value) {
                            if (!_isSignUp) return null;
                            if (value == null || value.trim().length < 2) {
                              return 'Enter your name';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                      ],
                      Text(
                        'EMAIL ADDRESS',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          hintText: 'you@example.com',
                        ),
                        validator: (value) {
                          final text = value?.trim() ?? '';
                          if (text.isEmpty || !text.contains('@')) {
                            return 'Enter a valid email address';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'PASSWORD',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _submit(),
                        decoration: InputDecoration(
                          hintText: 'Minimum 6 characters',
                          suffixIcon: IconButton(
                            onPressed: () {
                              setState(
                                () => _obscurePassword = !_obscurePassword,
                              );
                            },
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              color: BrutalistColors.black,
                            ),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.length < 6) {
                            return 'Password must be at least 6 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      BrutalistButton(
                        label: _isSignUp ? '[ CREATE ACCOUNT ]' : '[ LOGIN ]',
                        onPressed: _submit,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'OFFLINE MODE // DATA STORED LOCALLY ON DEVICE.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontFamily: BrutalistTheme.monoFont,
                          fontSize: 10.5,
                        ),
                      ),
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

class _ModeCell extends StatelessWidget {
  const _ModeCell({
    required this.label,
    required this.selected,
    required this.hasRightBorder,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool hasRightBorder;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: selected ? BrutalistColors.black : BrutalistColors.surface,
          border: Border(
            bottom: const BorderSide(
              color: BrutalistColors.black,
              width: BrutalistTheme.borderWidth,
            ),
            right: hasRightBorder
                ? const BorderSide(
                    color: BrutalistColors.black,
                    width: BrutalistTheme.borderWidth,
                  )
                : BorderSide.none,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontFamily: BrutalistTheme.monoFont,
            fontSize: 13,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.0,
            color: selected
                ? BrutalistColors.background
                : BrutalistColors.black,
          ),
        ),
      ),
    );
  }
}
