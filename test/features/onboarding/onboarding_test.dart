import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlens/features/onboarding/data/onboarding_repository.dart';
import 'package:spendlens/main.dart';

class FakeOnboardingRepository implements OnboardingRepository {
  bool completed = false;

  @override
  Future<bool> isOnboardingCompleted() async => completed;

  @override
  Future<void> setOnboardingCompleted() async {
    completed = true;
  }

  @override
  Future<void> resetOnboarding() async {
    completed = false;
  }
}

void main() {
  testWidgets('Onboarding flow steps through slides to Get Started',
      (WidgetTester tester) async {
    final fakeRepo = FakeOnboardingRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onboardingRepositoryProvider.overrideWithValue(fakeRepo),
        ],
        child: const SpendLensApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Slide 1: Track Spending
    expect(find.text('Next'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);

    // Tap Next -> Slide 2
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(
      find.byWidgetPredicate(
        (w) =>
            w is RichText &&
            w.text.toPlainText().contains('Smart Insights'),
      ),
      findsOneWidget,
    );

    // Tap Next -> Slide 3 (Your Data, Secure and Private)
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(
      find.byWidgetPredicate(
        (w) =>
            w is RichText &&
            w.text.toPlainText().contains('Your Data, Secure') &&
            w.text.toPlainText().contains('Private'),
      ),
      findsOneWidget,
    );

    // On last slide, button becomes "Get Started" and "Skip" is gone
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.text('Skip'), findsNothing);

    // Tap Get Started -> Transitions to HomeScreen
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    // We should now be on the home screen
    expect(find.text('Total Balance'), findsOneWidget);
    expect(find.text('Recent Transactions'), findsOneWidget);
    expect(fakeRepo.completed, true);
  });

  testWidgets('Tapping Skip navigates directly to HomeScreen',
      (WidgetTester tester) async {
    final fakeRepo = FakeOnboardingRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          onboardingRepositoryProvider.overrideWithValue(fakeRepo),
        ],
        child: const SpendLensApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Skip'), findsOneWidget);
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('Total Balance'), findsOneWidget);
    expect(fakeRepo.completed, true);
  });
}
