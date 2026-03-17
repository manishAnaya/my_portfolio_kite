import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Full-screen or inline error display with friendly messaging.
class AppErrorWidget extends StatelessWidget {
  final Object error;
  final VoidCallback? onRetry;
  final bool fullScreen;

  const AppErrorWidget({
    super.key,
    required this.error,
    this.onRetry,
    this.fullScreen = false,
  });

  String get _friendlyMessage {
    final msg = error.toString();
    if (msg.contains('403') || msg.contains('TokenException')) {
      return 'Session expired. Please logout and login again.';
    }
    if (msg.contains('SocketException') || msg.contains('NetworkError')) {
      return 'No internet connection. Check your network and retry.';
    }
    if (msg.contains('429')) {
      return 'Too many requests — please wait a moment.';
    }
    if (msg.contains('GeneralException')) {
      return 'Markets may be closed or Kite API is unreachable.';
    }
    return 'Something went wrong. Please retry.';
  }

  @override
  Widget build(BuildContext context) {
    final content = Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.loss.withOpacity(0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.loss.withOpacity(0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline_rounded,
              color: AppColors.loss, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Error',
                  style: TextStyle(
                                        fontWeight: FontWeight.w600,
                    color: AppColors.loss,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _friendlyMessage,
                  style: const TextStyle(
                                        fontSize: 12,
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
                if (onRetry != null) ...[
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: onRetry,
                    child: const Text(
                      'Retry',
                      style: TextStyle(
                                                fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.accent,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );

    if (fullScreen) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: content,
        ),
      );
    }
    return content;
  }
}
