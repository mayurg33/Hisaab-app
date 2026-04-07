import 'package:flutter/material.dart';

class ClayContainer extends StatefulWidget {
  final Widget child;
  final Color baseColor;
  final double borderRadius;
  final double spread;
  final double depth;
  final VoidCallback? onTap;

  const ClayContainer({
    super.key,
    required this.child,
    this.baseColor = const Color(0xFFF0F0F0),
    this.borderRadius = 30.0,
    this.spread = 10,
    this.depth = 10,
    this.onTap,
  });

  @override
  State<ClayContainer> createState() => _ClayContainerState();
}

class _ClayContainerState extends State<ClayContainer> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    if (widget.onTap != null) _controller.forward();
  }

  void _handleTapUp(TapUpDetails details) {
    if (widget.onTap != null) {
      _controller.reverse();
      widget.onTap!();
    }
  }

  void _handleTapCancel() {
    if (widget.onTap != null) _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          decoration: BoxDecoration(
            color: widget.baseColor,
            borderRadius: BorderRadius.circular(widget.borderRadius),
            boxShadow: [
              // Dark outer shadow
              BoxShadow(
                color: Colors.black.withOpacity(0.12),
                offset: Offset(widget.depth, widget.depth),
                blurRadius: widget.spread,
              ),
              // White outer shadow
              BoxShadow(
                color: Colors.white.withOpacity(0.8),
                offset: Offset(-widget.depth, -widget.depth),
                blurRadius: widget.spread,
              ),
            ],
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
