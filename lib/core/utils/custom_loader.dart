
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:sizer/sizer.dart';

class CustomLoader extends StatefulWidget {
  final double? size;
  final IconData? icon;

  const CustomLoader({
    super.key,
    this.size,
    this.icon,
  });

  static bool _isDialogOpen = false;

  static void show({IconData? icon, double? size}) {
    if (_isDialogOpen || Get.overlayContext == null) return;
    _isDialogOpen = true;
    Get.dialog(
      PopScope(
        canPop: false,
        child: Container(
          color: Colors.black.withValues(alpha: 0.20),
          child: Center(
            child: CustomLoader(
              size: size ?? 85,
              icon: icon,
            ),
          ),
        ),
      ),
      barrierDismissible: false,
      barrierColor: Colors.transparent,
    );
  }

  static void hide() {
    if (!_isDialogOpen) return;
    _isDialogOpen = false;
    final context = Get.overlayContext;
    if (context != null && (Get.isDialogOpen ?? false)) {
      Navigator.of(context, rootNavigator: true).pop();
    }
  }

  @override
  State<CustomLoader> createState() => _CustomLoaderState();
}

class _CustomLoaderState extends State<CustomLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double loaderSize = widget.size ?? 18.w;
    final double outerRingSize = loaderSize * 0.88;
    final double innerIconBgSize = loaderSize * 0.58;

    return Center(
      child: SizedBox(
        height: loaderSize,
        width: loaderSize,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Outer elevated circular background
            Container(
              height: loaderSize,
              width: loaderSize,
              decoration: BoxDecoration(
                color: AppColors.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.border.withOpacity(0.55),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.10),
                    blurRadius: 22,
                    spreadRadius: 2,
                    offset: const Offset(0, 5),
                  ),
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
            ),

            // Animated gradient circular ring
            AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return Transform.rotate(
                  angle: _controller.value * 2 * math.pi,
                  child: child,
                );
              },
              child: SizedBox(
                height: outerRingSize,
                width: outerRingSize,
                child: CustomPaint(
                  painter: GradientCircularPainter(
                    gradientColors: [
                      AppColors.primary,
                      AppColors.primaryDark,
                      AppColors.primary.withOpacity(0.55),
                      AppColors.primary.withOpacity(0.08),
                    ],
                    strokeWidth: 4.0,
                  ),
                ),
              ),
            ),

            // Center icon background
            Container(
              height: innerIconBgSize,
              width: innerIconBgSize,
              decoration: BoxDecoration(
                color: AppColors.primarySurface,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                widget.icon ?? Icons.engineering_rounded,
                color: AppColors.primary,
                size: innerIconBgSize * 0.52,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GradientCircularPainter extends CustomPainter {
  final List<Color> gradientColors;
  final double strokeWidth;

  GradientCircularPainter({
    required this.gradientColors,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;

    final Paint paint = Paint()
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        colors: gradientColors,
        startAngle: 0,
        endAngle: math.pi * 2,
      ).createShader(rect);

    final double inset = strokeWidth / 2;

    final Rect arcRect = Rect.fromLTWH(
      inset,
      inset,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );

    canvas.drawArc(
      arcRect,
      0,
      math.pi * 1.7,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant GradientCircularPainter oldDelegate) {
    return oldDelegate.gradientColors != gradientColors ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}
