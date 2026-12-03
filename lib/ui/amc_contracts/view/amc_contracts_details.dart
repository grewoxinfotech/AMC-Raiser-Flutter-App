import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_utils/get_utils.dart';
import 'package:image_picker/image_picker.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:raiser_amc/core/utils/custom_app_bar.dart';
import 'package:raiser_amc/core/utils/custom_button.dart';
import 'package:raiser_amc/core/utils/custom_side_drawer.dart';
import 'package:raiser_amc/core/utils/custom_text_field.dart';
import 'package:raiser_amc/ui/amc_contracts/controller/amc_contracts_controller.dart';
import 'package:raiser_amc/ui/amc_contracts/modal/amc_overview_modal.dart';
import 'package:raiser_amc/ui/complaints/view/complaints_list.dart';
import 'package:raiser_amc/ui/service_visits/controller/service_visits_controller.dart';
import 'package:raiser_amc/ui/service_visits/view/update_service_visits.dart';
import 'package:sizer/sizer.dart';

class AmcContractsDetails extends StatefulWidget {
  final int? amcId;
  const AmcContractsDetails({super.key, this.amcId});

  @override
  State<AmcContractsDetails> createState() => _AmcContractsDetailsState();
}

class _AmcContractsDetailsState extends State<AmcContractsDetails> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final AmcContractsController amcController =
      Get.isRegistered<AmcContractsController>()
          ? Get.find<AmcContractsController>()
          : Get.put(AmcContractsController());

  int selectedVisitTab = 0;

  @override
  void initState() {
    super.initState();
    if (widget.amcId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        amcController.getAmcOverview(id: widget.amcId!);
      });
    }
  }

  static const List<String> _fullMonths = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const List<String> _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  DateTime? _parseDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    return DateTime.tryParse(raw.trim())?.toLocal();
  }

  String _formatFullDate(String? raw) {
    final dt = _parseDate(raw);
    if (dt == null) return 'N/A';
    return '${_fullMonths[dt.month - 1]} ${dt.day}, ${dt.year}';
  }

  String _formatVisitDateTime(String? raw) {
    final dt = _parseDate(raw);
    if (dt == null) return 'N/A';
    final int hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final String minute = dt.minute.toString().padLeft(2, '0');
    final String period = dt.hour >= 12 ? 'PM' : 'AM';
    return '${_shortMonths[dt.month - 1]} ${dt.day}, ${dt.year}, ${hour12.toString().padLeft(2, '0')}:$minute $period';
  }

  String _formatCurrency(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '₹0';
    final double? val = double.tryParse(raw.trim());
    if (val == null) return '₹$raw';
    final bool isWhole = val == val.roundToDouble();
    final String numStr = isWhole ? val.round().toString() : val.toStringAsFixed(2);
    final parts = numStr.split('.');
    final intPart = parts[0];
    final String formattedInt = _formatIndianNumber(intPart);
    return parts.length > 1 ? '₹$formattedInt.${parts[1]}' : '₹$formattedInt';
  }

  String _formatIndianNumber(String digits) {
    if (digits.length <= 3) return digits;
    final lastThree = digits.substring(digits.length - 3);
    var remaining = digits.substring(0, digits.length - 3);
    final buffer = StringBuffer();
    while (remaining.length > 2) {
      buffer.write(',${remaining.substring(remaining.length - 2)}');
      remaining = remaining.substring(0, remaining.length - 2);
    }
    return '$remaining${buffer.toString().split(',').reversed.where((e) => e.isNotEmpty).map((e) => ',$e').join('')},$lastThree';
  }

  String _computeTermLabel(DateTime? start, DateTime? end, String? frequency) {
    final String freq = (frequency ?? '').trim().isNotEmpty ? frequency!.trim() : 'N/A';
    if (start == null || end == null) return freq;
    final int totalDays = end.difference(start).inDays;
    String term;
    if (totalDays >= 360 && totalDays <= 370) {
      term = '1 Year';
    } else if (totalDays > 370) {
      final years = (totalDays / 365).round();
      term = '$years Years';
    } else if (totalDays >= 28) {
      final months = (totalDays / 30).round();
      term = '$months ${months == 1 ? 'Month' : 'Months'}';
    } else {
      term = '$totalDays Days';
    }
    return '$term • $freq';
  }

  String _computeDaysLeft(DateTime? end) {
    if (end == null) return 'N/A';
    final int days = end.difference(DateTime.now()).inDays;
    if (days < 0) return 'Expired';
    return '$days ${days == 1 ? 'Day' : 'Days'}';
  }

  double _computeTimelineProgress(DateTime? start, DateTime? end) {
    if (start == null || end == null) return 0.0;
    final int totalMs = end.difference(start).inMilliseconds;
    if (totalMs <= 0) return 1.0;
    final int elapsedMs = DateTime.now().difference(start).inMilliseconds;
    return (elapsedMs / totalMs).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      key: _scaffoldKey,
      drawer: CustomSideDrawer(activeMenuId: 'amc_contracts'),
      body: Stack(
        children: [
          Column(
            children: [
              SizedBox(height: 6.h),
              CustomAppBar(
                title: 'AMC Contracts Details',
                isBack: true,
                isRightMenu: true,
                onMenuTap: () {
                  _scaffoldKey.currentState?.openDrawer();
                },
              ),
              SizedBox(height: 2.h),
              Expanded(
                child: Obx(() {
                  final data = amcController.amcOverview.value?.data;
                  if (data == null && amcController.isOverviewLoading.value) {
                    return const SizedBox.shrink();
                  }
                  if (data == null) {
                    return Center(
                      child: Text(
                        'Unable to load AMC details',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontFamily: AppFonts.medium,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    );
                  }

                  final startDt = _parseDate(data.startDate);
                  final endDt = _parseDate(data.endDate);
                  final timelineProgress = _computeTimelineProgress(
                    startDt,
                    endDt,
                  );
                  final timelinePercent = (timelineProgress * 100).round();

                  final allVisits = data.visits ?? <Visits>[];
                  final pendingVisits = allVisits
                      .where(
                        (v) => (v.status ?? '').toLowerCase() != 'completed',
                      )
                      .toList();
                  final completedVisits = allVisits
                      .where(
                        (v) => (v.status ?? '').toLowerCase() == 'completed',
                      )
                      .toList();

                  final String nextVisitLabel = pendingVisits.isNotEmpty
                      ? _formatVisitDateTime(pendingVisits.first.scheduledDate)
                      : 'To be scheduled';
                  final String coveragePlanLabel =
                      (data.amcType ?? '').trim().isNotEmpty
                      ? '${data.amcType} Maintenance'
                      : 'Standard Maintenance';

                  final int totalComplaints = data.totalComplaints ?? 0;
                  final int pendingComplaints = data.pendingComplaints ?? 0;
                  final int resolvedComplaints = data.resolvedComplaints ?? 0;
                  final int resolvedPercent = totalComplaints > 0
                      ? ((resolvedComplaints / totalComplaints) * 100).round()
                      : 0;
                  final double resolvedProgress = totalComplaints > 0
                      ? (resolvedComplaints / totalComplaints).clamp(0.0, 1.0)
                      : 0.0;

                  final bool isPaid =
                      (data.paymentStatus ?? '').toLowerCase() == 'paid';
                  final bool isActive =
                      (data.status ?? '').toLowerCase() == 'active';
                  final bool isHealthy = isActive && pendingComplaints <= 1;

                  final equipment = data.equipment;
                  final String equipSub = [
                    equipment?.brand,
                    if ((equipment?.modelNumber ?? '').trim().isNotEmpty)
                      'Model ${equipment!.modelNumber}',
                    equipment?.capacity,
                  ].where((e) => e != null && e.trim().isNotEmpty).join(' • ');

                  final latestComplaintsList =
                      data.latestComplaints ?? <LatestComplaints>[];

                  return SingleChildScrollView(
                    padding: EdgeInsets.only(bottom: 3.h),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                padding: EdgeInsets.all(3.8.w),
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: AppColors.border.withOpacity(0.85),
                                    width: 1,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primaryDark.withOpacity(
                                        0.06,
                                      ),
                                      blurRadius: 14,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Flexible(
                                          child: Text(
                                            'Contract Value',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 13.sp,
                                              fontFamily: AppFonts.medium,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: 1.5.w),
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 2.4.w,
                                            vertical: 0.35.h,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isPaid
                                                ? AppColors.successSurface
                                                : AppColors.warningSurface,
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                          ),
                                          child: Text(
                                            data.paymentStatus ?? 'N/A',
                                            style: TextStyle(
                                              fontSize: 12.sp,
                                              fontFamily: AppFonts.semiBold,
                                              color: isPaid
                                                  ? AppColors.success
                                                  : AppColors.warning,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 1.h),
                                    Text(
                                      _formatCurrency(data.totalAmount),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 16.sp,
                                        fontFamily: AppFonts.bold,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                    SizedBox(height: 0.7.h),
                                    Text(
                                      'Paid: ${_formatCurrency(data.paidAmount)}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 13.sp,
                                        fontFamily: AppFonts.regular,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            SizedBox(width: 3.w),

                            // 2. AMC Type & Term Card
                            Expanded(
                              child: Container(
                                padding: EdgeInsets.all(3.8.w),
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: AppColors.border.withOpacity(0.85),
                                    width: 1,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primaryDark.withOpacity(
                                        0.06,
                                      ),
                                      blurRadius: 14,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'AMC Type & Term',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 13.sp,
                                        fontFamily: AppFonts.medium,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    SizedBox(height: 1.h),
                                    Text(
                                      data.amcType ?? 'N/A',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 16.sp,
                                        fontFamily: AppFonts.bold,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    SizedBox(height: 0.7.h),
                                    Text(
                                      _computeTermLabel(
                                        startDt,
                                        endDt,
                                        data.serviceFrequency,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 13.sp,
                                        fontFamily: AppFonts.regular,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 1.6.h),

                        Row(
                          children: [
                            // 3. Days Left Card
                            Expanded(
                              child: Container(
                                padding: EdgeInsets.all(3.8.w),
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: AppColors.border.withOpacity(0.85),
                                    width: 1,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primaryDark.withOpacity(
                                        0.06,
                                      ),
                                      blurRadius: 14,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Days Left',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 13.sp,
                                        fontFamily: AppFonts.medium,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    SizedBox(height: 1.h),
                                    Text(
                                      _computeDaysLeft(endDt),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 16.sp,
                                        fontFamily: AppFonts.bold,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    SizedBox(height: 0.7.h),
                                    Text(
                                      'Until expiry',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 13.sp,
                                        fontFamily: AppFonts.regular,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            SizedBox(width: 3.w),

                            // 4. Preventive Visits Card
                            Expanded(
                              child: Container(
                                padding: EdgeInsets.all(3.8.w),
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: AppColors.border.withOpacity(0.85),
                                    width: 1,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primaryDark.withOpacity(
                                        0.06,
                                      ),
                                      blurRadius: 14,
                                      offset: const Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Preventive Visits',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 13.sp,
                                        fontFamily: AppFonts.medium,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    SizedBox(height: 1.h),
                                    Text(
                                      '${data.completedVisits ?? 0} / ${data.numberOfServices ?? data.totalVisits ?? 0}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 16.sp,
                                        fontFamily: AppFonts.bold,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    SizedBox(height: 0.7.h),
                                    Text(
                                      'Tech: ${data.technician?.name ?? 'Unassigned'}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12.2.sp,
                                        fontFamily: AppFonts.regular,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 2.h),

                        // CONTRACT TIMELINE CARD
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(4.w),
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
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.calendar_today_outlined,
                                        size: 18.sp,
                                        color: AppColors.primary,
                                      ),
                                      SizedBox(width: 2.w),
                                      Text(
                                        'Contract Timeline',
                                        style: TextStyle(
                                          fontSize: 15.sp,
                                          fontFamily: AppFonts.bold,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 3.w,
                                      vertical: 0.45.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primarySurface,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      '$timelinePercent% Complete',
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontFamily: AppFonts.semiBold,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              SizedBox(height: 1.6.h),

                              // 2. Progress Bar
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: LinearProgressIndicator(
                                  value: timelineProgress,
                                  minHeight: 0.9.h,
                                  backgroundColor: AppColors.surfaceSecondary,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    AppColors.primary,
                                  ),
                                ),
                              ),

                              SizedBox(height: 1.8.h),

                              // 3. Start Date & Expiry Date Row
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'START DATE',
                                        style: TextStyle(
                                          fontSize: 13.sp,
                                          fontFamily: AppFonts.semiBold,
                                          color: AppColors.textSecondary,
                                          letterSpacing: 0.3,
                                        ),
                                      ),
                                      SizedBox(height: 0.4.h),
                                      Text(
                                        _formatFullDate(data.startDate),
                                        style: TextStyle(
                                          fontSize: 14.sp,
                                          fontFamily: AppFonts.bold,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        'EXPIRY DATE',
                                        style: TextStyle(
                                          fontSize: 13.sp,
                                          fontFamily: AppFonts.semiBold,
                                          color: AppColors.textSecondary,
                                          letterSpacing: 0.3,
                                        ),
                                      ),
                                      SizedBox(height: 0.4.h),
                                      Text(
                                        _formatFullDate(data.endDate),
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

                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 1.5.h),
                                child: Divider(
                                  height: 1,
                                  thickness: 1,
                                  color: AppColors.divider,
                                ),
                              ),

                              Row(
                                children: [
                                  Expanded(
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 3.2.w,
                                        vertical: 1.3.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.surfaceSecondary,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'NEXT VISIT',
                                            style: TextStyle(
                                              fontSize: 13.sp,
                                              fontFamily: AppFonts.semiBold,
                                              color: AppColors.textSecondary,
                                              letterSpacing: 0.3,
                                            ),
                                          ),
                                          SizedBox(height: 0.5.h),
                                          Text(
                                            nextVisitLabel,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 14.sp,
                                              fontFamily: AppFonts.bold,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),

                                  SizedBox(width: 3.w),

                                  Expanded(
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 3.2.w,
                                        vertical: 1.3.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.surfaceSecondary,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'COVERAGE PLAN',
                                            style: TextStyle(
                                              fontSize: 13.sp,
                                              fontFamily: AppFonts.semiBold,
                                              color: AppColors.textSecondary,
                                              letterSpacing: 0.3,
                                            ),
                                          ),
                                          SizedBox(height: 0.5.h),
                                          Text(
                                            coveragePlanLabel,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 14.sp,
                                              fontFamily: AppFonts.bold,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                      SizedBox(height: 2.h),

                      //SERVICE VISITS SECTION
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(4.w),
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
                            // 1. Header Row: "Service Visits" + Pending (3) / Completed (0) Toggle Tabs
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  'Service Visits',
                                  style: TextStyle(
                                    fontSize: 15.5.sp,
                                    fontFamily: AppFonts.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Container(
                                  padding: EdgeInsets.all(0.8.w),
                                  decoration: BoxDecoration(
                                    color: AppColors.surfaceSecondary,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      // Pending Tab
                                      GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            selectedVisitTab = 0;
                                          });
                                        },
                                        child: Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 2.8.w,
                                            vertical: 0.7.h,
                                          ),
                                          decoration: BoxDecoration(
                                            color: selectedVisitTab == 0
                                                ? AppColors.white
                                                : Colors.transparent,
                                            borderRadius: BorderRadius.circular(
                                              9,
                                            ),
                                            boxShadow: selectedVisitTab == 0
                                                ? [
                                                    BoxShadow(
                                                      color: AppColors.black
                                                          .withOpacity(0.05),
                                                      blurRadius: 5,
                                                      offset: const Offset(
                                                        0,
                                                        2,
                                                      ),
                                                    ),
                                                  ]
                                                : null,
                                          ),
                                          child: Text(
                                            'Pending (${pendingVisits.length})',
                                            style: TextStyle(
                                              fontSize: 13.sp,
                                              fontFamily: selectedVisitTab == 0
                                                  ? AppFonts.bold
                                                  : AppFonts.medium,
                                              color: selectedVisitTab == 0
                                                  ? AppColors.primary
                                                  : AppColors.textSecondary,
                                            ),
                                          ),
                                        ),
                                      ),

                                      // Completed Tab
                                      GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            selectedVisitTab = 1;
                                          });
                                        },
                                        child: Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 2.8.w,
                                            vertical: 0.7.h,
                                          ),
                                          decoration: BoxDecoration(
                                            color: selectedVisitTab == 1
                                                ? AppColors.white
                                                : Colors.transparent,
                                            borderRadius: BorderRadius.circular(
                                              9,
                                            ),
                                            boxShadow: selectedVisitTab == 1
                                                ? [
                                                    BoxShadow(
                                                      color: AppColors.black
                                                          .withOpacity(0.05),
                                                      blurRadius: 5,
                                                      offset: const Offset(
                                                        0,
                                                        2,
                                                      ),
                                                    ),
                                                  ]
                                                : null,
                                          ),
                                          child: Text(
                                            'Completed (${completedVisits.length})',
                                            style: TextStyle(
                                              fontSize: 13.sp,
                                              fontFamily: selectedVisitTab == 1
                                                  ? AppFonts.bold
                                                  : AppFonts.medium,
                                              color: selectedVisitTab == 1
                                                  ? AppColors.primary
                                                  : AppColors.textSecondary,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: 1.8.h),

                            SizedBox(
                              height: 62.h,
                              child:
                                  (selectedVisitTab == 0
                                          ? pendingVisits
                                          : completedVisits)
                                      .isEmpty
                                  ? Center(
                                      child: Text(
                                        selectedVisitTab == 0
                                            ? 'No Pending Visits'
                                            : 'No Completed Visits',
                                        style: TextStyle(
                                          fontSize: 13.5.sp,
                                          fontFamily: AppFonts.medium,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    )
                                  : ListView.builder(
                                      primary: false,
                                      padding: EdgeInsets.zero,
                                      itemCount: selectedVisitTab == 0
                                          ? pendingVisits.length
                                          : completedVisits.length,
                                      itemBuilder: (context, index) {
                                        final Visits visit = selectedVisitTab == 0
                                            ? pendingVisits[index]
                                            : completedVisits[index];
                                        final status =
                                            visit.status ?? 'Scheduled';
                                        final bool isInProgress =
                                            status.toLowerCase() ==
                                            'in progress';
                                        final bool isCompleted =
                                            status.toLowerCase() ==
                                            'completed';
                                        final String techName =
                                            visit.technician?.name ?? '-';
                                        final String techPhone =
                                            visit.technician?.phone ?? '';
                                        final String dateStr =
                                            _formatVisitDateTime(
                                              visit.scheduledDate,
                                            );
                                        final String dateTech = techPhone.isNotEmpty
                                            ? '$dateStr • $techName ($techPhone)'
                                            : '$dateStr • $techName';

                                        return Container(
                                          width: double.infinity,
                                          margin: EdgeInsets.only(
                                            bottom: 1.4.h,
                                          ),
                                          padding: EdgeInsets.all(3.5.w),
                                          decoration: BoxDecoration(
                                            color: AppColors.surfaceSecondary,
                                            borderRadius: BorderRadius.circular(
                                              14,
                                            ),
                                            border: Border.all(
                                              color: AppColors.border,
                                              width: 1,
                                            ),
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              // Row 1: Visit #id + Type Badge + Status Badge
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Row(
                                                    children: [
                                                      Text(
                                                        'Visit #${visit.id ?? '-'}',
                                                        style: TextStyle(
                                                          fontSize: 15.sp,
                                                          fontFamily:
                                                              AppFonts.bold,
                                                          color: AppColors
                                                              .textPrimary,
                                                        ),
                                                      ),
                                                      SizedBox(width: 2.w),
                                                      Container(
                                                        padding:
                                                            EdgeInsets.symmetric(
                                                              horizontal: 2.4.w,
                                                              vertical: 0.35.h,
                                                            ),
                                                        decoration: BoxDecoration(
                                                          color: AppColors
                                                              .primarySurface,
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                8,
                                                              ),
                                                        ),
                                                        child: Text(
                                                          (visit.visitType ??
                                                                  '-')
                                                              .toUpperCase(),
                                                          style: TextStyle(
                                                            fontSize: 13.sp,
                                                            fontFamily:
                                                                AppFonts.bold,
                                                            color: AppColors
                                                                .primary,
                                                            letterSpacing: 0.3,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  Container(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                          horizontal: 2.8.w,
                                                          vertical: 0.4.h,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: isCompleted
                                                          ? AppColors
                                                                .successSurface
                                                          : isInProgress
                                                              ? AppColors
                                                                    .infoSurface
                                                              : AppColors
                                                                    .warningSurface,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            20,
                                                          ),
                                                    ),
                                                    child: Text(
                                                      status,
                                                      style: TextStyle(
                                                        fontSize: 13.sp,
                                                        fontFamily:
                                                            AppFonts.semiBold,
                                                        color: isCompleted
                                                            ? AppColors.success
                                                            : isInProgress
                                                                ? AppColors.info
                                                                : AppColors
                                                                      .warning,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),

                                              SizedBox(height: 0.9.h),

                                              // Row 2: Date, Time & Technician Details
                                              Text(
                                                dateTech,
                                                style: TextStyle(
                                                  fontSize: 13.sp,
                                                  height: 1.35,
                                                  fontFamily: AppFonts.regular,
                                                  color:
                                                      AppColors.textSecondary,
                                                ),
                                              ),

                                              SizedBox(height: 0.8.h),

                                              // Row 3: Visit Description
                                              Text(
                                                (visit.serviceNotes ?? '')
                                                        .trim()
                                                        .isNotEmpty
                                                    ? visit.serviceNotes!
                                                    : 'No service notes',
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 13.sp,
                                                  height: 1.35,
                                                  fontFamily: AppFonts.medium,
                                                  color: AppColors.textPrimary,
                                                ),
                                              ),

                                              if (selectedVisitTab == 0) ...[
                                                Padding(
                                                  padding: EdgeInsets.symmetric(
                                                    vertical: 1.h,
                                                  ),
                                                  child: Divider(
                                                    height: 1,
                                                    thickness: 1,
                                                    color: AppColors.border,
                                                  ),
                                                ),

                                                Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.end,
                                                  children: [
                                                    InkWell(
                                                      onTap: () async {
                                                        await Get.to(
                                                          () =>
                                                              UpdateServiceVisits(
                                                                visitId:
                                                                    visit.id,
                                                              ),
                                                        );
                                                        if (widget.amcId !=
                                                            null) {
                                                          amcController
                                                              .getAmcOverview(
                                                                id: widget
                                                                    .amcId!,
                                                              );
                                                        }
                                                      },
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            10,
                                                          ),
                                                      child: Container(
                                                        padding:
                                                            EdgeInsets.symmetric(
                                                              horizontal: 3.w,
                                                              vertical: 0.75.h,
                                                            ),
                                                        decoration: BoxDecoration(
                                                          color:
                                                              AppColors.white,
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                10,
                                                              ),
                                                          border: Border.all(
                                                            color: AppColors
                                                                .border,
                                                            width: 1,
                                                          ),
                                                        ),
                                                        child: Text(
                                                          'Reassign / Edit',
                                                          style: TextStyle(
                                                            fontSize: 12.2.sp,
                                                            fontFamily: AppFonts
                                                                .semiBold,
                                                            color: AppColors
                                                                .textPrimary,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                    SizedBox(width: 2.2.w),
                                                    InkWell(
                                                      onTap: () {
                                                        _showCompleteVisitBottomSheet(
                                                          visit,
                                                        );
                                                      },
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            10,
                                                          ),
                                                      child: Container(
                                                        padding:
                                                            EdgeInsets.symmetric(
                                                              horizontal: 3.2.w,
                                                              vertical: 0.75.h,
                                                            ),
                                                        decoration: BoxDecoration(
                                                          color: AppColors
                                                              .successSurface,
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                10,
                                                              ),
                                                          border: Border.all(
                                                            color: AppColors
                                                                .success
                                                                .withOpacity(
                                                                  0.5,
                                                                ),
                                                            width: 1,
                                                          ),
                                                        ),
                                                        child: Text(
                                                          'Complete',
                                                          style: TextStyle(
                                                            fontSize: 12.2.sp,
                                                            fontFamily: AppFonts
                                                                .semiBold,
                                                            color: AppColors
                                                                .success,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ],
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 2.h),

                      // EQUIPMENT DETAILS CARD
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(4.w),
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
                            // Header Row: Equipment Details + Active Coverage Badge
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  'Equipment Details',
                                  style: TextStyle(
                                    fontSize: 15.sp,
                                    fontFamily: AppFonts.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 3.w,
                                    vertical: 0.45.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isActive
                                        ? AppColors.successSurface
                                        : AppColors.warningSurface,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    isActive
                                        ? 'Active Coverage'
                                        : (data.status ?? 'N/A'),
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      fontFamily: AppFonts.semiBold,
                                      color: isActive
                                          ? AppColors.success
                                          : AppColors.warning,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: 1.4.h),

                            // Equipment Title
                            Text(
                              equipment?.name ?? 'N/A',
                              style: TextStyle(
                                fontSize: 15.sp,
                                fontFamily: AppFonts.bold,
                                color: AppColors.textPrimary,
                              ),
                            ),

                            SizedBox(height: 0.6.h),

                            // Brand, Model & Capacity
                            Text(
                              equipSub.isNotEmpty ? equipSub : 'N/A',
                              style: TextStyle(
                                fontSize: 13.sp,
                                height: 1.35,
                                fontFamily: AppFonts.regular,
                                color: AppColors.textSecondary,
                              ),
                            ),

                            SizedBox(height: 0.8.h),

                            // Serial Number (Blue Bold)
                            Text(
                              'S/N: ${equipment?.serialNumber ?? 'N/A'}',
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontFamily: AppFonts.bold,
                                color: AppColors.primary,
                                letterSpacing: 0.3,
                              ),
                            ),

                            SizedBox(height: 0.7.h),

                            // Installation Location
                            Text(
                              equipment?.location ?? 'N/A',
                              style: TextStyle(
                                fontSize: 13.sp,
                                height: 1.35,
                                fontFamily: AppFonts.regular,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 2.h),

                      // ==================== 2. BREAKDOWN SUPPORT CARD ====================
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(4.w),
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
                            // Header Row: Breakdown Support + 3 Total (67% Resolved)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  'Breakdown Support',
                                  style: TextStyle(
                                    fontSize: 15.5.sp,
                                    fontFamily: AppFonts.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  '$totalComplaints Total ($resolvedPercent% Resolved)',
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    fontFamily: AppFonts.semiBold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: 1.5.h),

                            // Green Progress Bar
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                value: resolvedProgress,
                                minHeight: 0.9.h,
                                backgroundColor: AppColors.surfaceSecondary,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColors.success,
                                ),
                              ),
                            ),

                            SizedBox(height: 1.4.h),

                            // Bottom Row: Pending & Resolved
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                RichText(
                                  text: TextSpan(
                                    text: 'Pending: ',
                                    style: TextStyle(
                                      fontSize: 13.5.sp,
                                      fontFamily: AppFonts.semiBold,
                                      color: AppColors.warning,
                                    ),
                                    children: [
                                      TextSpan(
                                        text: '$pendingComplaints',
                                        style: TextStyle(
                                          fontSize: 14.sp,
                                          fontFamily: AppFonts.bold,
                                          color: AppColors.warning,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                RichText(
                                  text: TextSpan(
                                    text: 'Resolved: ',
                                    style: TextStyle(
                                      fontSize: 13.5.sp,
                                      fontFamily: AppFonts.semiBold,
                                      color: AppColors.success,
                                    ),
                                    children: [
                                      TextSpan(
                                        text: '$resolvedComplaints',
                                        style: TextStyle(
                                          fontSize: 14.sp,
                                          fontFamily: AppFonts.bold,
                                          color: AppColors.success,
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

                      SizedBox(height: 2.h),

                      // ==================== 3. SERVICE HEALTH CARD ====================
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(4.w),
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
                            // Top Row: Service Health + Healthy Badge
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  'Service Health',
                                  style: TextStyle(
                                    fontSize: 15.5.sp,
                                    fontFamily: AppFonts.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 3.w,
                                    vertical: 0.45.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isHealthy
                                        ? AppColors.successSurface
                                        : AppColors.warningSurface,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    isHealthy ? 'Healthy' : 'Attention',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      fontFamily: AppFonts.semiBold,
                                      color: isHealthy
                                          ? AppColors.success
                                          : AppColors.warning,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: 1.4.h),

                            // Bottom Row: Renewal Probability
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Renewal Probability',
                                  style: TextStyle(
                                    fontSize: 13.5.sp,
                                    fontFamily: AppFonts.regular,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                Text(
                                  isHealthy ? 'Very High' : 'Moderate',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    fontFamily: AppFonts.bold,
                                    color: isHealthy
                                        ? AppColors.success
                                        : AppColors.warning,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 2.h),

                      //LATEST COMPLAINTS
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(4.w),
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
                            // 1. Header Row: Latest Complaints + Full History Action
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  'Latest Complaints',
                                  style: TextStyle(
                                    fontSize: 15.5.sp,
                                    fontFamily: AppFonts.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                InkWell(
                                  onTap: () {
                                    Get.to(() => ComplaintsList());
                                  },
                                  borderRadius: BorderRadius.circular(6),
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 1.w,
                                      vertical: 0.3.h,
                                    ),
                                    child: Text(
                                      'Full History',
                                      style: TextStyle(
                                        fontSize: 13.5.sp,
                                        fontFamily: AppFonts.bold,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: 1.6.h),

                            SizedBox(
                              height: 29.h,
                              child: latestComplaintsList.isEmpty
                                  ? Center(
                                      child: Text(
                                        'No Complaints Found',
                                        style: TextStyle(
                                          fontSize: 13.5.sp,
                                          fontFamily: AppFonts.medium,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    )
                                  : ListView.builder(
                                      primary: false,
                                      physics: const BouncingScrollPhysics(),
                                      padding: EdgeInsets.zero,
                                      itemCount: latestComplaintsList.length,
                                      itemBuilder: (context, index) {
                                        final item =
                                            latestComplaintsList[index];
                                        final String status =
                                            item.status ?? 'Open';
                                        final bool isOpen =
                                            status.toLowerCase() == 'open';

                                        return Container(
                                          width: double.infinity,
                                          margin: EdgeInsets.only(
                                            bottom: 1.2.h,
                                          ),
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 3.5.w,
                                            vertical: 1.3.h,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.surfaceSecondary,
                                            borderRadius: BorderRadius.circular(
                                              14,
                                            ),
                                          ),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              // Left Side: Ticket No + Issue Description
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      item.ticketNumber ?? '-',
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: TextStyle(
                                                        fontSize: 14.5.sp,
                                                        fontFamily:
                                                            AppFonts.bold,
                                                        color:
                                                            AppColors.primary,
                                                        letterSpacing: 0.2,
                                                      ),
                                                    ),
                                                    SizedBox(height: 0.45.h),
                                                    Text(
                                                      item.issueDescription ??
                                                          '-',
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: TextStyle(
                                                        fontSize: 13.sp,
                                                        fontFamily:
                                                            AppFonts.regular,
                                                        color: AppColors
                                                            .textSecondary,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),

                                              SizedBox(width: 2.5.w),

                                              // Right Side: Status Badge (Open / Resolved)
                                              Container(
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: 3.w,
                                                  vertical: 0.45.h,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: isOpen
                                                      ? AppColors.primarySurface
                                                      : AppColors
                                                            .successSurface,
                                                  borderRadius:
                                                      BorderRadius.circular(20),
                                                ),
                                                child: Text(
                                                  status,
                                                  style: TextStyle(
                                                    fontSize: 12.sp,
                                                    fontFamily:
                                                        AppFonts.semiBold,
                                                    color: isOpen
                                                        ? AppColors.primary
                                                        : AppColors.success,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
                }),
              ),
            ],
          ).paddingSymmetric(horizontal: 4.w, vertical: 1.h),
        ],
      ),
    );
  }

  void _showCompleteVisitBottomSheet(Visits visit) {
    final TextEditingController notesController = TextEditingController();
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    final ImagePicker imagePicker = ImagePicker();

    // Multiple service photos
    List<XFile> selectedServicePhotos = [];

    // Service photos loading state
    bool isLoadingServicePhotos = false;

    // Single client signature photo
    XFile? selectedSignature;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            // Select multiple service photos
            Future<void> pickServicePhotos() async {
              if (isLoadingServicePhotos) return;

              setModalState(() {
                isLoadingServicePhotos = true;
              });

              try {
                final List<XFile> images = await imagePicker.pickMultiImage(
                  imageQuality: 80,
                );

                if (!sheetContext.mounted) return;

                if (images.isNotEmpty) {
                  setModalState(() {
                    selectedServicePhotos.addAll(images);
                  });
                }
              } catch (e) {
                debugPrint('Service photo selection error: $e');
              } finally {
                if (sheetContext.mounted) {
                  setModalState(() {
                    isLoadingServicePhotos = false;
                  });
                }
              }
            }

            // Select single signature photo
            Future<void> pickSignature() async {
              try {
                final XFile? image = await imagePicker.pickImage(
                  source: ImageSource.gallery,
                  imageQuality: 80,
                );

                if (!sheetContext.mounted || image == null) return;

                setModalState(() {
                  selectedSignature = image;
                });
              } catch (e) {
                debugPrint('Signature selection error: $e');
              }
            }

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
              ),
              child: Container(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(sheetContext).size.height * 0.90,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                ),
                padding: EdgeInsets.fromLTRB(4.5.w, 1.5.h, 4.5.w, 2.5.h),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Drag Handle
                        Center(
                          child: Container(
                            width: 12.w,
                            height: 0.5.h,
                            margin: EdgeInsets.only(bottom: 1.5.h),
                            decoration: BoxDecoration(
                              color: AppColors.border,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),

                        // Header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Complete Service Visit',
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontFamily: AppFonts.bold,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            GestureDetector(
                              onTap: () => Navigator.pop(sheetContext),
                              child: Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Icon(
                                  Icons.close_rounded,
                                  size: 20.sp,
                                  color: AppColors.white,
                                ),
                              ),
                            ),
                          ],
                        ),

                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 1.4.h),
                          child: Divider(
                            height: 1,
                            thickness: 1,
                            color: AppColors.border,
                          ),
                        ),

                        // Info Banner
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(3.5.w),
                          decoration: BoxDecoration(
                            color: AppColors.primarySurface.withOpacity(0.75),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppColors.primary.withOpacity(0.18),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: EdgeInsets.all(2.w),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withOpacity(0.14),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.description_outlined,
                                  size: 18.sp,
                                  color: AppColors.primary,
                                ),
                              ),
                              SizedBox(width: 3.w),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Marking Visit as Completed',
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontFamily: AppFonts.bold,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    SizedBox(height: 0.4.h),
                                    Text(
                                      'Please provide the service notes and upload any required photos or client signatures to finalize this visit.',
                                      style: TextStyle(
                                        fontSize: 12.2.sp,
                                        height: 1.35,
                                        fontFamily: AppFonts.regular,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: 2.h),

                        // Service Notes
                        CustomTextField(
                          label: 'Service Notes / Work Summary *',
                          hintText:
                              'Describe the work performed, replaced parts, etc...',
                          controller: notesController,
                          prefixIcon: Icons.note_alt,
                          maxLines: 3,
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'Please enter service notes / work summary';
                            }
                            return null;
                          },
                        ),

                        SizedBox(height: 2.h),

                        // Service Photos & Signature
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // SERVICE PHOTOS - MULTIPLE
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.camera_alt_outlined,
                                        size: 16.5.sp,
                                        color: AppColors.textSecondary,
                                      ),
                                      SizedBox(width: 1.5.w),
                                      Flexible(
                                        child: Text(
                                          'Service Photos',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 13.5.sp,
                                            fontFamily: AppFonts.bold,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  SizedBox(height: 1.2.h),

                                  // SERVICE PHOTO PICKER WITH LOADER
                                  InkWell(
                                    onTap: isLoadingServicePhotos
                                        ? null
                                        : pickServicePhotos,
                                    borderRadius: BorderRadius.circular(12),
                                    child: Container(
                                      width: double.infinity,
                                      height: 11.h,
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 2.w,
                                        vertical: 1.2.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.primarySurface
                                            .withOpacity(0.85),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: AppColors.primary.withOpacity(
                                            0.25,
                                          ),
                                        ),
                                      ),
                                      child: isLoadingServicePhotos
                                          ? Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                SizedBox(
                                                  height: 25,
                                                  width: 25,
                                                  child:
                                                      CircularProgressIndicator(
                                                        strokeWidth: 2.5,
                                                        color:
                                                            AppColors.primary,
                                                      ),
                                                ),
                                                SizedBox(height: 0.8.h),
                                                Text(
                                                  'Loading Photos...',
                                                  style: TextStyle(
                                                    fontSize: 11.sp,
                                                    fontFamily:
                                                        AppFonts.semiBold,
                                                    color: AppColors.primary,
                                                  ),
                                                ),
                                              ],
                                            )
                                          : Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Icon(
                                                  Icons
                                                      .add_photo_alternate_outlined,
                                                  size: 22.sp,
                                                  color: AppColors.primary,
                                                ),
                                                SizedBox(height: 0.5.h),
                                                Text(
                                                  'Select Photos',
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                    fontSize: 12.sp,
                                                    fontFamily:
                                                        AppFonts.semiBold,
                                                    color: AppColors.primary,
                                                  ),
                                                ),
                                                Text(
                                                  'Multiple allowed',
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                    fontSize: 9.5.sp,
                                                    fontFamily:
                                                        AppFonts.regular,
                                                    color:
                                                        AppColors.textSecondary,
                                                  ),
                                                ),
                                              ],
                                            ),
                                    ),
                                  ),

                                  SizedBox(height: 0.8.h),

                                  Text(
                                    'SUPPORTED: JPG, PNG, WEBP',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      fontFamily: AppFonts.semiBold,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),

                                  // Selected service photo count
                                  if (selectedServicePhotos.isNotEmpty) ...[
                                    SizedBox(height: 1.h),
                                    Text(
                                      '${selectedServicePhotos.length} photo(s) selected',
                                      style: TextStyle(
                                        fontSize: 10.5.sp,
                                        fontFamily: AppFonts.semiBold,
                                        color: AppColors.success,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),

                            SizedBox(width: 3.w),

                            // CLIENT SIGNATURE - SINGLE PHOTO
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.draw_outlined,
                                        size: 16.5.sp,
                                        color: AppColors.textSecondary,
                                      ),
                                      SizedBox(width: 1.5.w),
                                      Flexible(
                                        child: Text(
                                          'Client Signature',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 13.5.sp,
                                            fontFamily: AppFonts.bold,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  SizedBox(height: 1.2.h),

                                  InkWell(
                                    onTap: pickSignature,
                                    borderRadius: BorderRadius.circular(12),
                                    child: Container(
                                      width: double.infinity,
                                      height: 11.h,
                                      padding: EdgeInsets.all(2.w),
                                      decoration: BoxDecoration(
                                        color: AppColors.surfaceSecondary,
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: AppColors.border,
                                          width: 1.2,
                                        ),
                                      ),
                                      child: selectedSignature == null
                                          ? Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: [
                                                Icon(
                                                  Icons.file_upload_outlined,
                                                  size: 20.sp,
                                                  color: AppColors.iconMuted,
                                                ),
                                                SizedBox(height: 0.6.h),
                                                Text(
                                                  'UPLOAD SIGNATURE',
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                    fontSize: 10.sp,
                                                    fontFamily: AppFonts.bold,
                                                    color:
                                                        AppColors.textSecondary,
                                                  ),
                                                ),
                                                Text(
                                                  '(Optional)',
                                                  style: TextStyle(
                                                    fontSize: 9.sp,
                                                    color:
                                                        AppColors.textSecondary,
                                                  ),
                                                ),
                                              ],
                                            )
                                          : ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              child: Image.file(
                                                File(selectedSignature!.path),
                                                width: double.infinity,
                                                height: double.infinity,
                                                fit: BoxFit.contain,
                                              ),
                                            ),
                                    ),
                                  ),

                                  if (selectedSignature != null) ...[
                                    SizedBox(height: 0.5.h),
                                    GestureDetector(
                                      onTap: () {
                                        setModalState(() {
                                          selectedSignature = null;
                                        });
                                      },
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(
                                            Icons.delete_outline,
                                            size: 16.sp,
                                            color: AppColors.error,
                                          ),
                                          SizedBox(width: 1.w),
                                          Text(
                                            'Remove',
                                            style: TextStyle(
                                              fontSize: 13.sp,
                                              color: AppColors.error,
                                              fontFamily: AppFonts.semiBold,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ),

                        // MULTIPLE SERVICE PHOTO PREVIEW
                        if (selectedServicePhotos.isNotEmpty) ...[
                          SizedBox(height: 1.8.h),

                          Text(
                            'Selected Service Photos',
                            style: TextStyle(
                              fontSize: 13.sp,
                              fontFamily: AppFonts.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),

                          SizedBox(height: 1.h),

                          SizedBox(
                            height: 85,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: selectedServicePhotos.length,
                              separatorBuilder: (_, __) => SizedBox(width: 2.w),
                              itemBuilder: (context, photoIndex) {
                                final photo = selectedServicePhotos[photoIndex];

                                return Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: Image.file(
                                        File(photo.path),
                                        width: 85,
                                        height: 85,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    Positioned(
                                      top: 3,
                                      right: 3,
                                      child: GestureDetector(
                                        onTap: () {
                                          setModalState(() {
                                            selectedServicePhotos.removeAt(
                                              photoIndex,
                                            );
                                          });
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.all(3),
                                          decoration: const BoxDecoration(
                                            color: Colors.black54,
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            Icons.close,
                                            color: Colors.white,
                                            size: 15,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ],

                        SizedBox(height: 2.2.h),

                        Divider(color: AppColors.border, thickness: 1),

                        SizedBox(height: 1.5.h),

                        // ACTION BUTTONS
                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: CustomButton(
                                text: 'Cancel',
                                height: 5.4.h,
                                fontSize: 14.sp,
                                isOutlined: true,
                                onPressed: () {
                                  Navigator.pop(sheetContext);
                                },
                              ),
                            ),

                            SizedBox(width: 3.w),

                            Expanded(
                              flex: 4,
                              child: CustomButton(
                                text: 'Confirm & Complete',
                                iconAtStart: true,
                                height: 5.4.h,
                                fontSize: 14.sp,
                                onPressed: () async {
                                  // Prevent completion while photos are loading
                                  if (isLoadingServicePhotos) return;

                                  if (!formKey.currentState!.validate()) {
                                    return;
                                  }

                                  if (visit.id == null) return;

                                  final serviceVisitsController =
                                      Get.isRegistered<
                                              ServiceVisitsController>()
                                          ? Get.find<ServiceVisitsController>()
                                          : Get.put(ServiceVisitsController());

                                  final bool success =
                                      await serviceVisitsController
                                          .completeServiceVisit(
                                            id: visit.id!,
                                            serviceNotes:
                                                notesController.text.trim(),
                                            photos: selectedServicePhotos,
                                            signature: selectedSignature,
                                          );

                                  if (success) {
                                    if (sheetContext.mounted) {
                                      Navigator.pop(sheetContext);
                                    }
                                    if (widget.amcId != null) {
                                      await amcController.getAmcOverview(
                                        id: widget.amcId!,
                                      );
                                    }
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(() {
      Future.delayed(const Duration(milliseconds: 400), () {
        notesController.dispose();
      });
    });
  }
}
