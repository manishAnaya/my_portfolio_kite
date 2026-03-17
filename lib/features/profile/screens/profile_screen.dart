import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/portfolio_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_error_widget.dart';
import '../../../core/widgets/app_shimmer.dart';
import '../widgets/margins_detail_card.dart';
import '../widgets/access_card.dart';
import '../widgets/about_card.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(userProfileProvider);
    final marginsAsync = ref.watch(marginsProvider);

    return Scaffold(
      backgroundColor: AppColors.bg0,
      appBar: AppBar(
        title: const Text('Profile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              ref.invalidate(userProfileProvider);
              ref.invalidate(marginsProvider);
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
        children: [
          // ── User identity card ─────────────────────────────────────────
          profileAsync.when(
            loading: () => const AppShimmer(height: 120),
            error:   (e, _) => AppErrorWidget(error: e),
            data:    (p) => _UserCard(
              userName:      p.userName,
              userShortName: p.userShortName,
              email:         p.email,
              userId:        p.userId,
              broker:        p.broker,
            ),
          ),
          const SizedBox(height: 24),

          // ── Margins ────────────────────────────────────────────────────
          Text('Equity Margins',
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 12),
          marginsAsync.when(
            loading: () => const AppShimmer(height: 200),
            error:   (e, _) => AppErrorWidget(error: e),
            data:    (m) => MarginsDetailCard(margins: m),
          ),
          const SizedBox(height: 24),

          // ── Exchange / product access ──────────────────────────────────
          profileAsync.whenOrNull(
            data: (p) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Access',
                    style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 12),
                AccessCard(
                  exchanges:  p.exchanges,
                  products:   p.products,
                  orderTypes: p.orderTypes,
                ),
                const SizedBox(height: 24),
              ],
            ),
          ) ?? const SizedBox.shrink(),

          // ── About ──────────────────────────────────────────────────────
          Text('About', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 12),
          const AboutCard(),
          const SizedBox(height: 32),

          // ── Logout ─────────────────────────────────────────────────────
          _LogoutButton(),
        ],
      ),
    );
  }
}

// ── User Identity Card ────────────────────────────────────────────────────────

class _UserCard extends StatelessWidget {
  final String userName;
  final String userShortName;
  final String email;
  final String userId;
  final String broker;
  const _UserCard({
    required this.userName,
    required this.userShortName,
    required this.email,
    required this.userId,
    required this.broker,
  });

  @override
  Widget build(BuildContext context) {
    final initial = userShortName.isNotEmpty
        ? userShortName[0].toUpperCase()
        : (userName.isNotEmpty ? userName[0].toUpperCase() : 'U');

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end:   Alignment.bottomRight,
          colors: [AppColors.bg2, AppColors.bg1],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderAccent),
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 60, height: 60,
            decoration: BoxDecoration(
              color:  AppColors.accentDim,
              shape:  BoxShape.circle,
              border: Border.all(color: AppColors.accent, width: 2),
            ),
            child: Center(
              child: Text(
                initial,
                style: const TextStyle(
                                    fontSize:   24,
                  fontWeight: FontWeight.w700,
                  color:      AppColors.accent,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(userName,
                    style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 4),
                Text(email,
                    style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _Pill(label: userId),
                    const SizedBox(width: 6),
                    _Pill(label: broker),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  final String label;
  const _Pill({required this.label});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    decoration: BoxDecoration(
      color:        AppColors.bg3,
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(
      label,
      style: const TextStyle(
                fontSize:   11,
        color:      AppColors.textMuted,
      ),
    ),
  );
}

// ── Logout Button ─────────────────────────────────────────────────────────────

class _LogoutButton extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () async {
          final confirmed = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              backgroundColor: AppColors.bg2,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              title: const Text('Logout?',
                  style: TextStyle(color: AppColors.textPrimary)),
              content: const Text(
                'Your Kite access token will be invalidated.\n\n'
                'Note: Kite tokens expire at midnight IST daily regardless.',
                style: TextStyle(
                    color: AppColors.textSecondary, height: 1.5),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Cancel',
                      style: TextStyle(color: AppColors.textMuted)),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Logout',
                      style: TextStyle(color: AppColors.loss)),
                ),
              ],
            ),
          );
          if (confirmed == true) {
            await ref.read(authNotifierProvider.notifier).logout();
            if (context.mounted) context.go('/login');
          }
        },
        icon:  const Icon(Icons.logout_rounded, size: 18, color: AppColors.loss),
        label: const Text('Logout'),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.loss,
          side:            const BorderSide(color: AppColors.loss),
          padding:         const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }
}
