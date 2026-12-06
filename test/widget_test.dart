import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:spendlens/main.dart';

void main() {
  testWidgets('App launches with OnboardingScreen', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: SpendLensApp()));
    await tester.pumpAndSettle();

    // Verify SpendLens branding and Onboarding elements are present
    expect(find.text('SpendLens'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is RichText &&
            widget.text.toPlainText().contains('Track Spending'),
      ),
      findsOneWidget,
    );
  });
}
