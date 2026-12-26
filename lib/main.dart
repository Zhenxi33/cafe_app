import 'package:flutter/material.dart';

import 'state/cafe_app_state.dart';
import 'storage/local_storage.dart';
import 'ui/screens/splash_screen.dart';
import 'ui/theme/cafe_theme.dart';

void main() {
  runApp(const CafeApp());
}

class CafeApp extends StatefulWidget {
  const CafeApp({
    super.key,
    this.state,
    this.splashDelay = const Duration(milliseconds: 1200),
    this.orderStatusStepDuration = const Duration(seconds: 4),
  });

  final CafeAppState? state;
  final Duration splashDelay;
  final Duration orderStatusStepDuration;

  @override
  State<CafeApp> createState() => _CafeAppState();
}

class _CafeAppState extends State<CafeApp> {
  late final CafeAppState _state;
  late final bool _ownsState;

  @override
  void initState() {
    super.initState();
    _ownsState = widget.state == null;
    _state =
        widget.state ??
        CafeAppState(
          storage: LocalStorage(),
          orderStatusStepDuration: widget.orderStatusStepDuration,
        );
  }

  @override
  void dispose() {
    if (_ownsState) {
      _state.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cafe App',
      debugShowCheckedModeBanner: false,
      theme: CafeTheme.lightTheme,
      home: SplashScreen(state: _state, splashDelay: widget.splashDelay),
    );
  }
}
