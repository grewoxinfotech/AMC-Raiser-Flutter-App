import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:raiser_amc/core/utils/custom_button.dart';
import 'package:sizer/sizer.dart';

class SubscriptionThankYouScreen extends StatefulWidget {
  final String planName;
  final String billingCycle;
  final num amount;
  final String? paymentId;
  final String? startDate;
  final String? endDate;

  const SubscriptionThankYouScreen({
    super.key,
    required this.planName,
    required this.billingCycle,
    required this.amount,
    this.paymentId,
    this.startDate,
    this.endDate,
  });

  @override
  State<SubscriptionThankYouScreen> createState() =>
      _SubscriptionThankYouScreenState();
}

class _SubscriptionThankYouScreenState extends State<SubscriptionThankYouScreen>
    with TickerProviderStateMixin {
  late final AnimationController _fireworksController;
  late final AnimationController _cardController;
  late final Animation<double> _cardScale;
  late final Animation<double> _cardFade;
  late final List<_FireworkBurst> _bursts;

  @override
  void initState() {
    super.initState();
    _bursts = _generateBursts();

    _fireworksController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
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

  List<_FireworkBurst> _generateBursts() {
    final rng = Random(42);
    const palette = [
      Color(0xFF2563EB),
      Color(0xFF10B981),
      Color(0xFFF59E0B),
      Color(0xFFEF4444),
      Color(0xFF8B5CF6),
      Color(0xFFEC4899),
      Color(0xFF06B6D4),
    ];

    return List.generate(9, (index) {
      final center = Offset(
        0.12 + rng.nextDouble() * 0.76,
        0.08 + rng.nextDouble() * 0.50,
      );
      final phaseOffset = (index * 0.14) % 1.0;
      final particleCount = 22 + rng.nextInt(10);
      final particles = List.generate(particleCount, (p) {
        final angle = (2 * pi * p / particleCount) + rng.nextDouble() * 0.18;
        final speed = 48.0 + rng.nextDouble() * 75.0;
        final color = palette[(index + p) % palette.length];
        final radius = 2.0 + rng.nextDouble() * 2.4;
        return _FireworkParticle(
          angle: angle,
          speed: speed,
          color: color,
          radius: radius,
        );
      });
      return _FireworkBurst(
        normalizedCenter: center,
        phaseOffset: phaseOffset,
        particles: particles,
      );
    });
  }

  String _formatDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '-';
    final dt = DateTime.tryParse(raw.trim());
    if (dt == null) return raw;
    return DateFormat('dd MMM yyyy').format(dt.toLocal());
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
    _fireworksController.dispose();
    _cardController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Background soft radial glow
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppColors.primary.withValues(alpha: 0.08),
                    AppColors.background,
                    AppColors.success.withValues(alpha: 0.05),
                  ],
                ),
              ),
            ),
          ),

          // Full-screen animated fireworks / crackers canvas
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _fireworksController,
                builder: (context, _) {
                  return CustomPaint(
                    painter: _FireworksPainter(
                      progress: _fireworksController.value,
                      bursts: _bursts,
                    ),
                  );
                },
              ),
            ),
          ),

          // Foreground celebration card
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
                        color: AppColors.white.withValues(alpha: 0.96),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: AppColors.primary.withValues(alpha: 0.14),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.12),
                            blurRadius: 28,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Animated Check Badge
                          Container(
                            height: 20.w,
                            width: 20.w,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                colors: [Color(0xFF10B981), Color(0xFF059669)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.success.withValues(
                                    alpha: 0.35,
                                  ),
                                  blurRadius: 20,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.check_rounded,
                              color: AppColors.white,
                              size: 34.sp,
                            ),
                          ),

                          SizedBox(height: 2.2.h),

                          Text(
                            'Thank You!',
                            style: TextStyle(
                              fontSize: 22.sp,
                              fontFamily: AppFonts.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),

                          SizedBox(height: 0.8.h),

                          Text(
                            'Your subscription has been activated successfully.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontFamily: AppFonts.regular,
                              color: AppColors.textSecondary,
                              height: 1.4,
                            ),
                          ),

                          SizedBox(height: 2.6.h),

                          // Plan Summary Card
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
                                SizedBox(height: 1.1.h),
                                _detailRow(
                                  'Amount Paid',
                                  _formatAmount(widget.amount),
                                  valueColor: AppColors.primary,
                                ),
                                if (widget.startDate != null &&
                                    widget.startDate!.isNotEmpty) ...[
                                  SizedBox(height: 1.1.h),
                                  _detailRow(
                                    'Start Date',
                                    _formatDate(widget.startDate),
                                  ),
                                ],
                                if (widget.endDate != null &&
                                    widget.endDate!.isNotEmpty) ...[
                                  SizedBox(height: 1.1.h),
                                  _detailRow(
                                    'Valid Till',
                                    _formatDate(widget.endDate),
                                  ),
                                ],
                                if (widget.paymentId != null &&
                                    widget.paymentId!.isNotEmpty) ...[
                                  SizedBox(height: 1.1.h),
                                  _detailRow(
                                    'Payment ID',
                                    widget.paymentId!,
                                  ),
                                ],
                              ],
                            ),
                          ),

                          SizedBox(height: 3.h),

                          CustomButton(
                            text: 'Back to Subscriptions',
                            height: 5.8.h,
                            fontSize: 14.5.sp,
                            showArrow: true,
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

class _FireworkParticle {
  final double angle;
  final double speed;
  final Color color;
  final double radius;

  const _FireworkParticle({
    required this.angle,
    required this.speed,
    required this.color,
    required this.radius,
  });
}

class _FireworkBurst {
  final Offset normalizedCenter;
  final double phaseOffset;
  final List<_FireworkParticle> particles;

  const _FireworkBurst({
    required this.normalizedCenter,
    required this.phaseOffset,
    required this.particles,
  });
}

class _FireworksPainter extends CustomPainter {
  final double progress;
  final List<_FireworkBurst> bursts;

  _FireworksPainter({required this.progress, required this.bursts});

  @override
  void paint(Canvas canvas, Size size) {
    for (final burst in bursts) {
      final double t = (progress + burst.phaseOffset) % 1.0;
      final Offset origin = Offset(
        burst.normalizedCenter.dx * size.width,
        burst.normalizedCenter.dy * size.height,
      );

      // Launch trail before burst (t < 0.22)
      if (t < 0.22) {
        final double launchProgress = t / 0.22;
        final double startY = origin.dy + 130 * (1 - launchProgress);
        final trailPaint = Paint()
          ..color = burst.particles.first.color.withValues(alpha: 0.7)
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(
          Offset(origin.dx, startY + 18),
          Offset(origin.dx, startY),
          trailPaint,
        );
        continue;
      }

      // Explosion & gravity fade (0.22 <= t <= 1.0)
      final double explodeT = ((t - 0.22) / 0.78).clamp(0.0, 1.0);
      final double easeOut = 1 - pow(1 - explodeT, 2.5).toDouble();
      final double alpha = (1.0 - explodeT).clamp(0.0, 1.0);
      final double gravityY = 38.0 * explodeT * explodeT;

      for (final p in burst.particles) {
        final double dist = p.speed * easeOut;
        final double dx = origin.dx + cos(p.angle) * dist;
        final double dy = origin.dy + sin(p.angle) * dist + gravityY;

        // Spark tail
        final double tailDist = (p.speed * (easeOut - 0.14)).clamp(0.0, dist);
        final double tailX = origin.dx + cos(p.angle) * tailDist;
        final double tailY =
            origin.dy + sin(p.angle) * tailDist + gravityY * 0.75;

        final tailPaint = Paint()
          ..color = p.color.withValues(alpha: alpha * 0.55)
          ..strokeWidth = p.radius * 0.75
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(Offset(tailX, tailY), Offset(dx, dy), tailPaint);

        // Glowing spark head
        final headPaint = Paint()
          ..color = p.color.withValues(alpha: alpha)
          ..style = PaintingStyle.fill;
        canvas.drawCircle(
          Offset(dx, dy),
          p.radius * (0.5 + 0.5 * alpha),
          headPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _FireworksPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
