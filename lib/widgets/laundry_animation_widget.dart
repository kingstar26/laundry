import 'package:flutter/material.dart';

class LaundryAnimationWidget extends StatefulWidget {
  final double size;
  final Color primaryColor;

  const LaundryAnimationWidget({
    super.key,
    this.size = 120,
    this.primaryColor = Colors.blue,
  });

  @override
  State<LaundryAnimationWidget> createState() => _LaundryAnimationWidgetState();
}

class _LaundryAnimationWidgetState extends State<LaundryAnimationWidget>
    with TickerProviderStateMixin {
  late AnimationController _rotationController;
  late AnimationController _pulseController;
  late AnimationController _floatController;

  @override
  void initState() {
    super.initState();
    
    // Main rotation
    _rotationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();

    // Pulsing ripple effect
    _pulseController = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    )..repeat();

    // Floating motion
    _floatController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _pulseController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Pulsing ripple circles
          AnimatedBuilder(
            animation: _pulseController,
            builder: (context, child) {
              return Stack(
                alignment: Alignment.center,
                children: [
                  // First ripple
                  Container(
                    width: widget.size * (0.5 + _pulseController.value * 0.4),
                    height: widget.size * (0.5 + _pulseController.value * 0.4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: widget.primaryColor.withAlpha(
                          (255 * (1 - _pulseController.value)).toInt(),
                        ),
                        width: 2,
                      ),
                    ),
                  ),
                  // Second ripple
                  Container(
                    width: widget.size * (0.3 + _pulseController.value * 0.5),
                    height: widget.size * (0.3 + _pulseController.value * 0.5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: widget.primaryColor.withAlpha(
                          (255 * (1 - _pulseController.value * 0.7)).toInt(),
                        ),
                        width: 1.5,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),

          // Main circular background
          Container(
            width: widget.size * 0.6,
            height: widget.size * 0.6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  widget.primaryColor.withAlpha(200),
                  widget.primaryColor.withAlpha(150),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: widget.primaryColor.withAlpha(100),
                  blurRadius: 12,
                  spreadRadius: 2,
                ),
              ],
            ),
          ),

          // Rotating icon/symbol
          AnimatedBuilder(
            animation: _rotationController,
            builder: (context, child) {
              return Transform.rotate(
                angle: _rotationController.value * 2 * 3.14159,
                child: Icon(
                  Icons.local_laundry_service,
                  size: widget.size * 0.35,
                  color: Colors.white,
                ),
              );
            },
          ),

          // Floating droplets animation
          AnimatedBuilder(
            animation: _floatController,
            builder: (context, child) {
              return Positioned(
                top: widget.size * 0.1 + (_floatController.value * 8),
                left: widget.size * 0.15,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: widget.primaryColor,
                    shape: BoxShape.circle,
                  ),
                ),
              );
            },
          ),

          // Second floating droplet
          AnimatedBuilder(
            animation: _floatController,
            builder: (context, child) {
              return Positioned(
                top: widget.size * 0.15 - (_floatController.value * 6),
                right: widget.size * 0.2,
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: widget.primaryColor.withAlpha(180),
                    shape: BoxShape.circle,
                  ),
                ),
              );
            },
          ),

          // Third floating droplet
          AnimatedBuilder(
            animation: _floatController,
            builder: (context, child) {
              return Positioned(
                bottom: widget.size * 0.15 + (_floatController.value * 7),
                left: widget.size * 0.2,
                child: Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: widget.primaryColor.withAlpha(150),
                    shape: BoxShape.circle,
                  ),
                ),
              );
            },
          ),

          // Rotating arc/outer ring
          AnimatedBuilder(
            animation: _rotationController,
            builder: (context, child) {
              return Transform.rotate(
                angle: -_rotationController.value * 2 * 3.14159,
                child: CustomPaint(
                  size: Size(widget.size * 0.75, widget.size * 0.75),
                  painter: _ArcPainter(widget.primaryColor),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  final Color color;

  _ArcPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: size.width / 2,
    );

    // Draw rotating arcs
    canvas.drawArc(rect, 0, 1.5, false, paint);
    canvas.drawArc(rect, 3.14159 * 0.7, 1.2, false, paint);
  }

  @override
  bool shouldRepaint(_ArcPainter oldDelegate) => false;
}


