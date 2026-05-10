import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:pomodoro_app/core/constants/app_constants.dart';

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.glass = false,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  /// Şeffaf cam (glassmorphism): blur + hafif parlak kenar; genelde koyu zeminde kullanılır.
  final bool glass;

  static const double _glassBlurSigma = 26;

  @override
  Widget build(BuildContext context) {
    final pad =
        padding ?? const EdgeInsets.all(AppConstants.paddingMd);
    final radius = BorderRadius.circular(AppConstants.cardRadius);

    if (glass) {
      final isDark = Theme.of(context).brightness == Brightness.dark;

      final gradient = isDark
          ? const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.fromRGBO(255, 255, 255, 0.26),
                Color.fromRGBO(255, 255, 255, 0.07),
                Color.fromRGBO(255, 255, 255, 0.05),
                Color.fromRGBO(255, 255, 255, 0.14),
              ],
              stops: [0.0, 0.35, 0.65, 1.0],
            )
          : LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.82),
                Colors.white.withValues(alpha: 0.48),
                Colors.white.withValues(alpha: 0.58),
              ],
              stops: const [0.0, 0.48, 1.0],
            );

      final borderColor = isDark
          ? Colors.white.withValues(alpha: 0.28)
          : Colors.white.withValues(alpha: 0.92);

      Widget glassChild = Container(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.12),
              blurRadius: isDark ? 32 : 20,
              offset: Offset(0, isDark ? 14 : 8),
              spreadRadius: isDark ? -6 : -2,
            ),
            if (isDark)
              BoxShadow(
                color: Colors.white.withValues(alpha: 0.07),
                blurRadius: 16,
                offset: const Offset(0, -2),
                spreadRadius: -12,
              ),
          ],
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: BackdropFilter(
            filter: ImageFilter.blur(
              sigmaX: _glassBlurSigma,
              sigmaY: _glassBlurSigma,
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: gradient,
                borderRadius: radius,
                border: Border.all(color: borderColor, width: 1),
              ),
              child: Padding(padding: pad, child: child),
            ),
          ),
        ),
      );

      if (onTap != null) {
        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            splashColor: Theme.of(context).colorScheme.primary.withValues(
                  alpha: 0.14,
                ),
            highlightColor: Theme.of(context).colorScheme.primary.withValues(
                  alpha: 0.07,
                ),
            child: glassChild,
          ),
        );
      }
      return glassChild;
    }

    final card = Card(
      elevation: AppConstants.cardElevation,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: pad,
        child: child,
      ),
    );

    if (onTap == null) return card;

    return InkWell(
      onTap: onTap,
      borderRadius: radius,
      child: card,
    );
  }
}
