import 'package:flutter/material.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:sizer/sizer.dart';

class AmcContractCardWidget extends StatelessWidget {
  final String contractNo;
  final String contractType;
  final String status;
  final String title;
  final String brand;
  final String location;
  final String clientName;
  final String clientPhone;
  final String duration;
  final String frequency;
  final String price;
  final String paymentStatus;

  final VoidCallback? onCallTap;
  final VoidCallback? onViewTap;
  final VoidCallback? onEditTap;
  final VoidCallback? onDeleteTap;

  const AmcContractCardWidget({
    super.key,
    required this.contractNo,
    required this.contractType,
    required this.status,
    required this.title,
    required this.brand,
    required this.location,
    required this.clientName,
    required this.clientPhone,
    required this.duration,
    required this.frequency,
    required this.price,
    required this.paymentStatus,
    this.onCallTap,
    this.onViewTap,
    this.onEditTap,
    this.onDeleteTap,
  });

  Color _getStatusColor() {
    switch (status.toLowerCase()) {
      case 'active':
        return AppColors.success;
      case 'inactive':
        return AppColors.warning;
      case 'blocked':
        return AppColors.danger;
      default:
        return AppColors.info;
    }
  }

  Color _getStatusBgColor() {
    switch (status.toLowerCase()) {
      case 'active':
        return AppColors.successSurface;
      case 'inactive':
        return AppColors.warningSurface;
      case 'blocked':
        return AppColors.dangerSurface;
      default:
        return AppColors.infoSurface;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isPaid = paymentStatus.toLowerCase() == 'paid';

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
          // 1. TOP ROW: Contract ID + Status Badge (દરેક ટેક્સ્ટ પૂરો દેખાશે)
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
                      contractNo,
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontFamily: AppFonts.bold,
                        color: AppColors.textPrimary,
                        letterSpacing: 0.3,
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 2.5.w,
                        vertical: 0.4.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primarySurface,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        contractType,
                        style: TextStyle(
                          fontSize: 12.sp,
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
                  horizontal: 2.8.w,
                  vertical: 0.45.h,
                ),
                decoration: BoxDecoration(
                  color: _getStatusBgColor(),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      height: 6.5,
                      width: 6.5,
                      decoration: BoxDecoration(
                        color: _getStatusColor(),
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 1.5.w),
                    Text(
                      status,
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontFamily: AppFonts.semiBold,
                        color: _getStatusColor(),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          SizedBox(height: 1.3.h),

          // 2. TITLE
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 15.sp,
              height: 1.25,
              fontFamily: AppFonts.bold,
              color: AppColors.textPrimary,
            ),
          ),

          SizedBox(height: 0.6.h),

          // BRAND + LOCATION
          Text(
            '$brand • $location',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14.sp,
              height: 1.35,
              fontFamily: AppFonts.regular,
              color: AppColors.textSecondary,
            ),
          ),

          SizedBox(height: 1.6.h),

          // 3. CLIENT & DURATION INFO BOX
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
              children: [
                // Client Row
                Row(
                  children: [
                    Icon(
                      Icons.person_outline_rounded,
                      size: 20.sp,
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
                    if (clientPhone.isNotEmpty) ...[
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
                                clientPhone,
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

                // Duration & Frequency Row
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 20.sp,
                      color: AppColors.primary,
                    ),
                    SizedBox(width: 1.8.w),
                    Expanded(
                      child: Text(
                        duration,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontFamily: AppFonts.medium,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                    SizedBox(width: 2.w),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 2.6.w,
                        vertical: 0.45.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primarySurface,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        frequency,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontFamily: AppFonts.semiBold,
                          color: AppColors.primary,
                        ),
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

          SizedBox(height: 1.4.h),

          // 4. BOTTOM ROW: Price + Payment + Actions
          Row(
            children: [
              Expanded(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 2.w,
                  runSpacing: 0.5.h,
                  children: [
                    Text(
                      price,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontFamily: AppFonts.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 2.4.w,
                        vertical: 0.4.h,
                      ),
                      decoration: BoxDecoration(
                        color: isPaid
                            ? AppColors.successSurface
                            : AppColors.warningSurface,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        paymentStatus,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontFamily: AppFonts.semiBold,
                          color: isPaid
                              ? AppColors.success
                              : AppColors.warning,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(width: 2.w),

              _actionIconButton(
                icon: Icons.visibility_outlined,
                iconColor: AppColors.white,
                bgColor: AppColors.primary,
                onTap: onViewTap,
              ),

              if (onEditTap != null) ...[
                SizedBox(width: 2.w),
                _actionIconButton(
                  icon: Icons.edit_square,
                  iconColor: AppColors.white,
                  bgColor: AppColors.primary,
                  onTap: onEditTap,
                ),
              ],

              if (onDeleteTap != null) ...[
                SizedBox(width: 2.w),
                _actionIconButton(
                  icon: Icons.delete_outline_rounded,
                  iconColor: AppColors.white,
                  bgColor: AppColors.danger,
                  onTap: onDeleteTap,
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
        height: 9.2.w,
        width: 9.2.w,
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