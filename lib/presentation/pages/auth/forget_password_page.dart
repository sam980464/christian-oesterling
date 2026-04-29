import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:music_swap/core/extensions/responsive_extension.dart';
import 'package:go_router/go_router.dart';
import 'package:music_swap/l10n/app_localizations.dart';
import 'package:music_swap/widgets/hover_fade_in.dart';
import 'package:music_swap/widgets/language_switcher_widget.dart';
import 'package:music_swap/app.dart';

import '../../../presentation/viewmodels/auth_viewmodel.dart';

class ForgotPasswordPage extends ConsumerStatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  ConsumerState<ForgotPasswordPage> createState() =>
      _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends ConsumerState<ForgotPasswordPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _onResetPassword() async {
    if (!_formKey.currentState!.validate()) return;
    final loc = AppLocalizations.of(context)!;

    try {
      await ref
          .read(authViewModelProvider.notifier)
          .sendPasswordResetEmail(_emailController.text.trim());

      if (mounted) {
        rootScaffoldMessengerKey.currentState?.showSnackBar(
          SnackBar(content: Text(loc.forgotPasswordEmailSent)),
        );
        _formKey.currentState?.reset();
        _emailController.clear();
        Future.delayed(const Duration(seconds: 2), () {
          if (mounted && context.canPop()) context.pop();
        });
      }
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      final msg = switch (e.code) {
        'reset-password-exceed-limit' =>
          'Too many reset requests. Please try again later.',
        'invalid-email' => 'This email address is invalid.',
        'user-not-found' => 'No account found with this email.',
        _ => e.message ?? loc.forgotPasswordError,
      };
      rootScaffoldMessengerKey.currentState
          ?.showSnackBar(SnackBar(content: Text(msg)));
    } catch (_) {
      if (mounted) {
        rootScaffoldMessengerKey.currentState?.showSnackBar(
          SnackBar(content: Text(loc.forgotPasswordError)),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authViewModelProvider);
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // Container(
                //   padding: const EdgeInsets.symmetric(
                //       horizontal: 12, vertical: 6),
                //   decoration: BoxDecoration(
                //     color: Colors.grey[800],
                //     borderRadius: BorderRadius.circular(20),
                //   ),
                //   child: const Text('V1.0',
                //       style:
                //           TextStyle(color: Colors.white, fontSize: 12)),
                // ),
                const LanguageSwitcher(),
              ],
            ),
          ),
          const Spacer(),
          Center(
            child: HoverFadeIn(
              child: Container(
                width: context.formMaxWidth,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(loc.forgotPasswordTitle,
                          style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87)),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: _emailController,
                        style: const TextStyle(color: Colors.black),
                        decoration: InputDecoration(
                          labelText: loc.emailLabel,
                          hintText: loc.emailHint,
                          filled: true,
                          fillColor: const Color(0xFFF1F5FE),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) {
                            return loc.emailRequired;
                          }
                          if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(v)) {
                            return loc.emailInvalid;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            padding: EdgeInsets.zero,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(24)),
                          ),
                          onPressed:
                              state.isLoading ? null : _onResetPassword,
                          child: Ink(
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFFC3228E),
                                  Color(0xFFBB1B50)
                                ],
                              ),
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Container(
                              alignment: Alignment.center,
                              child: state.isLoading
                                  ? const CircularProgressIndicator(
                                      color: Colors.white)
                                  : Text(loc.resetCta,
                                      style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white)),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      GestureDetector(
                        onTap: () => context.go('/login'),
                        child: Text(loc.loginNow,
                            style: const TextStyle(
                                color: Colors.blue,
                                fontWeight: FontWeight.w600,
                                decoration: TextDecoration.underline)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}
