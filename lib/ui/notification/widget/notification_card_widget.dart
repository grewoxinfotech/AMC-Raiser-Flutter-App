import 'package:flutter/material.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:sizer/sizer.dart';

class NotificationCardWidget extends StatelessWidget {
  final String title;
  final String prefixText;
  final String highlightText;
  final String suffixText;
  final String timeAgo;
  final String type;
  final bool isUnread;
  final VoidCallback? onTap;

  const NotificationCardWidget({
    super.key,
    required this.title,
    required this.prefixText,
    required this.highlightText,
    required this.suffixText,
    required this.timeAgo,
    required this.type,
    this.isUnread = true,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool isPayment = type == 'payment';

    final Color iconColor = isPayment
        ? AppColors.success
        : AppColors.warning;

    final Color iconBgColor = isPayment
        ? AppColors.success.withValues(alpha: 0.12)
        : AppColors.warning.withValues(alpha: 0.12);

    final IconData iconData = isPayment
        ? Icons.account_balance_wallet_rounded
        : Icons.report_problem_rounded;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(3.8.w),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isUnread
                ? AppColors.primary.withValues(alpha: 0.13)
                : AppColors.border.withValues(alpha: 0.7),
            width: 1,
          ),
          boxShadow: [
            // Bottom elevated shadow
            BoxShadow(
              color: AppColors.textPrimary.withValues(alpha: 0.09),
              blurRadius: 18,
              spreadRadius: 1,
              offset: const Offset(0, 7),
            ),

            // Soft top highlight
            BoxShadow(
              color: Colors.white.withValues(alpha: 0.95),
              blurRadius: 8,
              offset: const Offset(-3, -3),
            ),

            // Inner depth effect
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.025),
              blurRadius: 5,
              offset: const Offset(2, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 3D Icon Container
            Container(
              height: 12.5.w,
              width: 12.5.w,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    iconBgColor.withValues(alpha: 0.75),
                    iconBgColor,
                    iconColor.withValues(alpha: 0.08),
                  ],
                ),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: iconColor.withValues(alpha: 0.12)),
                boxShadow: [
                  BoxShadow(
                    color: iconColor.withValues(alpha: 0.12),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                  const BoxShadow(
                    color: Colors.white,
                    blurRadius: 4,
                    offset: Offset(-2, -2),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Icon(iconData, color: iconColor, size: 19.sp),
            ),

            SizedBox(width: 3.5.w),

            // Notification Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title + Time
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14.5.sp,
                            fontFamily: AppFonts.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),

                      SizedBox(width: 2.w),

                      Text(
                        timeAgo,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontFamily: AppFonts.medium,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 1.h),

                  // Description
                  RichText(
                    text: TextSpan(
                      style: TextStyle(
                        fontSize: 12.5.sp,
                        fontFamily: AppFonts.regular,
                        color: AppColors.textSecondary,
                        height: 1.5,
                      ),
                      children: [
                        TextSpan(text: prefixText),
                        TextSpan(
                          text: highlightText,
                          style: TextStyle(
                            fontSize: 12.8.sp,
                            fontFamily: AppFonts.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        TextSpan(text: suffixText),
                      ],
                    ),
                  ),

                  if (isUnread) ...[
                    SizedBox(height: 1.2.h),
                    Row(
                      children: [
                        Container(
                          height: 2.w,
                          width: 2.w,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                        ),
                        SizedBox(width: 1.5.w),
                        Text(
                          'NEW NOTIFICATION',
                          style: TextStyle(
                            fontSize: 13.sp,
                            fontFamily: AppFonts.semiBold,
                            color: AppColors.primary,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            SizedBox(width: 1.w),

            // Right Arrow
            Padding(
              padding: EdgeInsets.only(top: 0.5.h),
              child: Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16.sp,
                color: AppColors.textSecondary.withValues(alpha: 0.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
