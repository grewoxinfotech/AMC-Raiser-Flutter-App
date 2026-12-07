import 'package:flutter/material.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:sizer/sizer.dart';

class QuotationsCardWidget extends StatelessWidget {
  final String quotationCode;
  final String subtitle;
  final String clientName;
  final String validUntil;
  final String amount;
  final String status;

  final VoidCallback? onConvertOrHistoryTap;
  final VoidCallback? onPrintTap;
  final VoidCallback? onDownloadTap;
  final VoidCallback? onEditTap;
  final VoidCallback? onDeleteTap;

  const QuotationsCardWidget({
    super.key,
    required this.quotationCode,
    required this.subtitle,
    required this.clientName,
    required this.validUntil,
    required this.amount,
    required this.status,
    this.onConvertOrHistoryTap,
    this.onPrintTap,
    this.onDownloadTap,
    this.onEditTap,
    this.onDeleteTap,
  });

  @override
  Widget build(BuildContext context) {
    final String currentStatus = status.toLowerCase();
    final bool isConverted = currentStatus == 'converted';

    Color badgeBgColor;
    Color badgeTextColor;

    switch (currentStatus) {
      case 'converted':
      case 'approved':
        badgeBgColor = AppColors.success.withValues(alpha: 0.12);
        badgeTextColor = AppColors.success;
        break;

      case 'rejected':
      case 'expired':
        badgeBgColor = AppColors.dangerSurface;
        badgeTextColor = AppColors.danger;
        break;

      case 'draft':
        badgeBgColor = Colors.grey.withValues(alpha: 0.12);
        badgeTextColor = AppColors.textSecondary;
        break;

      case 'sent':
      default:
        badgeBgColor = AppColors.secondarySurface;
        badgeTextColor = AppColors.secondary;
        break;
    }

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 1.6.h),
      padding: EdgeInsets.all(3.8.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.border.withValues(alpha: 0.85),
          width: 1,
        ),
        boxShadow: [
          // Top Highlight
          BoxShadow(
            color: AppColors.white.withValues(alpha: 0.95),
            blurRadius: 5,
            offset: const Offset(-2, -2),
          ),

          // Main 3D Shadow
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.07),
            blurRadius: 18,
            spreadRadius: 0,
            offset: const Offset(0, 7),
          ),

          // Soft Ambient Shadow
          BoxShadow(
            color: AppColors.black.withValues(alpha: 0.035),
            blurRadius: 5,
            spreadRadius: 0,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ================= HEADER =================
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      quotationCode,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontFamily: AppFonts.bold,
                        color: AppColors.primary,
                        letterSpacing: 0.2,
                      ),
                    ),

                    SizedBox(height: 0.4.h),

                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontFamily: AppFonts.regular,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(width: 2.w),

              Container(
                constraints: BoxConstraints(maxWidth: 29.w),
                padding: EdgeInsets.symmetric(
                  horizontal: 3.w,
                  vertical: 0.55.h,
                ),
                decoration: BoxDecoration(
                  color: badgeBgColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontFamily: AppFonts.bold,
                    color: badgeTextColor,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 1.8.h),

          // ================= CLIENT DETAILS =================
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 3.4.w, vertical: 1.5.h),
            decoration: BoxDecoration(
              color: AppColors.surfaceSecondary,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.border.withValues(alpha: 0.85),
                width: 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Client Name
                Row(
                  children: [
                    Icon(
                      Icons.person_outline_rounded,
                      size: 18.sp,
                      color: AppColors.primary,
                    ),

                    SizedBox(width: 2.w),

                    Expanded(
                      child: Text(
                        clientName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontFamily: AppFonts.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 1.2.h),

                Divider(height: 1, thickness: 0.8, color: AppColors.border),

                SizedBox(height: 1.2.h),

                // Valid Until
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Valid Until',
                      style: TextStyle(
                        fontSize: 14.sp,
                        fontFamily: AppFonts.regular,
                        color: AppColors.textSecondary,
                      ),
                    ),

                    Flexible(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 17.sp,
                            color: AppColors.primary,
                          ),

                          SizedBox(width: 1.5.w),

                          Flexible(
                            child: Text(
                              validUntil,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontFamily: AppFonts.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          SizedBox(height: 1.5.h),

          // ================= DIVIDER =================
          Container(height: 1, width: double.infinity, color: AppColors.border),

          SizedBox(height: 1.5.h),

          // ================= TOTAL AMOUNT =================
          Row(
            children: [
              Icon(
                Icons.currency_rupee_rounded,
                size: 17.sp,
                color: AppColors.primary,
              ),

              SizedBox(width: 1.w),

              Expanded(
                child: Text(
                  amount,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontFamily: AppFonts.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),

              Text(
                'Total Amount',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontFamily: AppFonts.medium,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),

          SizedBox(height: 1.5.h),

          // ================= ACTION BUTTONS =================
          Row(
            children: [
              Expanded(
                child: _actionIconButton(
                  icon: isConverted
                      ? Icons.history_rounded
                      : Icons.arrow_circle_right_outlined,
                  onTap: onConvertOrHistoryTap,
                  iconColor: AppColors.white,
                  bgColor: AppColors.primary,
                ),
              ),

              SizedBox(width: 2.w),

              Expanded(
                child: _actionIconButton(
                  icon: Icons.print_outlined,
                  onTap: onPrintTap,
                  iconColor: AppColors.white,
                  bgColor: AppColors.primary,
                ),
              ),

              SizedBox(width: 2.w),

              Expanded(
                child: _actionIconButton(
                  icon: Icons.download_rounded,
                  onTap: onDownloadTap,
                  iconColor: AppColors.white,
                  bgColor: AppColors.primary,
                ),
              ),

              if (onEditTap != null) ...[
                SizedBox(width: 2.w),
                Expanded(
                  child: _actionIconButton(
                    icon: Icons.edit_square,
                    onTap: onEditTap,
                    iconColor: AppColors.white,
                    bgColor: AppColors.primary,
                  ),
                ),
              ],

              if (!isConverted && onDeleteTap != null) ...[
                SizedBox(width: 2.w),

                Expanded(
                  child: _actionIconButton(
                    icon: Icons.delete_outline_rounded,
                    onTap: onDeleteTap,
                    iconColor: AppColors.white,
                    bgColor: AppColors.danger,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  // ================= REUSABLE ACTION BUTTON =================

  Widget _actionIconButton({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 9.w,
        width: 9.w,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 18.sp, color: iconColor),
      ),
    );
  }
}
