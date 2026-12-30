import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// A horizontal dashed line with semicircular cutouts on both edges,
/// giving ticket cards a realistic boarding-pass look.
class TicketNotchDivider extends StatelessWidget {
  final Color notchColor;
  final Color dashColor;
  final double notchRadius;
  final double height;

  const TicketNotchDivider({
    super.key,
    this.notchColor = AppColors.background,
    this.dashColor = AppColors.border,
    this.notchRadius = 11,
    this.height = 24,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: notchRadius + 6),
            child: LayoutBuilder(
              builder: (context, constraints) {
                const dashWidth = 6.0;
                const dashGap = 5.0;
                final dashCount = (constraints.maxWidth / (dashWidth + dashGap))
                    .floor()
                    .clamp(1, 200);
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(
                    dashCount,
                    (_) => SizedBox(
                      width: dashWidth,
                      height: 1.5,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: dashColor,
                          borderRadius: BorderRadius.circular(1),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Positioned(
            left: -notchRadius,
            child: _NotchCircle(radius: notchRadius, color: notchColor),
          ),
          Positioned(
            right: -notchRadius,
            child: _NotchCircle(radius: notchRadius, color: notchColor),
          ),
        ],
      ),
    );
  }
}

class _NotchCircle extends StatelessWidget {
  final double radius;
  final Color color;

  const _NotchCircle({required this.radius, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.border, width: 1),
      ),
    );
  }
}
