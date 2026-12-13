import 'package:flutter/material.dart';
import 'package:project_cumacariikan/core/constants/app_colors.dart';

/// A centered loading indicator following the CumaCariIkan design system.
///
/// Use [LoadingWidget] inline within a layout, or call
/// [LoadingWidget.fullScreen] for a full-screen overlay variant.
class LoadingWidget extends StatelessWidget {
  const LoadingWidget({
    super.key,
    this.message,
    this.size = 40,
    this.color = AppColors.mintGreen,
    this.strokeWidth = 3.0,
  });

  /// Optional descriptive text shown below the spinner.
  final String? message;

  /// Diameter of the spinner. Defaults to 40.
  final double size;

  /// Color of the spinner. Defaults to mint green.
  final Color color;

  /// Stroke width of the spinner. Defaults to 3.
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: size,
              height: size,
              child: CircularProgressIndicator(
                strokeWidth: strokeWidth,
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: 16),
              Text(
                message!,
                style: const TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: AppColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Returns a full-screen semi-transparent overlay with a loading spinner
  /// and an optional [message].
  ///
  /// Typically used as a [Stack] child to block interaction while an async
  /// operation completes.
  ///
  /// ```dart
  /// Stack(
  ///   children: [
  ///     MainContent(),
  ///     if (isLoading) LoadingWidget.fullScreen(message: 'Memuat...'),
  ///   ],
  /// )
  /// ```
  static Widget fullScreen({
    String? message,
    Color barrierColor = const Color(0x80000000),
  }) {
    return _FullScreenLoading(
      message: message,
      barrierColor: barrierColor,
    );
  }
}

/// Internal widget for the full-screen overlay variant.
class _FullScreenLoading extends StatelessWidget {
  const _FullScreenLoading({
    this.message,
    this.barrierColor = const Color(0x80000000),
  });

  final String? message;
  final Color barrierColor;

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: AbsorbPointer(
        child: Container(
          color: barrierColor,
          alignment: Alignment.center,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 28),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(
                  color: AppColors.shadow,
                  blurRadius: 20,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 48,
                  height: 48,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    valueColor:
                        AlwaysStoppedAnimation<Color>(AppColors.mintGreen),
                  ),
                ),
                if (message != null) ...[
                  const SizedBox(height: 20),
                  Text(
                    message!,
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
