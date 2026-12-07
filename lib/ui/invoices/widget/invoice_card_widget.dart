import 'package:flutter/material.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:sizer/sizer.dart';

class InvoiceCardWidget extends StatelessWidget {
  final String invoiceNo;
  final String status;
  final String organizationName;
  final String clientName;
  final String contractNo;
  final String dueDate;
  final String totalAmount;
  final String paidAmount;
  final String dueAmount;

  final VoidCallback? onPaymentTap;
  final VoidCallback? onPrintTap;
  final VoidCallback? onDownloadTap;
  final VoidCallback? onEditTap;

  const InvoiceCardWidget({
    super.key,
    required this.invoiceNo,
    required this.status,
    required this.organizationName,
    required this.clientName,
    this.contractNo = '',
    required this.dueDate,
    required this.totalAmount,
    this.paidAmount = '',
    this.dueAmount = '',
    this.onPaymentTap,
    this.onPrintTap,
    this.onDownloadTap,
    this.onEditTap,
  });


  Color _getStatusColor() {
    switch (status.toLowerCase()) {
      case 'paid':
        return AppColors.success;
      case 'partially paid':
        return AppColors.warning;
      case 'cancelled':
      case 'unpaid':
        return AppColors.danger;
      default:
        return AppColors.primary;
    }
  }


  Color _getStatusBgColor() {
    switch (status.toLowerCase()) {
      case 'paid':
        return AppColors.successSurface;
      case 'partially paid':
        return AppColors.warningSurface;
      case 'cancelled':
      case 'unpaid':
        return AppColors.dangerSurface;
      default:
        return AppColors.primarySurface;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isPartiallyPaid = status.toLowerCase() == 'partially paid';
    final bool hasContract =
        contractNo.trim().isNotEmpty && contractNo.trim() != '-';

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
                child: Text(
                  invoiceNo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontFamily: AppFonts.bold,
                    color: AppColors.primary,
                    letterSpacing: 0.3,
                  ),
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

          SizedBox(height: 1.4.h),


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
                SizedBox(height: 0.5.h),

                // Client Name
                Text(
                  clientName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontFamily: AppFonts.regular,
                    color: AppColors.textSecondary,
                  ),
                ),

                Padding(
                  padding: EdgeInsets.symmetric(vertical: 1.1.h),
                  child: Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.border,
                  ),
                ),


                Row(
                  children: [
                    Expanded(
                      child: Text(
                        hasContract ? contractNo : 'Contract :',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontFamily: hasContract
                              ? AppFonts.bold
                              : AppFonts.regular,
                          color: hasContract
                              ? AppColors.textPrimary
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                    SizedBox(width: 2.w),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.calendar_today_outlined,
                          size: 18.sp,
                          color: AppColors.primary,
                        ),
                        SizedBox(width: 1.4.w),
                        Text(
                          'Due $dueDate',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontFamily: AppFonts.regular,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          SizedBox(height: 1.5.h),


          Container(
            height: 1,
            width: double.infinity,
            color: AppColors.border,
          ),

          SizedBox(height: 1.3.h),


          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      totalAmount,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontFamily: AppFonts.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (isPartiallyPaid &&
                        (paidAmount.isNotEmpty || dueAmount.isNotEmpty)) ...[
                      SizedBox(height: 0.4.h),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 1.5.w,
                        children: [
                          if (paidAmount.isNotEmpty)
                            Text(
                              'Paid: $paidAmount',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontFamily: AppFonts.medium,
                                color: AppColors.success,
                              ),
                            ),
                          if (paidAmount.isNotEmpty && dueAmount.isNotEmpty)
                            Text(
                              '•',
                              style: TextStyle(
                                fontSize: 12.sp,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          if (dueAmount.isNotEmpty)
                            Text(
                              'Due: $dueAmount',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontFamily: AppFonts.medium,
                                color: AppColors.danger,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              SizedBox(width: 2.w),


              if (isPartiallyPaid) ...[
                _actionIconButton(
                  icon: Icons.credit_card_outlined,
                  iconColor: AppColors.white,
                  bgColor: AppColors.success,
                  onTap: onPaymentTap,
                ),
                SizedBox(width: 1.8.w),
              ],

              _actionIconButton(
                icon: Icons.print_outlined,
                iconColor: AppColors.white,
                bgColor: AppColors.primary,
                onTap: onPrintTap,
              ),

              SizedBox(width: 1.8.w),

              _actionIconButton(
                icon: Icons.download_rounded,
                iconColor: AppColors.white,
                bgColor: AppColors.primary,
                onTap: onDownloadTap,
              ),
              if (onEditTap != null) ...[
                SizedBox(width: 1.8.w),
                _actionIconButton(
                  icon: Icons.edit_square,
                  iconColor: AppColors.white,
                  bgColor: AppColors.primary,
                  onTap: onEditTap,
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