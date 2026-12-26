import 'package:flutter/material.dart';

import '../../state/cafe_app_state.dart';
import '../theme/cafe_theme.dart';
import '../widgets/cafe_button.dart';
import '../widgets/cafe_card.dart';
import 'home_menu_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.state});

  final CafeAppState state;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _loginEmailController = TextEditingController();
  final TextEditingController _loginPasswordController =
      TextEditingController();
  final TextEditingController _signUpNameController = TextEditingController();
  final TextEditingController _signUpEmailController = TextEditingController();
  final TextEditingController _signUpPasswordController =
      TextEditingController();

  static final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  bool _isSignUp = false;
  bool _obscurePassword = true;
  bool _isSubmitting = false;
  String? _authError;

  TextEditingController get _activeEmailController =>
      _isSignUp ? _signUpEmailController : _loginEmailController;

  TextEditingController get _activePasswordController =>
      _isSignUp ? _signUpPasswordController : _loginPasswordController;

  @override
  void initState() {
    super.initState();
    final saved = widget.state.profile;
    if (saved.email.isNotEmpty) {
      _loginEmailController.text = saved.email;
    }
  }

  @override
  void dispose() {
    _loginEmailController.dispose();
    _loginPasswordController.dispose();
    _signUpNameController.dispose();
    _signUpEmailController.dispose();
    _signUpPasswordController.dispose();
    super.dispose();
  }

  void _setMode(bool signUp) {
    if (_isSignUp == signUp) return;
    setState(() {
      _isSignUp = signUp;
      _authError = null;
    });
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    setState(() => _authError = null);
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isSubmitting = true);

    final email = _activeEmailController.text.trim();
    final password = _activePasswordController.text;

    try {
      if (_isSignUp) {
        await widget.state.signUp(
          name: _signUpNameController.text.trim(),
          email: email,
          password: password,
        );
      } else {
        await widget.state.login(email: email, password: password);
      }

      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => HomeMenuScreen(state: widget.state),
        ),
      );
    } on AuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _authError = error.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Could not save your profile. Please try again.'),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.local_cafe_outlined,
                    size: 22,
                    color: CafeColors.caramel,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Cafe App',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Text(
                _isSignUp ? 'Create Account' : 'Welcome Back',
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: 6),
              Text(
                _isSignUp
                    ? 'Join to bookmark drinks, manage your cart, and track pickup orders.'
                    : 'Sign in to pick up right where your last brew left off.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: CafeColors.softSurface,
                  borderRadius: BorderRadius.circular(CafeTheme.controlRadius),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _ModePill(
                        label: 'Login',
                        selected: !_isSignUp,
                        onTap: () => _setMode(false),
                      ),
                    ),
                    Expanded(
                      child: _ModePill(
                        label: 'Sign Up',
                        selected: _isSignUp,
                        onTap: () => _setMode(true),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              CafeCard(
                padding: const EdgeInsets.all(18),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_isSignUp) ...[
                        Text(
                          'Full Name',
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          key: const ValueKey('signup_name'),
                          controller: _signUpNameController,
                          textInputAction: TextInputAction.next,
                          onChanged: (_) {
                            if (_authError != null) {
                              setState(() => _authError = null);
                            }
                          },
                          decoration: const InputDecoration(
                            hintText: 'e.g. Hem Eamsocheat',
                            prefixIcon: Icon(
                              Icons.person_outline_rounded,
                              color: CafeColors.taupe,
                            ),
                          ),
                          validator: (value) {
                            if (!_isSignUp) return null;
                            if (value == null || value.trim().length < 2) {
                              return 'Please enter your name';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                      ],
                      Text(
                        'Email Address',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        key: ValueKey(
                          _isSignUp ? 'signup_email' : 'login_email',
                        ),
                        controller: _activeEmailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        onChanged: (_) {
                          if (_authError != null) {
                            setState(() => _authError = null);
                          }
                        },
                        decoration: const InputDecoration(
                          hintText: 'you@example.com',
                          prefixIcon: Icon(
                            Icons.mail_outline_rounded,
                            color: CafeColors.taupe,
                          ),
                        ),
                        validator: (value) {
                          final text = value?.trim() ?? '';
                          if (!_emailPattern.hasMatch(text)) {
                            return 'Enter a valid email address';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Password',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        key: ValueKey(
                          _isSignUp ? 'signup_password' : 'login_password',
                        ),
                        controller: _activePasswordController,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _submit(),
                        onChanged: (_) {
                          if (_authError != null) {
                            setState(() => _authError = null);
                          }
                        },
                        decoration: InputDecoration(
                          hintText: 'Minimum 6 characters',
                          prefixIcon: const Icon(
                            Icons.lock_outline_rounded,
                            color: CafeColors.taupe,
                          ),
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
                              color: CafeColors.taupe,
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
                      if (_authError != null) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: CafeColors.danger.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(
                              CafeTheme.controlRadius,
                            ),
                            border: Border.all(
                              color: CafeColors.danger.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Padding(
                                padding: EdgeInsets.only(top: 1),
                                child: Icon(
                                  Icons.error_outline_rounded,
                                  size: 18,
                                  color: CafeColors.danger,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _authError!,
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(
                                        color: CafeColors.danger,
                                        fontWeight: FontWeight.w500,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      CafeButton(
                        label: _isSignUp ? 'Create Account' : 'Login',
                        onPressed: _isSubmitting ? null : _submit,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  'Local demo profile — stored only on this device (no remote authentication).',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModePill extends StatelessWidget {
  const _ModePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: selected ? CafeColors.espresso : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: selected ? CafeColors.surface : CafeColors.taupe,
          ),
        ),
      ),
    );
  }
}
