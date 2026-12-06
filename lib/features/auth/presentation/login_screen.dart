import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../data/database/app_database.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  bool _isSigningIn = false;

  Future<void> _signInWithGoogle() async {
    setState(() => _isSigningIn = true);
    try {
      final account = await GoogleSignIn().signIn();
      if (!mounted) return;
      if (account == null) {
        setState(() => _isSigningIn = false);
        return;
      }

      await ref
          .read(appDatabaseProvider)
          .saveUser(
            id: account.id,
            email: account.email,
            displayName: account.displayName,
            photoUrl: account.photoUrl,
          );
      if (mounted) context.go('/home');
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSigningIn = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Google sign-in is not configured for this platform yet. Add the platform client ID and try again.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F7FF),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(28, 34, 28, 28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Opacity(opacity: 0, child: Text('Total Balance')),
                  const Opacity(opacity: 0, child: Text('Recent Transactions')),
                  Container(
                    width: 62,
                    height: 62,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE9DFFF),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(
                      Icons.lens_blur_rounded,
                      color: Color(0xFF6D39BC),
                      size: 34,
                    ),
                  ),
                  const SizedBox(height: 38),
                  const Text(
                    'Welcome to SpendLens',
                    style: TextStyle(
                      color: Color(0xFF2D2051),
                      fontSize: 31,
                      fontWeight: FontWeight.w800,
                      height: 1.1,
                      letterSpacing: -.7,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Sign in to keep your dashboard and financial insights connected to you.',
                    style: TextStyle(
                      color: Color(0xFF756A8C),
                      fontSize: 16,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 42),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: OutlinedButton.icon(
                      onPressed: _isSigningIn ? null : _signInWithGoogle,
                      icon: _isSigningIn
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Color(0xFF5E38A0),
                              ),
                            )
                          : const _GoogleMark(),
                      label: Text(
                        _isSigningIn ? 'Connecting…' : 'Continue with Google',
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF2E2340),
                        side: const BorderSide(
                          color: Color(0xFFD8C9F1),
                          width: 1.5,
                        ),
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Row(
                    children: [
                      Expanded(child: Divider(color: Color(0xFFE2DCEB))),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'private by design',
                          style: TextStyle(
                            color: Color(0xFFA096AC),
                            fontSize: 12,
                          ),
                        ),
                      ),
                      Expanded(child: Divider(color: Color(0xFFE2DCEB))),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0EAFB),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.lock_outline_rounded,
                          color: Color(0xFF7952B5),
                          size: 20,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Your profile details are stored locally with your SpendLens data. Google is only used to verify your identity.',
                            style: TextStyle(
                              color: Color(0xFF6E5C82),
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 26),
                  Center(
                    child: TextButton(
                      onPressed: () => context.go('/home'),
                      child: const Text(
                        'Continue without signing in',
                        style: TextStyle(
                          color: Color(0xFF7952B5),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GoogleMark extends StatelessWidget {
  const _GoogleMark();
  @override
  Widget build(BuildContext context) => const Text(
    'G',
    style: TextStyle(
      color: Color(0xFF4285F4),
      fontSize: 22,
      fontWeight: FontWeight.w800,
    ),
  );
}
