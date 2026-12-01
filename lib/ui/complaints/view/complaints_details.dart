import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:raiser_amc/core/utils/custom_app_bar.dart';
import 'package:raiser_amc/core/utils/custom_button.dart';
import 'package:raiser_amc/core/utils/custom_dropdown.dart';
import 'package:raiser_amc/core/utils/custom_side_drawer.dart';
import 'package:raiser_amc/ui/amc_contracts/view/amc_contracts_details.dart';
import 'package:sizer/sizer.dart';

class ComplaintsDetails extends StatefulWidget {
  const ComplaintsDetails({super.key});

  @override
  State<ComplaintsDetails> createState() => _ComplaintsDetailsState();
}

class _ComplaintsDetailsState extends State<ComplaintsDetails> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      key: _scaffoldKey,
      drawer: CustomSideDrawer(activeMenuId: 'complaints'),
      body: Stack(
        children: [
          Column(
            children: [
              SizedBox(height: 6.h),

              CustomAppBar(
                title: 'Complaints Details',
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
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
                            Wrap(
                              spacing: 2.2.w,
                              runSpacing: 0.8.h,
                              children: [
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 3.2.w,
                                    vertical: 0.5.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primarySurface,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    'Open',
                                    style: TextStyle(
                                      fontSize: 12.5.sp,
                                      fontFamily: AppFonts.semiBold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 3.2.w,
                                    vertical: 0.5.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.dangerSurface,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    'High Priority',
                                    style: TextStyle(
                                      fontSize: 12.5.sp,
                                      fontFamily: AppFonts.semiBold,
                                      color: AppColors.danger,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: 1.6.h),

                            RichText(
                              text: TextSpan(
                                text: 'Ticket raised on November 20, 2026 for ',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  height: 1.45,
                                  fontFamily: AppFonts.regular,
                                  color: AppColors.textPrimary,
                                ),
                                children: [
                                  TextSpan(
                                    text:
                                        'OT & Stretcher Bed Elevator (16 Passenger)',
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontFamily: AppFonts.semiBold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  const TextSpan(text: ' for '),
                                  TextSpan(
                                    text: 'Shree Ram Hospital & Trauma Centre',
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontFamily: AppFonts.semiBold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  const TextSpan(text: '.'),
                                ],
                              ),
                            ),

                            SizedBox(height: 2.h),

                            Row(
                              children: [
                                Expanded(
                                  child: CustomButton(
                                    text: 'Assign Tech',
                                    icon: Icons.person_add_alt_1_outlined,
                                    iconAtStart: true,
                                    height: 5.2.h,
                                    fontSize: 14.sp,
                                    isOutlined: true,
                                    onPressed: () {},
                                  ),
                                ),
                                SizedBox(width: 3.w),
                                Expanded(
                                  child: CustomButton(
                                    text: 'Resolve',
                                    icon: Icons.check_circle_outline_rounded,
                                    iconAtStart: true,
                                    height: 5.2.h,
                                    fontSize: 14.sp,
                                    onPressed: () {
                                      // Resolve Complaint action
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 2.h),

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
                                  Text(
                                    'Ticket Status',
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
                                    'Open',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 15.sp,
                                      fontFamily: AppFonts.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  SizedBox(height: 0.7.h),
                                  Text(
                                    'High Priority',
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

                          // 2. AMC Contract Card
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
                                    'AMC Contract',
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
                                    'AMC-GREW-1009',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 15.sp,
                                      fontFamily: AppFonts.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  SizedBox(height: 0.7.h),
                                  Text(
                                    'Active Contract',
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
                          // 3. Covered Asset Card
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
                                    'Covered Asset',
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
                                    'OT & Stretcher Bed Elevator (16 Passenger)',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 15.sp,
                                      fontFamily: AppFonts.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  SizedBox(height: 0.7.h),
                                  Text(
                                    'Elevator',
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

                          // 4. Assigned Tech Card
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
                                    'Assigned Tech',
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
                                    'Unassigned',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 15.sp,
                                      fontFamily: AppFonts.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  SizedBox(height: 0.7.h),
                                  Text(
                                    'Action Needed',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      fontFamily: AppFonts.semiBold,
                                      color: AppColors.warning,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 2.h),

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
                            // 1. Header Row: Message Icon + Issue Description
                            Row(
                              children: [
                                Icon(
                                  Icons.chat_outlined,
                                  size: 18.sp,
                                  color: AppColors.primary,
                                ),
                                SizedBox(width: 2.w),
                                Text(
                                  'Issue Description',
                                  style: TextStyle(
                                    fontSize: 15.sp,
                                    fontFamily: AppFonts.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: 1.5.h),

                            // 2. Description Inner Box
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.symmetric(
                                horizontal: 3.5.w,
                                vertical: 1.6.h,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceSecondary,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'Abc ......................................................................................................................................................',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  height: 1.4,
                                  fontFamily: AppFonts.regular,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 2.h),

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
                            // 1. Header Row: Wrench Icon + ASSIGNED TECHNICIAN + Optional "Assigned" Badge
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.build_outlined,
                                      size: 18.sp,
                                      color: AppColors.primary,
                                    ),
                                    SizedBox(width: 2.w),
                                    Text(
                                      'ASSIGNED TECHNICIAN',
                                      style: TextStyle(
                                        fontSize: 13.5.sp,
                                        fontFamily: AppFonts.bold,
                                        color: AppColors.textPrimary,
                                        letterSpacing: 0.4,
                                      ),
                                    ),
                                  ],
                                ),
                                if (assignedTechnician != null)
                                  Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 3.w,
                                      vertical: 0.45.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.successSurface,
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: AppColors.success.withOpacity(
                                          0.35,
                                        ),
                                        width: 1,
                                      ),
                                    ),
                                    child: Text(
                                      'Assigned',
                                      style: TextStyle(
                                        fontSize: 12.sp,
                                        fontFamily: AppFonts.semiBold,
                                        color: AppColors.success,
                                      ),
                                    ),
                                  ),
                              ],
                            ),

                            // 2A. STATE 1: UNASSIGNED VIEW (સ્ક્રીનશોટ 1 મુજબ)
                            if (assignedTechnician == null) ...[
                              SizedBox(height: 1.6.h),
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 4.w,
                                  vertical: 2.6.h,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceSecondary,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      height: 12.w,
                                      width: 12.w,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: AppColors.warningSurface,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        Icons.person_add_alt_1_outlined,
                                        size: 19.sp,
                                        color: AppColors.warning,
                                      ),
                                    ),
                                    SizedBox(height: 1.2.h),
                                    Text(
                                      'No technician assigned yet',
                                      style: TextStyle(
                                        fontSize: 13.5.sp,
                                        fontFamily: AppFonts.medium,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    SizedBox(height: 1.5.h),
                                    InkWell(
                                      onTap: _showAssignTechnicianDialog,
                                      borderRadius: BorderRadius.circular(25),
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 5.w,
                                          vertical: 1.1.h,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.primary,
                                          borderRadius: BorderRadius.circular(
                                            25,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: AppColors.primary
                                                  .withOpacity(0.25),
                                              blurRadius: 10,
                                              offset: const Offset(0, 4),
                                            ),
                                          ],
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.person_add_alt_1_outlined,
                                              size: 17.sp,
                                              color: AppColors.white,
                                            ),
                                            SizedBox(width: 2.w),
                                            Text(
                                              'Assign Technician',
                                              style: TextStyle(
                                                fontSize: 13.8.sp,
                                                fontFamily: AppFonts.semiBold,
                                                color: AppColors.white,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ]
                            // 2B. STATE 2: ASSIGNED VIEW (સ્ક્રીનશોટ 2 મુજબ)
                            else ...[
                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 1.4.h),
                                child: Divider(
                                  height: 1,
                                  thickness: 1,
                                  color: AppColors.border,
                                ),
                              ),

                              // Technician Square Avatar + Name + Phone
                              Row(
                                children: [
                                  Container(
                                    height: 12.5.w,
                                    width: 12.5.w,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: AppColors.primarySurface,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: AppColors.primary.withOpacity(
                                          0.25,
                                        ),
                                        width: 1,
                                      ),
                                    ),
                                    child: Text(
                                      (assignedTechnician!['name'] ?? 'T')[0]
                                          .toUpperCase(),
                                      style: TextStyle(
                                        fontSize: 17.sp,
                                        fontFamily: AppFonts.bold,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 3.2.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          assignedTechnician!['name'] ?? '',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 15.sp,
                                            fontFamily: AppFonts.bold,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        SizedBox(height: 0.35.h),
                                        Text(
                                          assignedTechnician!['phone'] ?? '',
                                          style: TextStyle(
                                            fontSize: 13.5.sp,
                                            fontFamily: AppFonts.medium,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),

                              SizedBox(height: 1.6.h),

                              // Assigned Date Info Bar
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 3.5.w,
                                  vertical: 1.2.h,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceSecondary,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppColors.border.withOpacity(0.7),
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.access_time_rounded,
                                      size: 16.5.sp,
                                      color: AppColors.textSecondary,
                                    ),
                                    SizedBox(width: 2.w),
                                    Text(
                                      'Assigned on ${assignedDate ?? 'December 1, 2026'}',
                                      style: TextStyle(
                                        fontSize: 13.sp,
                                        fontFamily: AppFonts.regular,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              SizedBox(height: 1.5.h),

                              // Reassign Technician Full-Width Outlined Button
                              InkWell(
                                onTap: _showAssignTechnicianDialog,
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.symmetric(
                                    vertical: 1.25.h,
                                  ),
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: AppColors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: AppColors.border,
                                      width: 1,
                                    ),
                                  ),
                                  child: Text(
                                    'Reassign Technician',
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontFamily: AppFonts.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      SizedBox(height: 2.h),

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
                            // 1. Header Row: Shield Icon + Connected Contract & Equipment
                            Row(
                              children: [
                                Icon(
                                  Icons.verified_user_outlined,
                                  size: 19.sp,
                                  color: AppColors.primary,
                                ),
                                SizedBox(width: 2.w),
                                Expanded(
                                  child: Text(
                                    'Connected Contract & Equipment',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 15.5.sp,
                                      fontFamily: AppFonts.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: 1.6.h),

                            // 2. Fixed Height Container (Max 3 Cards View + Inner Scrolling)
                            SizedBox(
                              height: connectedItemsList.length > 3
                                  ? 49.h
                                  : null,
                              child: ListView.builder(
                                shrinkWrap: connectedItemsList.length <= 3,
                                primary: false,
                                padding: EdgeInsets.zero,
                                itemCount: connectedItemsList.length,
                                itemBuilder: (context, index) {
                                  final item = connectedItemsList[index];
                                  final bool isEquipment =
                                      item['itemType'] == 'equipment';

                                  // CARD TYPE 1: EQUIPMENT CARD
                                  if (isEquipment) {
                                    return Container(
                                      width: double.infinity,
                                      margin: EdgeInsets.only(
                                        bottom:
                                            index ==
                                                connectedItemsList.length - 1
                                            ? 0
                                            : 1.4.h,
                                      ),
                                      padding: EdgeInsets.all(3.5.w),
                                      decoration: BoxDecoration(
                                        color: AppColors.surfaceSecondary,
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: AppColors.border,
                                          width: 1,
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          // Top Row: ELEVATOR + Schindler + Details Link
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Row(
                                                children: [
                                                  Container(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                          horizontal: 2.6.w,
                                                          vertical: 0.4.h,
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
                                                      item['category'] ?? '',
                                                      style: TextStyle(
                                                        fontSize: 11.5.sp,
                                                        fontFamily:
                                                            AppFonts.bold,
                                                        color:
                                                            AppColors.primary,
                                                        letterSpacing: 0.3,
                                                      ),
                                                    ),
                                                  ),
                                                  SizedBox(width: 2.w),
                                                  Container(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                          horizontal: 2.6.w,
                                                          vertical: 0.4.h,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color:
                                                          AppColors.borderLight,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            20,
                                                          ),
                                                    ),
                                                    child: Text(
                                                      item['brand'] ?? '',
                                                      style: TextStyle(
                                                        fontSize: 12.sp,
                                                        fontFamily:
                                                            AppFonts.semiBold,
                                                        color: AppColors
                                                            .textPrimary,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              InkWell(
                                                onTap: () {

                                                },
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                                child: Padding(
                                                  padding: EdgeInsets.symmetric(
                                                    horizontal: 1.w,
                                                    vertical: 0.2.h,
                                                  ),
                                                  child: Text(
                                                    'Equipment Details',
                                                    style: TextStyle(
                                                      fontSize: 13.sp,
                                                      fontFamily: AppFonts.bold,
                                                      color: AppColors.primary,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),

                                          SizedBox(height: 1.1.h),

                                          // Equipment Name
                                          Text(
                                            item['title'] ?? '',
                                            style: TextStyle(
                                              fontSize: 14.5.sp,
                                              height: 1.3,
                                              fontFamily: AppFonts.bold,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),

                                          SizedBox(height: 0.6.h),

                                          // Model & Serial No
                                          Text(
                                            item['modelSerial'] ?? '',
                                            style: TextStyle(
                                              fontSize: 12.8.sp,
                                              fontFamily: AppFonts.regular,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),

                                          SizedBox(height: 0.5.h),

                                          // Location
                                          Text(
                                            item['location'] ?? '',
                                            style: TextStyle(
                                              fontSize: 12.8.sp,
                                              height: 1.3,
                                              fontFamily: AppFonts.regular,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }

                                  return Container(
                                    width: double.infinity,
                                    margin: EdgeInsets.only(
                                      bottom:
                                          index == connectedItemsList.length - 1
                                          ? 0
                                          : 1.4.h,
                                    ),
                                    padding: EdgeInsets.all(3.5.w),
                                    decoration: BoxDecoration(
                                      color: AppColors.surfaceSecondary,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: AppColors.border,
                                        width: 1,
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        // Top Row: AMC + Comprehensive + Active + View Link
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Row(
                                                children: [
                                                  Container(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                          horizontal: 2.5.w,
                                                          vertical: 0.4.h,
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
                                                      item['tag'] ?? 'AMC',
                                                      style: TextStyle(
                                                        fontSize: 11.5.sp,
                                                        fontFamily:
                                                            AppFonts.bold,
                                                        color:
                                                            AppColors.primary,
                                                      ),
                                                    ),
                                                  ),
                                                  SizedBox(width: 2.w),
                                                  Flexible(
                                                    child: Text(
                                                      item['planType'] ?? '',
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: TextStyle(
                                                        fontSize: 13.sp,
                                                        fontFamily:
                                                            AppFonts.medium,
                                                        color: AppColors
                                                            .textSecondary,
                                                      ),
                                                    ),
                                                  ),
                                                  SizedBox(width: 2.w),
                                                  Container(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                          horizontal: 2.6.w,
                                                          vertical: 0.4.h,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: AppColors
                                                          .successSurface,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            20,
                                                          ),
                                                    ),
                                                    child: Text(
                                                      item['status'] ??
                                                          'Active',
                                                      style: TextStyle(
                                                        fontSize: 11.8.sp,
                                                        fontFamily:
                                                            AppFonts.semiBold,
                                                        color:
                                                            AppColors.success,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            SizedBox(width: 2.w),
                                            InkWell(
                                              onTap: () {
                                                Get.to(()=> AmcContractsDetails());
                                              },
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                              child: Padding(
                                                padding: EdgeInsets.symmetric(
                                                  horizontal: 1.w,
                                                  vertical: 0.2.h,
                                                ),
                                                child: Text(
                                                  'View Full Contract',
                                                  style: TextStyle(
                                                    fontSize: 13.sp,
                                                    fontFamily: AppFonts.bold,
                                                    color: AppColors.primary,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),

                                        SizedBox(height: 1.h),

                                        // AMC Contract Code
                                        Text(
                                          item['contractNo'] ?? '',
                                          style: TextStyle(
                                            fontSize: 14.5.sp,
                                            fontFamily: AppFonts.bold,
                                            color: AppColors.textPrimary,
                                            letterSpacing: 0.3,
                                          ),
                                        ),

                                        SizedBox(height: 0.6.h),

                                        // Date Range, Frequency & Visits
                                        Text(
                                          item['scheduleInfo'] ?? '',
                                          style: TextStyle(
                                            fontSize: 12.8.sp,
                                            height: 1.35,
                                            fontFamily: AppFonts.regular,
                                            color: AppColors.textSecondary,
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
                      SizedBox(height: 2.h),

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
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Shree Ram Hospital & Trauma Centre',
                                        style: TextStyle(
                                          fontSize: 15.5.sp,
                                          height: 1.3,
                                          fontFamily: AppFonts.bold,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      SizedBox(height: 0.5.h),
                                      Text(
                                        'CORPORATE CLIENT',
                                        style: TextStyle(
                                          fontSize: 11.8.sp,
                                          fontFamily: AppFonts.semiBold,
                                          color: AppColors.textSecondary,
                                          letterSpacing: 0.4,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                SizedBox(width: 2.5.w),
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
                                    'RAJKOT',
                                    style: TextStyle(
                                      fontSize: 11.8.sp,
                                      fontFamily: AppFonts.bold,
                                      color: AppColors.primary,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: 1.6.h),

                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.symmetric(
                                horizontal: 3.5.w,
                                vertical: 1.5.h,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceSecondary,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          'Ramesh Patel',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 14.sp,
                                            fontFamily: AppFonts.medium,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 2.w),
                                      InkWell(
                                        onTap: () {
                                          // Call client action
                                        },
                                        borderRadius: BorderRadius.circular(6),
                                        child: Text(
                                          '9825012345',
                                          style: TextStyle(
                                            fontSize: 14.5.sp,
                                            fontFamily: AppFonts.bold,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  SizedBox(height: 0.8.h),

                                  Text(
                                    'contact@shreeramhospital.com',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 13.5.sp,
                                      fontFamily: AppFonts.regular,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),

                                  Padding(
                                    padding: EdgeInsets.symmetric(
                                      vertical: 1.1.h,
                                    ),
                                    child: Divider(
                                      height: 1,
                                      thickness: 1,
                                      color: AppColors.border,
                                    ),
                                  ),

                                  // Full Address
                                  Text(
                                    'Near Ring Road, Kalawad Road, Opp. Crystal Mall, Rajkot, Gujarat, 360005',
                                    style: TextStyle(
                                      fontSize: 13.5.sp,
                                      height: 1.4,
                                      fontFamily: AppFonts.regular,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            SizedBox(height: 1.6.h),

                            InkWell(
                              onTap: () {
                                // Open Google Maps location logic
                              },
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 3.8.w,
                                  vertical: 1.1.h,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.primarySurface.withOpacity(
                                    0.85,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppColors.primary.withOpacity(0.18),
                                    width: 1,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.map_outlined,
                                      size: 17.5.sp,
                                      color: AppColors.primary,
                                    ),
                                    SizedBox(width: 2.w),
                                    Text(
                                      'Open in Google Maps',
                                      style: TextStyle(
                                        fontSize: 13.5.sp,
                                        fontFamily: AppFonts.semiBold,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ],
                                ),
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

  Map<String, String>? assignedTechnician;
  String? assignedDate;

  final List<Map<String, String>> techniciansList = [
    {
      'name': 'Haresh Vaghela',
      'phone': '9909011223',
      'role': 'Field Service Engineer',
    },
    {
      'name': 'Mahesh Makwana',
      'phone': '9727033445',
      'role': 'Senior Elevator Technician',
    },
    {
      'name': 'Kiran Solanki',
      'phone': '9825098765',
      'role': 'HVAC & Maintenance Specialist',
    },
  ];

  void _showAssignTechnicianDialog() {
    Map<String, String>? tempTech = assignedTechnician ?? techniciansList[0];

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: AppColors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              insetPadding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Padding(
                padding: EdgeInsets.all(4.5.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          assignedTechnician == null
                              ? 'Assign Technician'
                              : 'Reassign Technician',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontFamily: AppFonts.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pop(dialogContext),
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.close_rounded,
                              size: 18.sp,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 2.h),
                    CustomDropdown<Map<String, String>>(
                      label: 'Select Technician *',
                      hintText: 'Choose technician...',
                      value: tempTech,
                      items: techniciansList,
                      itemLabel: (t) => '${t['name']} (${t['phone']})',
                      isSearch: true,
                      onChanged: (val) {
                        setDialogState(() {
                          tempTech = val;
                        });
                      },
                    ),
                    SizedBox(height: 2.5.h),
                    Row(
                      children: [
                        Expanded(
                          child: CustomButton(
                            text: 'Cancel',
                            height: 5.h,
                            fontSize: 14.sp,
                            isOutlined: true,
                            onPressed: () => Navigator.pop(dialogContext),
                          ),
                        ),
                        SizedBox(width: 3.w),
                        Expanded(
                          child: CustomButton(
                            text: 'Confirm',
                            height: 5.h,
                            fontSize: 14.sp,
                            onPressed: () {
                              if (tempTech != null) {
                                setState(() {
                                  assignedTechnician = tempTech;
                                  assignedDate = 'December 1, 2026';
                                });
                              }
                              Navigator.pop(dialogContext);
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  final List<Map<String, dynamic>> connectedItemsList = [
    {
      'itemType': 'equipment',
      'category': 'ELEVATOR',
      'brand': 'Schindler',
      'title': 'OT & Stretcher Bed Elevator (16 Passenger)',
      'modelSerial': 'Model: SCH-5500-MED • S/N: SN-SCH-2024-8841',
      'location': 'Block A - Near Emergency Ward, Ground to 5th Floor',
    },
    {
      'itemType': 'amc',
      'tag': 'AMC',
      'planType': 'Comprehensive',
      'status': 'Active',
      'contractNo': 'AMC-GREW-1009',
      'scheduleInfo': 'Sep 1, 2026 - Sep 1, 2027 • Quarterly • 4 Visits',
    },
    {
      'itemType': 'equipment',
      'category': 'HVAC',
      'brand': 'Daikin',
      'title': 'Daikin VRV IV Central AC Plant',
      'modelSerial': 'Model: RXYQ24TY1 • S/N: DK-VRV-99214A',
      'location': 'Terrace Floor - Main Chiller Plant Room',
    },
    {
      'itemType': 'amc',
      'tag': 'AMC',
      'planType': 'Non-Comprehensive',
      'status': 'Active',
      'contractNo': 'AMC-GREW-1010',
      'scheduleInfo': 'Oct 15, 2026 - Oct 15, 2027 • Monthly • 12 Visits',
    },
  ];
}
