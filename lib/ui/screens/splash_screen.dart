import 'dart:async';

import 'package:flutter/material.dart';

import '../../state/cafe_app_state.dart';
import '../theme/brutalist_theme.dart';
import '../widgets/brutalist_badge.dart';
import '../widgets/brutalist_button.dart';
import '../widgets/brutalist_card.dart';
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
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: const BoxDecoration(
                color: BrutalistColors.concrete,
                border: Border(
                  bottom: BorderSide(
                    color: BrutalistColors.black,
                    width: BrutalistTheme.borderWidth,
                  ),
                ),
              ),
              child: const Text(
                'SYS // CAFE BLISS ORDERING TERMINAL',
                style: TextStyle(
                  fontFamily: BrutalistTheme.monoFont,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
            ),
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const BrutalistCard(
                        color: BrutalistColors.black,
                        padding: EdgeInsets.all(22),
                        child: Icon(
                          Icons.local_cafe_sharp,
                          size: 56,
                          color: BrutalistColors.background,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'CAFE BLISS',
                        style: Theme.of(context).textTheme.displaySmall
                            ?.copyWith(fontSize: 32, letterSpacing: 2.4),
                      ),
                      const SizedBox(height: 10),
                      const BrutalistBadge(label: 'COFFEE / MATCHA / BAKERY'),
                      const SizedBox(height: 36),
                      if (_loadError != null)
                        BrutalistCard(
                          color: BrutalistColors.concrete,
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              Text(
                                _loadError!,
                                textAlign: TextAlign.center,
                                style: Theme.of(context).textTheme.bodyLarge,
                              ),
                              const SizedBox(height: 14),
                              BrutalistButton(
                                label: '[ RETRY ]',
                                onPressed: _initialize,
                              ),
                            ],
                          ),
                        )
                      else
                        Container(
                          width: 180,
                          height: 10,
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: BrutalistColors.black,
                              width: BrutalistTheme.borderWidth,
                            ),
                          ),
                          child: const LinearProgressIndicator(
                            backgroundColor: BrutalistColors.concrete,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
