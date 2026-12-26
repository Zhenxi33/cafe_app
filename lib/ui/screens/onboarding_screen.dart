import 'package:flutter/material.dart';

import '../../state/cafe_app_state.dart';
import '../theme/brutalist_theme.dart';
import '../widgets/brutalist_button.dart';
import '../widgets/drink_image_frame.dart';
import 'auth_screen.dart';

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.title,
    required this.subtitle,
    required this.assetPath,
  });

  final String title;
  final String subtitle;
  final String assetPath;
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.state});

  final CafeAppState state;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;
  bool _isCompleting = false;

  static const List<_OnboardingSlide> _slides = [
    _OnboardingSlide(
      title: 'Craft Your\nPerfect Brew.',
      subtitle: 'Customize your favorite espresso, cold brew, or pastry and pick up freshly prepared.',
      assetPath: 'assets/images/iced_cold_brew.jpg',
    ),
    _OnboardingSlide(
      title: 'Tailored to\nEvery Sip.',
      subtitle: 'Choose your cup size, sweetness, ice level, and house add-ons in just a few taps.',
      assetPath: 'assets/images/iced_matcha_latte.jpg',
    ),
    _OnboardingSlide(
      title: 'Skip the Line,\nPick Up Fresh.',
      subtitle: 'Order ahead for counter pickup and follow live preparation status from Placed to Ready.',
      assetPath: 'assets/images/almond_croissant.jpg',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    if (_isCompleting) return;
    setState(() => _isCompleting = true);
    try {
      await widget.state.completeOnboarding();
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => AuthScreen(state: widget.state),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _isCompleting = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Could not save onboarding state. Please try again.'),
          ),
        );
    }
  }

  void _handlePrimaryAction() {
    if (_currentIndex < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOutCubic,
      );
    } else {
      _completeOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLastSlide = _currentIndex == _slides.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.local_cafe_outlined,
                    size: 22,
                    color: BrutalistColors.espresso,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Cafe Bliss',
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slides.length,
                  onPageChanged: (index) {
                    setState(() => _currentIndex = index);
                  },
                  itemBuilder: (context, index) {
                    final slide = _slides[index];
                    return Column(
                      children: [
                        Expanded(
                          child: DrinkImageFrame(
                            assetPath: slide.assetPath,
                            width: double.infinity,
                            radius: 18,
                          ),
                        ),
                        const SizedBox(height: 28),
                        Text(
                          slide.title,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.displaySmall,
                        ),
                        const SizedBox(height: 12),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            slide.subtitle,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_slides.length, (index) {
                  final active = index == _currentIndex;
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: active ? 8 : 7,
                    height: active ? 8 : 7,
                    decoration: BoxDecoration(
                      color: active
                          ? BrutalistColors.espresso
                          : BrutalistColors.hairline,
                      shape: BoxShape.circle,
                    ),
                  );
                }),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: BrutalistButton(
                      label: isLastSlide ? 'Get Started' : 'Next',
                      onPressed: _handlePrimaryAction,
                    ),
                  ),
                  const SizedBox(width: 12),
                  TextButton(
                    onPressed: _completeOnboarding,
                    style: TextButton.styleFrom(
                      foregroundColor: BrutalistColors.taupe,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 14,
                      ),
                    ),
                    child: const Text(
                      'Skip',
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
