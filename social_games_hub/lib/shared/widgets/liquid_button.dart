import 'package:flutter/material.dart';

class LiquidButton extends StatefulWidget {
  final VoidCallback onPressed;
  final String text;
  final List<Color> gradientColors;
  final double width;
  final double height;
  final TextStyle? textStyle;

  const LiquidButton({
    super.key,
    required this.onPressed,
    required this.text,
    this.gradientColors = const [Color(0xFF9B51E0), Color(0xFFFF61D2)], // Default Purple to Magenta
    this.width = double.infinity,
    this.height = 64,
    this.textStyle,
  });

  @override
  State<LiquidButton> createState() => _LiquidButtonState();
}

class _LiquidButtonState extends State<LiquidButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      reverseDuration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onPressed();
      },
      onTapCancel: () => _controller.reverse(),
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) => Transform.scale(
          scale: _scaleAnimation.value,
          child: child,
        ),
        child: Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(32),
            gradient: LinearGradient(
              colors: widget.gradientColors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              // Liquid outer glow
              BoxShadow(
                color: widget.gradientColors.last.withAlpha(100),
                blurRadius: 24,
                spreadRadius: 2,
                offset: const Offset(0, 10),
              ),
              // Inner light reflection top
              BoxShadow(
                color: Colors.white.withAlpha(120),
                blurRadius: 8,
                spreadRadius: -2,
                offset: const Offset(0, -3),
              ),
              // Inner dark shadow bottom
              BoxShadow(
                color: Colors.black.withAlpha(50),
                blurRadius: 8,
                spreadRadius: -2,
                offset: const Offset(0, 4),
              ),
            ],
            // Glossy top overlay border
            border: Border.all(
              color: Colors.white.withAlpha(120),
              width: 1.5,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            widget.text,
            style: widget.textStyle ??
                const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
          ),
        ),
      ),
    );
  }
}
