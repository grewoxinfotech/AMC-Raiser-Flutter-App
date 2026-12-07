import 'package:flutter/material.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:sizer/sizer.dart';

class ComplaintsCardWidget extends StatelessWidget {
  final String ticketNo;
  final String priority;
  final String status;
  final String issueDescription;

  final String organizationName;
  final String clientName;
  final String clientPhone;

  final String equipmentName;
  final String brand;
  final String modelAndSerial;

  final String createdDate;

  final VoidCallback? onCallTap;
  final VoidCallback? onCompleteTap;
  final VoidCallback? onViewTap;
  final VoidCallback? onEditTap;
  final VoidCallback? onDeleteTap;

  const ComplaintsCardWidget({
    super.key,
    required this.ticketNo,
    required this.priority,
    required this.status,
    required this.issueDescription,
    required this.organizationName,
    required this.clientName,
    required this.clientPhone,
    required this.equipmentName,
    required this.brand,
    required this.modelAndSerial,
    required this.createdDate,
    this.onCallTap,
    this.onCompleteTap,
    this.onViewTap,
    this.onEditTap,
    this.onDeleteTap,
  });


  Color _getPriorityColor() {
    switch (priority.toLowerCase()) {
      case 'high':
      case 'critical':
        return AppColors.danger;
      case 'medium':
        return AppColors.warning;
      case 'low':
        return AppColors.info;
      default:
        return AppColors.primary;
    }
  }


  Color _getPriorityBgColor() {
    switch (priority.toLowerCase()) {
      case 'high':
      case 'critical':
        return AppColors.dangerSurface;
      case 'medium':
        return AppColors.warningSurface;
      case 'low':
        return AppColors.infoSurface;
      default:
        return AppColors.primarySurface;
    }
  }


  Color _getStatusColor() {
    switch (status.toLowerCase()) {
      case 'resolved':
      case 'completed':
        return AppColors.success;
      case 'open':
      case 'active':
        return AppColors.primary;
      case 'inactive':
        return AppColors.warning;
      case 'blocked':
        return AppColors.danger;
      default:
        return AppColors.primary;
    }
  }


  Color _getStatusBgColor() {
    switch (status.toLowerCase()) {
      case 'resolved':
      case 'completed':
        return AppColors.successSurface;
      case 'open':
      case 'active':
        return AppColors.primarySurface;
      case 'inactive':
        return AppColors.warningSurface;
      case 'blocked':
        return AppColors.dangerSurface;
      default:
        return AppColors.primarySurface;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isOpen = status.toLowerCase() == 'open';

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
                    Text(
                      ticketNo,
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontFamily: AppFonts.bold,
                        color: AppColors.primary,
                        letterSpacing: 0.2,
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 2.6.w,
                        vertical: 0.4.h,
                      ),
                      decoration: BoxDecoration(
                        color: _getPriorityBgColor(),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        priority,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontFamily: AppFonts.semiBold,
                          color: _getPriorityColor(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 2.w),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 2.8.w,
                  vertical: 0.45.h,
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

          SizedBox(height: 1.2.h),

          // 2. ISSUE DESCRIPTION
          Text(
            issueDescription,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 15.sp,
              height: 1.3,
              fontFamily: AppFonts.medium,
              color: AppColors.textPrimary,
            ),
          ),

          SizedBox(height: 1.5.h),


          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: 3.4.w,
              vertical: 1.4.h,
            ),
            decoration: BoxDecoration(
              color: AppColors.surfaceSecondary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Organization Name
                Text(
                  organizationName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontFamily: AppFonts.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 0.6.h),

                // Client Name & Phone Row
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        clientName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontFamily: AppFonts.regular,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    if (clientPhone.isNotEmpty) ...[
                      SizedBox(width: 2.w),
                      InkWell(
                        onTap: onCallTap,
                        borderRadius: BorderRadius.circular(6),
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 1.w,
                            vertical: 0.2.h,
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
                                clientPhone,
                                style: TextStyle(
                                  fontSize: 15.sp,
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
                  padding: EdgeInsets.symmetric(vertical: 1.1.h),
                  child: Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.border,
                  ),
                ),


                Text(
                  equipmentName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontFamily: AppFonts.medium,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 0.8.h),

                // Brand Badge + Model & Serial Number
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 2.w,
                  runSpacing: 0.6.h,
                  children: [
                    if (brand.isNotEmpty)
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 2.4.w,
                          vertical: 0.35.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: AppColors.border,
                            width: 1,
                          ),
                        ),
                        child: Text(
                          brand,
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontFamily: AppFonts.semiBold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    Text(
                      modelAndSerial,
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontFamily: AppFonts.regular,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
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
            children: [
              Expanded(
                child: Text(
                  createdDate,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontFamily: AppFonts.regular,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),


              if (isOpen && onCompleteTap != null) ...[
                _actionIconButton(
                  icon: Icons.check_circle_outline_rounded,
                  iconColor: AppColors.white,
                  bgColor: AppColors.success,
                  onTap: onCompleteTap,
                ),
                SizedBox(width: 1.8.w),
              ],
              _actionIconButton(
                icon: Icons.visibility_outlined,
                iconColor: AppColors.white,
                bgColor: AppColors.primary,
                onTap: onViewTap,
              ),
              SizedBox(width: 1.8.w),
              _actionIconButton(
                icon: Icons.edit_square,
                iconColor: AppColors.white,
                bgColor: AppColors.primary,
                onTap: onEditTap,
              ),
              SizedBox(width: 1.8.w),
              _actionIconButton(
                icon: Icons.delete_outline_rounded,
                iconColor: AppColors.white,
                bgColor: AppColors.danger,
                onTap: onDeleteTap,
              ),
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
        height: 9.w,
        width: 9.w,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          size: 18.sp,
          color: iconColor,
        ),
      ),
    );
  }
}