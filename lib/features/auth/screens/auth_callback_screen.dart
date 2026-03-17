import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/auth_provider.dart';
import '../../../core/theme/app_colors.dart';

/// Handles the OAuth deep-link callback after Kite login.
/// Receives [requestToken] from the URL query params and exchanges
/// it for an access_token via [AuthNotifier.loginWithRequestToken].
class AuthCallbackScreen extends ConsumerStatefulWidget {
  final String? requestToken;
  const AuthCallbackScreen({super.key, this.requestToken});

  @override
  ConsumerState<AuthCallbackScreen> createState() => _AuthCallbackScreenState();
}

class _AuthCallbackScreenState extends ConsumerState<AuthCallbackScreen> {
  String _status = 'Authenticating…';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _exchange());
  }

  Future<void> _exchange() async {
    if (widget.requestToken == null) {
      setState(() => _status = 'No token received. Please try again.');
      return;
    }

    final notifier = ref.read(authNotifierProvider.notifier);
    await notifier.loginWithRequestToken(widget.requestToken!);

    final authState = ref.read(authNotifierProvider);
    authState.whenOrNull(
      data: (s) {
        if (s.isLoggedIn && mounted) context.go('/dashboard');
      },
      error: (e, _) {
        if (mounted) setState(() => _status = 'Login failed: $e');
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg0,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 64, height: 64,
                decoration: BoxDecoration(
                  color:        AppColors.accentDim,
                  borderRadius: BorderRadius.circular(20),
                  border:       Border.all(color: AppColors.borderAccent),
                ),
                child: const Icon(Icons.lock_open_rounded,
                    color: AppColors.accent, size: 30),
              ),
              const SizedBox(height: 24),
              Text(_status,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              const Text(
                'Exchanging token with Kite Connect',
                style: TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
              const SizedBox(height: 40),
              const CircularProgressIndicator(
                  color: AppColors.accent, strokeWidth: 2),
            ],
          ),
        ),
      ),
    );
  }
}
