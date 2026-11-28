import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_utils/get_utils.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:raiser_amc/core/utils/custom_app_bar.dart';
import 'package:raiser_amc/core/utils/custom_side_drawer.dart';
import 'package:raiser_amc/ui/company_panel/service_visits/view/create_update_service_visits.dart';
import 'package:sizer/sizer.dart';

class AmcContractsDetails extends StatefulWidget {
  const AmcContractsDetails({super.key});

  @override
  State<AmcContractsDetails> createState() => _AmcContractsDetailsState();
}

class _AmcContractsDetailsState extends State<AmcContractsDetails> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  int selectedVisitTab = 0;
  final List<Map<String, String>> pendingVisits = [
    {
      'visitId': 'Visit #21',
      'type': 'ROUTINE',
      'status': 'Scheduled',
      'dateTech': 'Oct 22, 2026, 12:00 AM • Haresh Vaghela (9909011223)',
      'notes':
          'Routine comprehensive checkup. Lubricated pulleys, tightened terminal connectors, and tested emergency stop sensor.',
    },
    {
      'visitId': 'Visit #22',
      'type': 'ROUTINE',
      'status': 'Scheduled',
      'dateTech': 'Nov 18, 2026, 12:00 AM • Mahesh Makwana (9727033445)',
      'notes':
          'Routine quarterly maintenance visit scheduled for today morning.',
    },
    {
      'visitId': 'Visit #23',
      'type': 'ROUTINE',
      'status': 'In Progress',
      'dateTech': 'Nov 18, 2026, 02:30 PM • Haresh Vaghela (9909011223)',
      'notes': 'Technician on-site inspecting motor bearing and control panel.',
    },
    {
      'visitId': 'Visit #24',
      'type': 'ROUTINE',
      'status': 'Scheduled',
      'dateTech': 'Dec 15, 2026, 10:00 AM • Haresh Vaghela (9909011223)',
      'notes': 'Scheduled fourth quarterly preventive maintenance visit.',
    },
  ];

  final List<Map<String, String>> completedVisits = [];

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
                child: SingleChildScrollView(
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
                                          color: AppColors.successSurface,
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                        child: Text(
                                          'Paid',
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            fontFamily: AppFonts.semiBold,
                                            color: AppColors.success,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 1.h),
                                  Text(
                                    '₹12,000',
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
                                    'Annual value',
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
                                    'Comprehensive',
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
                                    '1 Year • Quarterly',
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
                                    '277 Days',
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
                                    '0 / 4',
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
                                    'Tech: Haresh Vaghela',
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
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                                    '24% Complete',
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

                            // 2. Progress Bar (24% -> 0.24)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                value: 0.24,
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
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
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
                                      'September 1, 2026',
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
                                      'September 1, 2027',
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
                                          'To be scheduled',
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
                                          'Standard Maintenance',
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

                            // 2. Fixed Height Container (3 Cards View + Inner Scrolling)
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
                                        final visit = selectedVisitTab == 0
                                            ? pendingVisits[index]
                                            : completedVisits[index];
                                        final status =
                                            visit['status'] ?? 'Scheduled';
                                        final bool isInProgress =
                                            status.toLowerCase() ==
                                            'in progress';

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
                                              // Row 1: Visit #21 + ROUTINE Badge + Status Badge
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Row(
                                                    children: [
                                                      Text(
                                                        visit['visitId'] ?? '',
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
                                                          visit['type'] ?? '',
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
                                                      color: isInProgress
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
                                                        color: isInProgress
                                                            ? AppColors.info
                                                            : AppColors.warning,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),

                                              SizedBox(height: 0.9.h),

                                              // Row 2: Date, Time & Technician Details
                                              Text(
                                                visit['dateTech'] ?? '',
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
                                                visit['notes'] ?? '',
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
                                                      onTap: () {
                                                       Get.to(()=> CreateUpdateServiceVisits(isEdit: true,));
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
                                                        // Complete visit action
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
                    ],
                  ),
                ),
              ),
            ],
          ).paddingSymmetric(horizontal: 4.w, vertical: 1.h),
        ],
      ),
    );
  }
}
