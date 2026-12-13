import 'package:flutter/material.dart';
import 'package:project_cumacariikan/core/constants/app_colors.dart';

/// A widget displayed when an error occurs while loading content.
///
/// Shows an error icon, [title], [description], and an optional retry button
/// in a clean centred layout.
class ErrorStateWidget extends StatelessWidget {
  const ErrorStateWidget({
    super.key,
    this.icon = Icons.error_outline_rounded,
    this.iconSize = 72,
    this.iconColor,
    this.title = 'Terjadi Kesalahan',
    required this.description,
    this.retryLabel = 'Coba Lagi',
    this.onRetry,
    this.padding = const EdgeInsets.all(32),
  });

  /// The icon displayed at the top. Defaults to [Icons.error_outline_rounded].
  final IconData icon;

  /// Size of the icon. Defaults to 72.
  final double iconSize;

  /// Colour of the icon. Defaults to [AppColors.error].
  final Color? iconColor;

  /// Prominent heading text. Defaults to "Terjadi Kesalahan".
  final String title;

  /// Supporting explanatory text describing the error.
  final String description;

  /// Label for the retry button. Defaults to "Coba Lagi".
  final String retryLabel;

  /// Callback when the retry button is tapped. If null, the button is hidden.
  final VoidCallback? onRetry;

  /// Outer padding around the widget content.
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: padding,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Icon ──
            Container(
              width: iconSize + 32,
              height: iconSize + 32,
              decoration: BoxDecoration(
                color: AppColors.errorLight,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: iconSize,
                color: iconColor ?? AppColors.error,
              ),
            ),
            const SizedBox(height: 24),

            // ── Title ──
            Text(
              title,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),

            // ── Description ──
            Text(
              description,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),

            // ── Retry Button ──
            if (onRetry != null) ...[
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 20),
                label: Text(
                  retryLabel,
                  style: const TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primaryDark,
                  side: const BorderSide(
                    color: AppColors.secondaryTeal,
                    width: 1.5,
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
