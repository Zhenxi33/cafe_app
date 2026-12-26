import 'package:flutter/material.dart';

import '../../state/cafe_app_state.dart';
import '../theme/brutalist_theme.dart';
import '../widgets/brutalist_badge.dart';
import '../widgets/brutalist_button.dart';
import '../widgets/drink_image_frame.dart';
import 'auth_screen.dart';

class _OnboardingSlide {
  const _OnboardingSlide({
    required this.indexLabel,
    required this.badge,
    required this.title,
    required this.subtitle,
    required this.imageUrl,
    required this.assetPath,
  });

  final String indexLabel;
  final String badge;
  final String title;
  final String subtitle;
  final String imageUrl;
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

  static const List<_OnboardingSlide> _slides = [
    _OnboardingSlide(
      indexLabel: '01 / 03',
      badge: 'FRESHLY ROASTED',
      title: 'CRAFT YOUR PERFECT BREW',
      subtitle: 'Single-origin espresso, 18-hour cold brew, ceremonial matcha, and baked pastries.',
      imageUrl: 'https://images.unsplash.com/photo-1517701550927-30cf4ba1dba5?auto=format&fit=crop&w=800&q=80',
      assetPath: 'assets/images/iced_cold_brew.jpg',
    ),
    _OnboardingSlide(
      indexLabel: '02 / 03',
      badge: 'CUSTOM SPECS',
      title: 'CUSTOMIZE EVERY SIP',
      subtitle: 'Select exact cup size, sugar percentage, ice level, and optional add-ons.',
      imageUrl: 'https://images.unsplash.com/photo-1515823064-d6e0c04616a7?auto=format&fit=crop&w=800&q=80',
      assetPath: 'assets/images/iced_matcha_latte.jpg',
    ),
    _OnboardingSlide(
      indexLabel: '03 / 03',
      badge: 'LIVE TRACKING',
      title: 'SKIP THE LINE & TRACK LIVE',
      subtitle: 'Order ahead for counter pickup and monitor status from Placed to Ready.',
      imageUrl: 'https://images.unsplash.com/photo-1555507036-ab1f4038808a?auto=format&fit=crop&w=800&q=80',
      assetPath: 'assets/images/almond_croissant.jpg',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    await widget.state.completeOnboarding();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => AuthScreen(state: widget.state)),
    );
  }

  void _handlePrimaryAction() {
    if (_currentIndex < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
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
        child: Column(
          children: [
            Container(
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
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const BrutalistBadge(label: 'CAFE BLISS', inverted: true),
                  const SizedBox(width: 8),
                  Flexible(
                    child: InkWell(
                      onTap: _completeOnboarding,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 4,
                        ),
                        child: Text(
                          '[ SKIP ONBOARDING ]',
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: DrinkImageFrame(
                          imageUrl: slide.imageUrl,
                          assetPath: slide.assetPath,
                          width: double.infinity,
                        ),
                      ),
                      const Divider(),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                BrutalistBadge(label: slide.badge),
                                Text(
                                  slide.indexLabel,
                                  style: Theme.of(context).textTheme.labelLarge,
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Text(
                              slide.title,
                              style: Theme.of(context).textTheme.displaySmall,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              slide.subtitle,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const Divider(),
            Container(
              color: BrutalistColors.concrete,
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: List.generate(_slides.length, (index) {
                      final active = index == _currentIndex;
                      return Expanded(
                        child: Container(
                          height: 6,
                          margin: EdgeInsets.only(
                            right: index == _slides.length - 1 ? 0 : 6,
                          ),
                          decoration: BoxDecoration(
                            color: active
                                ? BrutalistColors.black
                                : BrutalistColors.surface,
                            border: Border.all(
                              color: BrutalistColors.black,
                              width: 1.5,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 14),
                  BrutalistButton(
                    label: isLastSlide ? '[ GET STARTED ]' : '[ NEXT ]',
                    onPressed: _handlePrimaryAction,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
