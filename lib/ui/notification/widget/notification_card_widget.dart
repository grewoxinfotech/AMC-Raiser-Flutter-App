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

  _NotificationStyle _resolveStyle(String rawType) {
    switch (rawType.trim().toLowerCase()) {
      case 'payment':
        return const _NotificationStyle(
          accent: AppColors.white,
          surface: AppColors.success,
          icon: Icons.account_balance_wallet_rounded,
          label: 'Payment',
        );
      case 'complaint':
        return const _NotificationStyle(
          accent: AppColors.white,
          surface: AppColors.warning,
          icon: Icons.report_problem_rounded,
          label: 'Complaint',
        );
      case 'service_visit':
      case 'service-visit':
        return const _NotificationStyle(
          accent: AppColors.white,
          surface: AppColors.info,
          icon: Icons.engineering_rounded,
          label: 'Service Visit',
        );
      case 'amc':
        return const _NotificationStyle(
          accent: AppColors.white,
          surface: AppColors.primary,
          icon: Icons.verified_user_rounded,
          label: 'AMC Contract',
        );
      case 'invoice':
        return const _NotificationStyle(
          accent: AppColors.white,
          surface: AppColors.secondary,
          icon: Icons.receipt_long_rounded,
          label: 'Invoice',
        );
      case 'subscription':
        return const _NotificationStyle(
          accent: AppColors.white,
          surface: AppColors.primaryDark,
          icon: Icons.workspace_premium_rounded,
          label: 'Subscription',
        );
      default:
        return const _NotificationStyle(
          accent: AppColors.white,
          surface: AppColors.primary,
          icon: Icons.notifications_active_rounded,
          label: 'Update',
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final _NotificationStyle style = _resolveStyle(type);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          width: double.infinity,
          padding: EdgeInsets.all(3.6.w),
          decoration: BoxDecoration(
            color: isUnread
                ? AppColors.primarySurface
                : AppColors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isUnread
                  ? AppColors.primary
                  : AppColors.border,
              width: isUnread ? 1.2 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.textPrimary.withValues(
                  alpha: isUnread ? 0.06 : 0.035,
                ),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Clean Tinted Icon Badge with Unread Dot
              Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    height: 11.8.w,
                    width: 11.8.w,
                    decoration: BoxDecoration(
                      color: style.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: style.accent.withValues(alpha: 0.22),
                        width: 1,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Icon(style.icon, color: style.accent, size: 18.sp),
                  ),
                  if (isUnread)
                    Positioned(
                      top: -2,
                      right: -2,
                      child: Container(
                        height: 2.6.w,
                        width: 2.6.w,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.white, width: 1.6),
                        ),
                      ),
                    ),
                ],
              ),

              SizedBox(width: 3.4.w),

              // Notification Content
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title + Time
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 15.sp,
                              fontFamily: AppFonts.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        if (timeAgo.trim().isNotEmpty) ...[
                          SizedBox(width: 2.w),
                          Text(
                            timeAgo,
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontFamily: AppFonts.medium,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ],
                    ),

                    SizedBox(height: 0.7.h),

                    // Description
                    RichText(
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      text: TextSpan(
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontFamily: AppFonts.regular,
                          color: AppColors.textSecondary,
                          height: 1.45,
                        ),
                        children: [
                          TextSpan(text: prefixText),
                          TextSpan(
                            text: highlightText,
                            style: TextStyle(
                              fontSize: 15.sp,
                              fontFamily: AppFonts.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          TextSpan(text: suffixText),
                        ],
                      ),
                    ),

                    SizedBox(height: 1.1.h),

                    // Category Chip + New Pill + Subtle Arrow
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 2.4.w,
                            vertical: 0.45.h,
                          ),
                          decoration: BoxDecoration(
                            color: style.surface,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            style.label,
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontFamily: AppFonts.semiBold,
                              color: style.accent,
                            ),
                          ),
                        ),
                        if (isUnread) ...[
                          SizedBox(width: 2.w),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 2.2.w,
                              vertical: 0.45.h,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'NEW',
                              style: TextStyle(
                                fontSize: 13.sp,
                                fontFamily: AppFonts.bold,
                                color: AppColors.white,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                        const Spacer(),
                        Container(
                          height: 6.5.w,
                          width: 6.5.w,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 16.sp,
                            color: AppColors.white,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationStyle {
  final Color accent;
  final Color surface;
  final IconData icon;
  final String label;

  const _NotificationStyle({
    required this.accent,
    required this.surface,
    required this.icon,
    required this.label,
  });
}
