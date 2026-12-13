import 'package:flutter/material.dart';
import 'package:project_cumacariikan/core/constants/app_colors.dart';

/// Enum defining the visual variant of [CustomButton].
enum ButtonVariant {
  /// Mint green background with dark teal text.
  primary,

  /// Dark teal background with white text.
  secondary,

  /// Transparent background with teal border.
  outlined,

  /// Text-only button with no background or border.
  text,
}

/// A reusable button widget that follows the CumaCariIkan design system.
///
/// Supports four visual variants via [ButtonVariant], loading and disabled
/// states, and an optional leading icon.
class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.variant = ButtonVariant.primary,
    this.isLoading = false,
    this.isDisabled = false,
    this.icon,
    this.width,
    this.height,
  });

  /// Label displayed on the button.
  final String text;

  /// Callback when the button is tapped. Ignored while [isLoading] or
  /// [isDisabled] is true.
  final VoidCallback? onPressed;

  /// The visual style variant of the button.
  final ButtonVariant variant;

  /// When true, replaces the label with a [CircularProgressIndicator].
  final bool isLoading;

  /// When true, the button appears faded and does not respond to taps.
  final bool isDisabled;

  /// Optional icon displayed before the label text.
  final IconData? icon;

  /// Explicit width override. Defaults to [double.infinity].
  final double? width;

  /// Explicit height override. Defaults to 52.
  final double? height;

  // ─────────────────────────── Helpers ───────────────────────────────────

  bool get _enabled => !isLoading && !isDisabled && onPressed != null;

  VoidCallback? get _effectiveOnPressed => _enabled ? onPressed : null;

  @override
  Widget build(BuildContext context) {
    final effectiveHeight = height ?? 52.0;

    return SizedBox(
      width: width ?? double.infinity,
      height: effectiveHeight,
      child: switch (variant) {
        ButtonVariant.primary => _buildPrimary(),
        ButtonVariant.secondary => _buildSecondary(),
        ButtonVariant.outlined => _buildOutlined(),
        ButtonVariant.text => _buildText(),
      },
    );
  }

  // ─────────────────────────── Variants ─────────────────────────────────

  Widget _buildPrimary() {
    return ElevatedButton(
      onPressed: _effectiveOnPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.mintGreen,
        foregroundColor: AppColors.primaryDark,
        disabledBackgroundColor: AppColors.mintGreen.withValues(alpha: 0.4),
        disabledForegroundColor: AppColors.primaryDark.withValues(alpha: 0.4),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      ),
      child: _buildChild(AppColors.primaryDark),
    );
  }

  Widget _buildSecondary() {
    return ElevatedButton(
      onPressed: _effectiveOnPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: AppColors.textOnPrimary,
        disabledBackgroundColor: AppColors.primaryDark.withValues(alpha: 0.4),
        disabledForegroundColor:
            AppColors.textOnPrimary.withValues(alpha: 0.4),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      ),
      child: _buildChild(AppColors.textOnPrimary),
    );
  }

  Widget _buildOutlined() {
    return OutlinedButton(
      onPressed: _effectiveOnPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.secondaryTeal,
        disabledForegroundColor:
            AppColors.secondaryTeal.withValues(alpha: 0.4),
        side: BorderSide(
          color: _enabled
              ? AppColors.secondaryTeal
              : AppColors.secondaryTeal.withValues(alpha: 0.4),
          width: 1.5,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      ),
      child: _buildChild(AppColors.secondaryTeal),
    );
  }

  Widget _buildText() {
    return TextButton(
      onPressed: _effectiveOnPressed,
      style: TextButton.styleFrom(
        foregroundColor: AppColors.secondaryTeal,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
      child: _buildChild(AppColors.secondaryTeal),
    );
  }

  // ─────────────────────────── Inner Content ────────────────────────────

  Widget _buildChild(Color indicatorColor) {
    if (isLoading) {
      return SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          valueColor: AlwaysStoppedAnimation<Color>(indicatorColor),
        ),
      );
    }

    if (icon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 8),
          Text(
            text,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      );
    }

    return Text(
      text,
      style: const TextStyle(
        fontFamily: 'Poppins',
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
