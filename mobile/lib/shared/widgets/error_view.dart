import 'package:flutter/material.dart';

/// Full-screen error state with retry button
class ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  final IconData icon;

  const ErrorView({
    super.key,
    this.message = 'Đã xảy ra lỗi. Vui lòng thử lại.',
    this.onRetry,
    this.icon = Icons.error_outline,
  });

  /// Network error preset
  factory ErrorView.network({VoidCallback? onRetry}) => ErrorView(
        message: 'Không có kết nối mạng.\nVui lòng kiểm tra lại.',
        icon: Icons.wifi_off_rounded,
        onRetry: onRetry,
      );

  /// Empty state preset
  factory ErrorView.empty({String? message, IconData? icon}) => ErrorView(
        message: message ?? 'Không có dữ liệu',
        icon: icon ?? Icons.inbox_rounded,
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: theme.colorScheme.outline),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Thử lại'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
