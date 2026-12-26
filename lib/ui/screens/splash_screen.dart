import 'dart:async';

import 'package:flutter/material.dart';

import '../../state/cafe_app_state.dart';
import '../theme/cafe_theme.dart';
import '../widgets/cafe_button.dart';
import '../widgets/cafe_card.dart';
import 'auth_screen.dart';
import 'home_menu_screen.dart';
import 'onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    required this.state,
    this.splashDelay = const Duration(milliseconds: 1200),
  });

  final CafeAppState state;
  final Duration splashDelay;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  Timer? _navTimer;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    super.dispose();
  }

  Future<void> _initialize() async {
    setState(() => _loadError = null);
    try {
      await widget.state.loadFromStorage();
      if (!mounted) return;
      _navTimer?.cancel();
      _navTimer = Timer(widget.splashDelay, _routeNext);
    } on FormatException {
      if (!mounted) return;
      setState(() {
        _loadError = 'Your saved data could not be read. Nothing was deleted.';
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loadError = 'Could not load your saved data.';
      });
    }
  }

  void _routeNext() {
    if (!mounted) return;
    final Widget destination;
    if (!widget.state.hasSeenOnboarding) {
      destination = OnboardingScreen(state: widget.state);
    } else if (!widget.state.isLoggedIn) {
      destination = AuthScreen(state: widget.state);
    } else {
      destination = HomeMenuScreen(state: widget.state);
    }

    Navigator.of(context)
        .pushReplacement(MaterialPageRoute<void>(builder: (_) => destination));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    color: CafeColors.surface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: CafeColors.hairline,
                      width: CafeTheme.borderWidth,
                    ),
                  ),
                  child: const Icon(
                    Icons.local_cafe_outlined,
                    size: 40,
                    color: CafeColors.espresso,
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Cafe App',
                  style: Theme.of(context).textTheme.displaySmall
                      ?.copyWith(fontSize: 32, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  'Specialty Coffee & Bakery',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 36),
                if (_loadError != null)
                  CafeCard(
                    child: Column(
                      children: [
                        Text(
                          _loadError!,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        const SizedBox(height: 16),
                        CafeButton(label: 'Retry', onPressed: _initialize),
                      ],
                    ),
                  )
                else
                  ClipRRect(
                    borderRadius: BorderRadius.circular(CafeTheme.pillRadius),
                    child: const SizedBox(
                      width: 140,
                      height: 4,
                      child: LinearProgressIndicator(
                        color: CafeColors.caramel,
                        backgroundColor: CafeColors.hairline,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
