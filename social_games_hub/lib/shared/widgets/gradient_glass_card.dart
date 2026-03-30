import 'package:flutter/material.dart';
import 'frosted_glass_container.dart';

class GradientGlassCard extends StatelessWidget {
  final Widget child;
  final List<Color>? gradientColors; // Optional overlay gradient
  final double width;
  final double height;
  final EdgeInsetsGeometry padding;
  final double borderRadius;

  const GradientGlassCard({
    super.key,
    required this.child,
    this.gradientColors,
    this.width = double.infinity,
    this.height = 140,
    this.padding = const EdgeInsets.all(24),
    this.borderRadius = 24,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // The frosted base
        FrostedGlassContainer(
          width: width,
          height: height,
          borderRadius: borderRadius,
          padding: padding,
          child: SizedBox.expand(child: child),
        ),
        // Optional Gradient overlay (like the 'Invite member' card in image)
        if (gradientColors != null)
          Positioned.fill(
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(borderRadius),
                  gradient: LinearGradient(
                    colors: [
                      gradientColors!.first.withAlpha(120),
                      gradientColors!.last.withAlpha(20),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
