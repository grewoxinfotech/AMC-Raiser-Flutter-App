import 'package:flutter/material.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:sizer/sizer.dart';

class PaymentCardWidget extends StatelessWidget {
  final String receiptNo;
  final String status;
  final String clientName;
  final String clientPhone;
  final String invoiceNo;
  final String contractNo;
  final String paymentDate;
  final String paymentMethod;
  final String amount;

  final VoidCallback? onCallTap;
  final VoidCallback? onInvoiceTap;
  final VoidCallback? onPrintTap;
  final VoidCallback? onDownloadTap;
  final VoidCallback? onEditTap;

  const PaymentCardWidget({
    super.key,
    required this.receiptNo,
    required this.status,
    required this.clientName,
    required this.clientPhone,
    required this.invoiceNo,
    this.contractNo = '',
    required this.paymentDate,
    required this.paymentMethod,
    required this.amount,
    this.onCallTap,
    this.onInvoiceTap,
    this.onPrintTap,
    this.onDownloadTap,
    this.onEditTap,
  });

  Color _getStatusColor() {
    switch (status.toLowerCase()) {
      case 'success':
      case 'paid':
      case 'completed':
        return AppColors.success;
      case 'pending':
        return AppColors.warning;
      case 'failed':
      case 'cancelled':
        return AppColors.danger;
      default:
        return AppColors.success;
    }
  }

  Color _getStatusBgColor() {
    switch (status.toLowerCase()) {
      case 'success':
      case 'paid':
      case 'completed':
        return AppColors.successSurface;
      case 'pending':
        return AppColors.warningSurface;
      case 'failed':
      case 'cancelled':
        return AppColors.dangerSurface;
      default:
        return AppColors.successSurface;
    }
  }

  @override
  Widget build(BuildContext context) {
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
          // 1. TOP ROW: Receipt No (REC-2026-0001) + Status Badge (Success)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  receiptNo,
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
                  horizontal: 3.w,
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

          // 2. INFO CONTAINER BOX (Client, Invoice/AMC, Date/Payment Method)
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
              children: [
                // Row 1: Client Name & Phone Number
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
                          fontSize: 15.sp,
                          fontFamily: AppFonts.medium,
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
                                  fontSize: 14.sp,
                                  fontFamily: AppFonts.semiBold,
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

                // Row 2: Invoice No & AMC Contract No
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: onInvoiceTap,
                        borderRadius: BorderRadius.circular(6),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.description_outlined,
                              size: 18.sp,
                              color: AppColors.primary,
                            ),
                            SizedBox(width: 2.w),
                            Flexible(
                              child: Text(
                                invoiceNo,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontFamily: AppFonts.bold,
                                  color: AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (hasContract) ...[
                      SizedBox(width: 2.w),
                      Text(
                        'AMC: $contractNo',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontFamily: AppFonts.medium,
                          color: AppColors.textSecondary,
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

                // Row 3: Payment Date & Payment Method (UPI)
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
                        paymentDate,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontFamily: AppFonts.regular,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    SizedBox(width: 2.w),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.credit_card_outlined,
                          size: 18.sp,
                          color: AppColors.primary,
                        ),
                        SizedBox(width: 1.4.w),
                        Text(
                          paymentMethod,
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontFamily: AppFonts.bold,
                            color: AppColors.textPrimary,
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
                  amount,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16.5.sp,
                    fontFamily: AppFonts.bold,
                    color: AppColors.success,
                  ),
                ),
              ),
              SizedBox(width: 2.w),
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