import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../data/onboarding_repository.dart';
import '../models/onboarding_item.dart';
import 'widgets/onboarding_indicator.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  Future<void> _handleNext() async {
    HapticFeedback.lightImpact();
    if (_currentIndex < onboardingItems.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeInOutCubic,
      );
    } else {
      await _finishOnboarding(showLogin: true);
    }
  }

  Future<void> _finishOnboarding({bool showLogin = false}) async {
    HapticFeedback.mediumImpact();
    await ref
        .read(onboardingCompletedNotifierProvider.notifier)
        .completeOnboarding();
    if (mounted) {
      context.go(showLogin ? '/login' : '/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLastPage = _currentIndex == onboardingItems.length - 1;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Stack(
              children: [
                // Background subtle radial glow
                Positioned.fill(
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment(0, -0.4),
                        radius: 1.2,
                        colors: [
                          Color(0xFF133F39),
                          Color(0xFF09221F),
                          Color(0xFF061816),
                        ],
                      ),
                    ),
                  ),
                ),

                // Main Layout
                SafeArea(
                  child: Column(
                    children: [
                      // Top Bar with Logo & Skip
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24.0,
                          vertical: 12.0,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // App Logo & Name
                            Row(
                              children: [
                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: AppColors.cardBackground,
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: AppColors.mintAccent.withValues(
                                        alpha: 0.3,
                                      ),
                                    ),
                                  ),
                                  child: const Icon(
                                    Icons.lens_blur_rounded,
                                    color: AppColors.mintAccent,
                                    size: 18,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'SpendLens',
                                  style: TextStyle(
                                    color: AppColors.textPrimary,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.3,
                                  ),
                                ),
                              ],
                            ),

                            // Skip Button
                            if (!isLastPage)
                              TextButton(
                                onPressed: () => _finishOnboarding(),
                                style: TextButton.styleFrom(
                                  foregroundColor: AppColors.textSecondary,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  textStyle: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                child: const Text('Skip'),
                              )
                            else
                              const SizedBox(width: 48, height: 36),
                          ],
                        ),
                      ),

                      // Swipeable PageView (Illustrations)
                      Expanded(
                        child: PageView.builder(
                          controller: _pageController,
                          itemCount: onboardingItems.length,
                          onPageChanged: _onPageChanged,
                          itemBuilder: (context, index) {
                            final item = onboardingItems[index];
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 28.0,
                                vertical: 8.0,
                              ),
                              child: Center(
                                child: Container(
                                  constraints: const BoxConstraints(
                                    maxHeight: 320,
                                    maxWidth: 320,
                                  ),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(28),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withValues(
                                          alpha: 0.35,
                                        ),
                                        blurRadius: 28,
                                        offset: const Offset(0, 12),
                                      ),
                                      BoxShadow(
                                        color: AppColors.mintAccent.withValues(
                                          alpha: 0.1,
                                        ),
                                        blurRadius: 40,
                                        spreadRadius: 2,
                                      ),
                                    ],
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(28),
                                    child: Image.asset(
                                      item.imageAsset,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      // Bottom Rounded Teal Card Container
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.cardBackground,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(36),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.4),
                              blurRadius: 24,
                              offset: const Offset(0, -6),
                            ),
                          ],
                          border: Border(
                            top: BorderSide(
                              color: Colors.white.withValues(alpha: 0.08),
                              width: 1,
                            ),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(28, 20, 28, 32),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Indicator Dots
                              OnboardingIndicator(
                                totalCount: onboardingItems.length,
                                currentIndex: _currentIndex,
                              ),
                              const SizedBox(height: 24),

                              // Animated Title
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 300),
                                transitionBuilder: (child, animation) =>
                                    FadeTransition(
                                      opacity: animation,
                                      child: SlideTransition(
                                        position: Tween<Offset>(
                                          begin: const Offset(0, 0.15),
                                          end: Offset.zero,
                                        ).animate(animation),
                                        child: child,
                                      ),
                                    ),
                                child: KeyedSubtree(
                                  key: ValueKey<int>(_currentIndex),
                                  child: Column(
                                    children: [
                                      RichText(
                                        textAlign: TextAlign.center,
                                        text: TextSpan(
                                          style: const TextStyle(
                                            fontFamily: 'Inter',
                                            fontSize: 27,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.textPrimary,
                                            height: 1.25,
                                            letterSpacing: -0.5,
                                          ),
                                          children: [
                                            TextSpan(
                                              text:
                                                  onboardingItems[_currentIndex]
                                                      .titlePrefix,
                                            ),
                                            TextSpan(
                                              text:
                                                  onboardingItems[_currentIndex]
                                                      .titleHighlight,
                                              style: const TextStyle(
                                                color: AppColors.mintAccent,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                            if (onboardingItems[_currentIndex]
                                                    .titleSuffix !=
                                                null)
                                              TextSpan(
                                                text:
                                                    onboardingItems[_currentIndex]
                                                        .titleSuffix,
                                              ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 16),

                                      // Subtitle description
                                      Text(
                                        onboardingItems[_currentIndex]
                                            .description,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          fontSize: 14.5,
                                          color: AppColors.textSecondary,
                                          height: 1.5,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 28),

                              // Action Pill Button (Next / Get Started)
                              SizedBox(
                                width: double.infinity,
                                height: 56,
                                child: ElevatedButton(
                                  onPressed: _handleNext,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.mintButton,
                                    foregroundColor: AppColors.darkGreenText,
                                    elevation: 0,
                                    shadowColor: Colors.transparent,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  child: Text(
                                    isLastPage ? 'Get Started' : 'Next',
                                    style: const TextStyle(
                                      fontSize: 16.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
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
