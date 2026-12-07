import 'package:flutter/material.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:sizer/sizer.dart';

class ServiceVisitsCardWidget extends StatelessWidget {
  final String visitId;
  final String visitType;
  final String status;
  final String contractNo;
  final String clientName;
  final String technicianName;
  final String technicianPhone;
  final String scheduledDate;
  final String completedDate;

  final VoidCallback? onCallTap;
  final VoidCallback? onViewTap;
  final VoidCallback? onEditTap;
  final VoidCallback? onCompleteTap;

  const ServiceVisitsCardWidget({
    super.key,
    required this.visitId,
    required this.visitType,
    required this.status,
    required this.contractNo,
    required this.clientName,
    required this.technicianName,
    required this.technicianPhone,
    required this.scheduledDate,
    this.completedDate = '',
    this.onCallTap,
    this.onViewTap,
    this.onEditTap,
    this.onCompleteTap,
  });

  Color _getStatusColor() {
    switch (status.toLowerCase()) {
      case 'completed':
        return AppColors.success;
      case 'scheduled':
        return AppColors.warning;
      case 'cancelled':
      case 'blocked':
        return AppColors.danger;
      default:
        return AppColors.info;
    }
  }

  Color _getStatusBgColor() {
    switch (status.toLowerCase()) {
      case 'completed':
        return AppColors.successSurface;
      case 'scheduled':
        return AppColors.warningSurface;
      case 'cancelled':
      case 'blocked':
        return AppColors.dangerSurface;
      default:
        return AppColors.infoSurface;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isCompleted = status.toLowerCase() == 'completed';

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 1.6.h),
      padding: EdgeInsets.all(3.8.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.border.withOpacity(0.85),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withOpacity(0.07),
            blurRadius: 18,
            spreadRadius: 0,
            offset: const Offset(0, 7),
          ),
          BoxShadow(
            color: AppColors.black.withOpacity(0.035),
            blurRadius: 5,
            spreadRadius: 0,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 2.w,
                  runSpacing: 0.6.h,
                  children: [
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 3.w,
                        vertical: 0.8.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.primary.withOpacity(0.25),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        visitId,
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontFamily: AppFonts.bold,
                          color: AppColors.white,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 2.8.w,
                        vertical: 0.45.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primarySurface,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        visitType,
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontFamily: AppFonts.semiBold,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 2.w),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 3.w,
                  vertical: 0.5.h,
                ),
                decoration: BoxDecoration(
                  color: _getStatusBgColor(),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontFamily: AppFonts.semiBold,
                    color: _getStatusColor(),
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 1.4.h),

          // 2. CONTRACT NO & CLIENT NAME ROW
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  contractNo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontFamily: AppFonts.bold,
                    color: AppColors.textPrimary,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
              SizedBox(width: 2.w),
              Flexible(
                child: Text(
                  clientName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontFamily: AppFonts.medium,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 1.5.h),


          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: 3.2.w,
              vertical: 1.3.h,
            ),
            decoration: BoxDecoration(
              color: AppColors.surfaceSecondary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Technician Row
                Row(
                  children: [
                    Icon(
                      Icons.manage_accounts_outlined,
                      size: 20.sp,
                      color: AppColors.primary,
                    ),
                    SizedBox(width: 2.w),
                    Expanded(
                      child: Text(
                        technicianName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontFamily: AppFonts.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    if (technicianPhone.isNotEmpty) ...[
                      SizedBox(width: 2.w),
                      InkWell(
                        onTap: onCallTap,
                        borderRadius: BorderRadius.circular(6),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 1.w,
                            vertical: 0.3.h,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.call_outlined,
                                size: 18.sp,
                                color: AppColors.primary,
                              ),
                              SizedBox(width: 1.w),
                              Text(
                                technicianPhone,
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontFamily: AppFonts.medium,
                                  color: AppColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),

                Padding(
                  padding: EdgeInsets.symmetric(vertical: 1.h),
                  child: Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.border,
                  ),
                ),

                // Scheduled Date Row
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 18.sp,
                      color: AppColors.primary,
                    ),
                    SizedBox(width: 2.w),
                    Expanded(
                      child: Text(
                        scheduledDate,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15.sp,
                          fontFamily: AppFonts.regular,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),


                if (isCompleted && completedDate.isNotEmpty) ...[
                  SizedBox(height: 1.h),
                  Row(
                    children: [
                      Icon(
                        Icons.check_circle_outline_rounded,
                        size: 18.sp,
                        color: AppColors.success,
                      ),
                      SizedBox(width: 2.w),
                      Expanded(
                        child: Text(
                          'Completed $completedDate',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontFamily: AppFonts.medium,
                            color: AppColors.success,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          SizedBox(height: 1.5.h),

          // DIVIDER
          Container(
            height: 1,
            width: double.infinity,
            color: AppColors.border,
          ),

          SizedBox(height: 1.3.h),


          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _actionIconButton(
                icon: Icons.visibility_outlined,
                iconColor: AppColors.white,
                bgColor: AppColors.primary,
                onTap: onViewTap,
              ),
              if (onEditTap != null) ...[
                SizedBox(width: 2.2.w),
                _actionIconButton(
                  icon: Icons.edit_square,
                  iconColor: AppColors.white,
                  bgColor: AppColors.primary,
                  onTap: onEditTap,
                ),
              ],
              // જો વિઝિટ હજુ Completed ન થઈ હોય (દા.ત. Scheduled), તો Complete બટન બતાવો
              if (!isCompleted && onCompleteTap != null) ...[
                SizedBox(width: 2.2.w),
                _actionIconButton(
                  icon: Icons.check_circle_outline_rounded,
                  iconColor: AppColors.white,
                  bgColor: AppColors.success,
                  onTap: onCompleteTap,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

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
        height: 9.5.w,
        width: 9.5.w,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          size: 18.5.sp,
          color: iconColor,
        ),
      ),
    );
  }
}