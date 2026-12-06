class OnboardingItem {
  final String titlePrefix;
  final String titleHighlight;
  final String? titleSuffix;
  final String description;
  final String imageAsset;

  const OnboardingItem({
    required this.titlePrefix,
    required this.titleHighlight,
    this.titleSuffix,
    required this.description,
    required this.imageAsset,
  });
}

const List<OnboardingItem> onboardingItems = [
  OnboardingItem(
    titlePrefix: 'Track Spending,\n',
    titleHighlight: 'Effortlessly',
    titleSuffix: null,
    description:
        'Import bank statements, UPI logs, and SMS alerts to gain 360° visibility into where your money goes.',
    imageAsset: 'assets/images/onboarding_tracking.jpg',
  ),
  OnboardingItem(
    titlePrefix: 'Smart Insights\nand ',
    titleHighlight: 'Categories',
    titleSuffix: null,
    description:
        'Automatic expense categorization powered by offline intelligence, keeping your budgets impeccably structured.',
    imageAsset: 'assets/images/onboarding_categorize.jpg',
  ),
  OnboardingItem(
    titlePrefix: 'Your Data, Secure\nand ',
    titleHighlight: 'Private',
    titleSuffix: null,
    description:
        'Rest assured with bank-level encryption and privacy controls that keep your information safe every step of the way.',
    imageAsset: 'assets/images/onboarding_security.jpg',
  ),
];
