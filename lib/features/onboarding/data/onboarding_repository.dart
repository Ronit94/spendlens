import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class OnboardingRepository {
  final FlutterSecureStorage _storage;
  static const _onboardingCompleteKey = 'onboarding_completed';

  OnboardingRepository(this._storage);

  Future<bool> isOnboardingCompleted() async {
    final value = await _storage.read(key: _onboardingCompleteKey);
    return value == 'true';
  }

  Future<void> setOnboardingCompleted() async {
    await _storage.write(key: _onboardingCompleteKey, value: 'true');
  }

  Future<void> resetOnboarding() async {
    await _storage.delete(key: _onboardingCompleteKey);
  }
}

final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage();
});

final onboardingRepositoryProvider = Provider<OnboardingRepository>((ref) {
  final storage = ref.watch(secureStorageProvider);
  return OnboardingRepository(storage);
});

final onboardingCompletedNotifierProvider =
    AsyncNotifierProvider<OnboardingNotifier, bool>(OnboardingNotifier.new);

class OnboardingNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    final repo = ref.watch(onboardingRepositoryProvider);
    return repo.isOnboardingCompleted();
  }

  Future<void> completeOnboarding() async {
    final repo = ref.read(onboardingRepositoryProvider);
    await repo.setOnboardingCompleted();
    state = const AsyncValue.data(true);
  }

  Future<void> reset() async {
    final repo = ref.read(onboardingRepositoryProvider);
    await repo.resetOnboarding();
    state = const AsyncValue.data(false);
  }
}
