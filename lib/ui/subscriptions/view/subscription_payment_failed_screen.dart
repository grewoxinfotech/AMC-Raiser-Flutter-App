import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:raiser_amc/core/utils/custom_button.dart';
import 'package:sizer/sizer.dart';

class SubscriptionPaymentFailedScreen extends StatefulWidget {
  final String planName;
  final String billingCycle;
  final num? amount;
  final String errorMessage;
  final VoidCallback? onRetry;

  const SubscriptionPaymentFailedScreen({
    super.key,
    required this.planName,
    required this.billingCycle,
    this.amount,
    required this.errorMessage,
    this.onRetry,
  });

  @override
  State<SubscriptionPaymentFailedScreen> createState() =>
      _SubscriptionPaymentFailedScreenState();
}

class _SubscriptionPaymentFailedScreenState
    extends State<SubscriptionPaymentFailedScreen>
    with TickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final AnimationController _cardController;
  late final Animation<double> _cardScale;
  late final Animation<double> _cardFade;
  late final List<_FloatingDot> _dots;

  @override
  void initState() {
    super.initState();
    _dots = _generateDots();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();

    _cardController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );
    _cardScale = CurvedAnimation(
      parent: _cardController,
      curve: Curves.easeOutBack,
    );
    _cardFade = CurvedAnimation(
      parent: _cardController,
      curve: Curves.easeOut,
    );
    _cardController.forward();
  }

  List<_FloatingDot> _generateDots() {
    final rng = Random(24);
    const palette = [
      Color(0xFFEF4444),
      Color(0xFFF97316),
      Color(0xFFF59E0B),
      Color(0xFFDC2626),
    ];
    return List.generate(18, (index) {
      return _FloatingDot(
        x: 0.08 + rng.nextDouble() * 0.84,
        y: 0.08 + rng.nextDouble() * 0.82,
        radius: 2.5 + rng.nextDouble() * 3.5,
        phase: rng.nextDouble(),
        driftY: 12.0 + rng.nextDouble() * 18.0,
        color: palette[index % palette.length],
      );
    });
  }

  String _formatAmount(num value) {
    final bool isWhole = value == value.truncateToDouble();
    final String intPart = value.truncate().toString();
    final String formattedInt = intPart.length <= 3
        ? intPart
        : '${intPart.substring(0, intPart.length - 3).replaceAllMapped(RegExp(r'(\d)(?=(\d{2})+$)'), (m) => '${m[1]},')},${intPart.substring(intPart.length - 3)}';
    if (isWhole) return '₹$formattedInt';
    final String decimals = value.toStringAsFixed(2).split('.').last;
    return '₹$formattedInt.$decimals';
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _cardController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Soft gradient backdrop
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.danger.withValues(alpha: 0.09),
                    AppColors.background,
                    AppColors.warning.withValues(alpha: 0.06),
                  ],
                ),
              ),
            ),
          ),

          // Floating subtle particles
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _pulseController,
                builder: (context, _) {
                  return CustomPaint(
                    painter: _FailedBackdropPainter(
                      progress: _pulseController.value,
                      dots: _dots,
                    ),
                  );
                },
              ),
            ),
          ),

          // Foreground card
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 3.h),
                child: FadeTransition(
                  opacity: _cardFade,
                  child: ScaleTransition(
                    scale: _cardScale,
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: 5.5.w,
                        vertical: 3.5.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha: 0.97),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: AppColors.danger.withValues(alpha: 0.16),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.danger.withValues(alpha: 0.12),
                            blurRadius: 28,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Pulsing Error Badge
                          AnimatedBuilder(
                            animation: _pulseController,
                            builder: (context, child) {
                              final double ringScale =
                                  1.0 + (_pulseController.value * 0.35);
                              final double ringAlpha =
                                  (1.0 - _pulseController.value) * 0.30;
                              return Stack(
                                alignment: Alignment.center,
                                children: [
                                  Transform.scale(
                                    scale: ringScale,
                                    child: Container(
                                      height: 21.w,
                                      width: 21.w,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: AppColors.danger.withValues(
                                          alpha: ringAlpha,
                                        ),
                                      ),
                                    ),
                                  ),
                                  child!,
                                ],
                              );
                            },
                            child: Container(
                              height: 20.w,
                              width: 20.w,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFFEF4444),
                                    Color(0xFFDC2626),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.danger.withValues(
                                      alpha: 0.35,
                                    ),
                                    blurRadius: 20,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: Icon(
                                Icons.close_rounded,
                                color: AppColors.white,
                                size: 34.sp,
                              ),
                            ),
                          ),

                          SizedBox(height: 2.2.h),

                          Text(
                            'Payment Failed',
                            style: TextStyle(
                              fontSize: 21.sp,
                              fontFamily: AppFonts.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),

                          SizedBox(height: 0.8.h),

                          Text(
                            widget.errorMessage.trim().isNotEmpty
                                ? widget.errorMessage
                                : 'Your payment could not be completed. No amount was deducted.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12.5.sp,
                              fontFamily: AppFonts.regular,
                              color: AppColors.textSecondary,
                              height: 1.45,
                            ),
                          ),

                          SizedBox(height: 2.5.h),

                          // Plan Summary Box
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(4.w),
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.borderLight),
                            ),
                            child: Column(
                              children: [
                                _detailRow('Plan', widget.planName),
                                SizedBox(height: 1.1.h),
                                _detailRow(
                                  'Billing Cycle',
                                  widget.billingCycle,
                                ),
                                if (widget.amount != null) ...[
                                  SizedBox(height: 1.1.h),
                                  _detailRow(
                                    'Amount',
                                    _formatAmount(widget.amount!),
                                    valueColor: AppColors.danger,
                                  ),
                                ],
                                SizedBox(height: 1.1.h),
                                _detailRow(
                                  'Status',
                                  'Failed',
                                  valueColor: AppColors.danger,
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: 2.8.h),

                          if (widget.onRetry != null) ...[
                            CustomButton(
                              text: 'Retry Payment',
                              height: 5.6.h,
                              fontSize: 14.5.sp,
                              icon: Icons.refresh_rounded,
                              iconAtStart: true,
                              onPressed: () {
                                Get.back();
                                widget.onRetry?.call();
                              },
                            ),
                            SizedBox(height: 1.4.h),
                          ],

                          CustomButton(
                            text: 'Back to Subscriptions',
                            height: 5.4.h,
                            fontSize: 14.sp,
                            isOutlined: true,
                            onPressed: () {
                              Get.back();
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value, {Color? valueColor}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12.sp,
            fontFamily: AppFonts.medium,
            color: AppColors.textSecondary,
          ),
        ),
        SizedBox(width: 3.w),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.5.sp,
              fontFamily: AppFonts.bold,
              color: valueColor ?? AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

class _FloatingDot {
  final double x;
  final double y;
  final double radius;
  final double phase;
  final double driftY;
  final Color color;

  const _FloatingDot({
    required this.x,
    required this.y,
    required this.radius,
    required this.phase,
    required this.driftY,
    required this.color,
  });
}

class _FailedBackdropPainter extends CustomPainter {
  final double progress;
  final List<_FloatingDot> dots;

  _FailedBackdropPainter({required this.progress, required this.dots});

  @override
  void paint(Canvas canvas, Size size) {
    for (final dot in dots) {
      final double t = (progress + dot.phase) % 1.0;
      final double wave = sin(t * 2 * pi);
      final double cx = dot.x * size.width + wave * 6.0;
      final double cy = dot.y * size.height + cos(t * 2 * pi) * dot.driftY;
      final double alpha = 0.14 + 0.16 * (0.5 + 0.5 * wave);

      final paint = Paint()
        ..color = dot.color.withValues(alpha: alpha)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(cx, cy), dot.radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _FailedBackdropPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
