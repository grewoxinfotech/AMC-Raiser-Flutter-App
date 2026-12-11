import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:raiser_amc/core/utils/custom_app_bar.dart';
import 'package:raiser_amc/core/utils/custom_bottom_bar.dart';
import 'package:raiser_amc/core/utils/custom_side_drawer.dart';
import 'package:raiser_amc/ui/company_profile/view/personal_information.dart';
import 'package:raiser_amc/ui/complaints/view/complaints_details.dart';
import 'package:raiser_amc/ui/complaints/view/complaints_list.dart';
import 'package:raiser_amc/ui/home_screen/controller/home_controller.dart';
import 'package:raiser_amc/ui/service_visits/view/service_visits_details.dart';
import 'package:raiser_amc/ui/service_visits/view/service_visits_list.dart';
import 'package:sizer/sizer.dart';

class TechnicianHomeScreen extends StatefulWidget {
  const TechnicianHomeScreen({super.key});

  @override
  State<TechnicianHomeScreen> createState() => _TechnicianHomeScreenState();
}

class _TechnicianHomeScreenState extends State<TechnicianHomeScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late final HomeController homeController;

  @override
  void initState() {
    super.initState();
    homeController = Get.isRegistered<HomeController>()
        ? Get.find<HomeController>()
        : Get.put(HomeController());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (homeController.technicianHomeData.value == null &&
          !homeController.isLoading.value) {
        homeController.getTechnicianHomeData();
      }
    });
  }

  String _formatVisitDate(String? rawDate) {
    if (rawDate == null || rawDate.trim().isEmpty) return '-';
    final parsed = DateTime.tryParse(rawDate);
    if (parsed == null) return rawDate;
    return DateFormat('MMM d, yyyy, h:mm a').format(parsed.toLocal());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      key: _scaffoldKey,
      drawer: CustomSideDrawer(activeMenuId: 'dashboard'),
      bottomNavigationBar: const CustomBottomBar(
        selected: 0,
      ),
      body: Stack(
        children: [
          Column(
            children: [
              SizedBox(height: 6.h),

              CustomAppBar(
                title: "Raiser AMC",
                subtitle: "Grevox Infotech",
                isBack: false,
                isMenu: true,
                isRightMenu: false,
                showProfile: true,
                onMenuTap: () {
                  _scaffoldKey.currentState?.openDrawer();
                },
                onRightMenuTap: () {
                  _scaffoldKey.currentState?.openDrawer();
                },
                onProfileTap: () {
                  Get.to(() => const PersonalInformation());
                },
              ),

              SizedBox(height: 2.h),

              Expanded(
                child: RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () => homeController.getTechnicianHomeData(),
                  child: Obx(() {
                    final data = homeController.technicianHomeData.value?.data;
                    final recentComplaints = data?.recentComplaints ?? [];
                    final recentVisits = data?.recentVisits ?? [];

                    return SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.only(bottom: 3.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 1. KPI Cards Row
                          Row(
                            children: [
                              // VISITS TODAY CARD
                              Expanded(
                                child: Container(
                                  padding: EdgeInsets.all(3.5.w),
                                  decoration: BoxDecoration(
                                    color: AppColors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: AppColors.border,
                                      width: 1,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.white,
                                        blurRadius: 6,
                                        offset: const Offset(-2, -2),
                                      ),
                                      BoxShadow(
                                        color: AppColors.textPrimary
                                            .withValues(alpha: 0.05),
                                        blurRadius: 12,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'VISITS TODAY',
                                              style: TextStyle(
                                                fontSize: 14.sp,
                                                fontFamily: AppFonts.bold,
                                                color: AppColors.textSecondary,
                                                letterSpacing: 0.4,
                                              ),
                                            ),
                                            SizedBox(height: 0.8.h),
                                            Text(
                                              '${data?.todayVisits ?? 0}',
                                              style: TextStyle(
                                                fontSize: 18.sp,
                                                fontFamily: AppFonts.bold,
                                                color: AppColors.textPrimary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        height: 10.5.w,
                                        width: 10.5.w,
                                        decoration: BoxDecoration(
                                          color: AppColors.primary,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        alignment: Alignment.center,
                                        child: Icon(
                                          Icons.calendar_today_outlined,
                                          color: AppColors.white,
                                          size: 17.sp,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              SizedBox(width: 3.w),

                              // PENDING COMPLAINTS CARD
                              Expanded(
                                child: Container(
                                  padding: EdgeInsets.all(3.5.w),
                                  decoration: BoxDecoration(
                                    color: AppColors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: AppColors.border,
                                      width: 1,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.white,
                                        blurRadius: 6,
                                        offset: const Offset(-2, -2),
                                      ),
                                      BoxShadow(
                                        color: AppColors.textPrimary
                                            .withValues(alpha: 0.05),
                                        blurRadius: 12,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'PENDING\nCOMPLAINTS',
                                              style: TextStyle(
                                                fontSize: 14.sp,
                                                fontFamily: AppFonts.bold,
                                                color: AppColors.textSecondary,
                                                letterSpacing: 0.3,
                                                height: 1.25,
                                              ),
                                            ),
                                            SizedBox(height: 0.5.h),
                                            Text(
                                              '${data?.pendingComplaints ?? 0}',
                                              style: TextStyle(
                                                fontSize: 18.sp,
                                                fontFamily: AppFonts.bold,
                                                color: AppColors.textPrimary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Container(
                                        height: 10.5.w,
                                        width: 10.5.w,
                                        decoration: BoxDecoration(
                                          color: AppColors.warning,
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        alignment: Alignment.center,
                                        child: Icon(
                                          Icons.error_outline_rounded,
                                          color: AppColors.white,
                                          size: 18.sp,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: 1.5.h),

                          // 2. Total Pending Visits Card
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(3.5.w),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppColors.border,
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.white,
                                  blurRadius: 6,
                                  offset: const Offset(-2, -2),
                                ),
                                BoxShadow(
                                  color: AppColors.textPrimary
                                      .withValues(alpha: 0.05),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'TOTAL PENDING VISITS',
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontFamily: AppFonts.bold,
                                        color: AppColors.textSecondary,
                                        letterSpacing: 0.4,
                                      ),
                                    ),
                                    SizedBox(height: 0.6.h),
                                    Text(
                                      '${data?.totalPendingVisits ?? 0}',
                                      style: TextStyle(
                                        fontSize: 18.sp,
                                        fontFamily: AppFonts.bold,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                                Container(
                                  height: 10.5.w,
                                  width: 10.5.w,
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  alignment: Alignment.center,
                                  child: Icon(
                                    Icons.access_time_rounded,
                                    color: AppColors.white,
                                    size: 18.sp,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: 2.h),

                          // 3. Assigned Complaints Card
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(3.8.w),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: AppColors.border,
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.white,
                                  blurRadius: 8,
                                  offset: const Offset(-3, -3),
                                ),
                                BoxShadow(
                                  color: AppColors.textPrimary
                                      .withValues(alpha: 0.06),
                                  blurRadius: 18,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.error_outline_rounded,
                                      color: AppColors.primary,
                                      size: 18.sp,
                                    ),
                                    SizedBox(width: 2.w),
                                    Expanded(
                                      child: Text(
                                        'Assigned Complaints',
                                        style: TextStyle(
                                          fontSize: 15.sp,
                                          fontFamily: AppFonts.bold,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    InkWell(
                                      onTap: () {
                                        Get.to(() => const ComplaintsList());
                                      },
                                      borderRadius: BorderRadius.circular(6),
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 1.5.w,
                                          vertical: 0.4.h,
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              'View All',
                                              style: TextStyle(
                                                fontSize: 13.5.sp,
                                                fontFamily: AppFonts.bold,
                                                color: AppColors.primary,
                                              ),
                                            ),
                                            SizedBox(width: 1.w),
                                            Icon(
                                              Icons.arrow_forward_rounded,
                                              color: AppColors.primary,
                                              size: 15.sp,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                SizedBox(height: 1.5.h),

                                if (recentComplaints.isEmpty)
                                  Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.all(3.4.w),
                                    decoration: BoxDecoration(
                                      color: AppColors.background,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: AppColors.border,
                                      ),
                                    ),
                                    child: Text(
                                      'No assigned complaints found.',
                                      style: TextStyle(
                                        fontSize: 12.5.sp,
                                        fontFamily: AppFonts.regular,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  )
                                else if (recentComplaints.length > 3)
                                  SizedBox(
                                    height: 33.h,
                                    child: ListView.separated(
                                      physics: const BouncingScrollPhysics(),
                                      padding: EdgeInsets.zero,
                                      itemCount: recentComplaints.length,
                                      separatorBuilder: (context, index) =>
                                          SizedBox(height: 1.2.h),
                                      itemBuilder: (context, index) {
                                        final complaint =
                                            recentComplaints[index];
                                        return _buildComplaintCardItem(
                                            complaint);
                                      },
                                    ),
                                  )
                                else
                                  ListView.separated(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    padding: EdgeInsets.zero,
                                    itemCount: recentComplaints.length,
                                    separatorBuilder: (context, index) =>
                                        SizedBox(height: 1.2.h),
                                    itemBuilder: (context, index) {
                                      final complaint =
                                          recentComplaints[index];
                                      return _buildComplaintCardItem(
                                          complaint);
                                    },
                                  ),
                              ],
                            ),
                          ),

                          SizedBox(height: 2.h),

                          // 4. My Service Visits Card
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(3.8.w),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: AppColors.border,
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.white,
                                  blurRadius: 8,
                                  offset: const Offset(-3, -3),
                                ),
                                BoxShadow(
                                  color: AppColors.textPrimary
                                      .withValues(alpha: 0.06),
                                  blurRadius: 18,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.calendar_today_outlined,
                                      color: AppColors.primary,
                                      size: 18.sp,
                                    ),
                                    SizedBox(width: 2.w),
                                    Expanded(
                                      child: Text(
                                        'My Service Visits',
                                        style: TextStyle(
                                          fontSize: 15.sp,
                                          fontFamily: AppFonts.bold,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    InkWell(
                                      onTap: () {
                                        Get.to(() => const ServiceVisitsList());
                                      },
                                      borderRadius: BorderRadius.circular(6),
                                      child: Padding(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 1.5.w,
                                          vertical: 0.4.h,
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              'View All',
                                              style: TextStyle(
                                                fontSize: 13.5.sp,
                                                fontFamily: AppFonts.bold,
                                                color: AppColors.primary,
                                              ),
                                            ),
                                            SizedBox(width: 1.w),
                                            Icon(
                                              Icons.arrow_forward_rounded,
                                              color: AppColors.primary,
                                              size: 15.sp,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                SizedBox(height: 1.5.h),

                                if (recentVisits.isEmpty)
                                  Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.all(3.4.w),
                                    decoration: BoxDecoration(
                                      color: AppColors.background,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: AppColors.border,
                                      ),
                                    ),
                                    child: Text(
                                      'No service visits found.',
                                      style: TextStyle(
                                        fontSize: 12.5.sp,
                                        fontFamily: AppFonts.regular,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  )
                                else if (recentVisits.length > 3)
                                  SizedBox(
                                    height: 32.h,
                                    child: ListView.separated(
                                      physics: const BouncingScrollPhysics(),
                                      padding: EdgeInsets.zero,
                                      itemCount: recentVisits.length,
                                      separatorBuilder: (context, index) =>
                                          SizedBox(height: 1.2.h),
                                      itemBuilder: (context, index) {
                                        final visit = recentVisits[index];
                                        return _buildVisitCardItem(visit);
                                      },
                                    ),
                                  )
                                else
                                  ListView.separated(
                                    shrinkWrap: true,
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    padding: EdgeInsets.zero,
                                    itemCount: recentVisits.length,
                                    separatorBuilder: (context, index) =>
                                        SizedBox(height: 1.2.h),
                                    itemBuilder: (context, index) {
                                      final visit = recentVisits[index];
                                      return _buildVisitCardItem(visit);
                                    },
                                  ),
                              ],
                            ),
                          ),

                          SizedBox(height: 2.h),

                          // 5. Work Schedule Info
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(3.8.w),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: AppColors.border,
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.white,
                                  blurRadius: 8,
                                  offset: const Offset(-3, -3),
                                ),
                                BoxShadow(
                                  color: AppColors.textPrimary
                                      .withValues(alpha: 0.06),
                                  blurRadius: 18,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.location_on_outlined,
                                      color: Colors.red.shade600,
                                      size: 18.sp,
                                    ),
                                    SizedBox(width: 2.w),
                                    Expanded(
                                      child: Text(
                                        'Work Schedule',
                                        style: TextStyle(
                                          fontSize: 15.sp,
                                          fontFamily: AppFonts.bold,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    InkWell(
                                      onTap: () {
                                        Get.to(() => const ServiceVisitsList());
                                      },
                                      child: Text(
                                        'View All Visits',
                                        style: TextStyle(
                                          fontSize: 13.sp,
                                          fontFamily: AppFonts.bold,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                SizedBox(height: 1.5.h),

                                Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 3.5.w,
                                    vertical: 2.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.background,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: AppColors.border,
                                      width: 1,
                                    ),
                                  ),
                                  child: Text(
                                    'Use the Service Visits section to see detailed locations and customer details for your assigned tasks.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 12.5.sp,
                                      fontFamily: AppFonts.regular,
                                      color: AppColors.textSecondary,
                                      height: 1.4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: 2.h),

                          // 6. Quick Tools Card
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(3.8.w),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: AppColors.border,
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.white,
                                  blurRadius: 8,
                                  offset: const Offset(-3, -3),
                                ),
                                BoxShadow(
                                  color: AppColors.textPrimary
                                      .withValues(alpha: 0.06),
                                  blurRadius: 18,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.search_rounded,
                                      color: AppColors.success,
                                      size: 18.sp,
                                    ),
                                    SizedBox(width: 2.w),
                                    Text(
                                      'Quick Tools',
                                      style: TextStyle(
                                        fontSize: 15.sp,
                                        fontFamily: AppFonts.bold,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),

                                SizedBox(height: 1.5.h),

                                InkWell(
                                  onTap: () {
                                    Get.to(() => const ServiceVisitsList());
                                  },
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 3.5.w,
                                      vertical: 1.4.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.success
                                          .withValues(alpha: 0.09),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: AppColors.success
                                            .withValues(alpha: 0.25),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.check_circle_outline_rounded,
                                          color: AppColors.success,
                                          size: 18.sp,
                                        ),
                                        SizedBox(width: 2.5.w),
                                        Expanded(
                                          child: Text(
                                            'Verify Equipment',
                                            style: TextStyle(
                                              fontSize: 14.sp,
                                              fontFamily: AppFonts.bold,
                                              color: AppColors.success,
                                            ),
                                          ),
                                        ),
                                        Icon(
                                          Icons.arrow_forward_rounded,
                                          color: AppColors.success,
                                          size: 16.sp,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                SizedBox(height: 1.2.h),

                                // Recent Issues Tile
                                InkWell(
                                  onTap: () {
                                    Get.to(() => const ComplaintsList());
                                  },
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 3.5.w,
                                      vertical: 1.4.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.secondarySurface,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: AppColors.primary
                                            .withValues(alpha: 0.2),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.error_outline_rounded,
                                          color: AppColors.primary,
                                          size: 18.sp,
                                        ),
                                        SizedBox(width: 2.5.w),
                                        Expanded(
                                          child: Text(
                                            'Recent Issues',
                                            style: TextStyle(
                                              fontSize: 14.sp,
                                              fontFamily: AppFonts.bold,
                                              color: AppColors.primary,
                                            ),
                                          ),
                                        ),
                                        Icon(
                                          Icons.arrow_forward_rounded,
                                          color: AppColors.primary,
                                          size: 16.sp,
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
                    );
                  }),
                ),
              ),
            ],
          ).paddingSymmetric(horizontal: 4.w, vertical: 1.h),
        ],
      ),
    );
  }

  Widget _buildComplaintCardItem(dynamic complaint) {
    final status = complaint.status ?? '';
    final isResolved = status.toLowerCase() == 'completed' ||
        status.toLowerCase() == 'resolved' ||
        status.toLowerCase() == 'closed';

    return InkWell(
      onTap: () {
        if (complaint.id != null) {
          Get.to(() => ComplaintsDetails(complaintId: complaint.id));
        } else {
          Get.to(() => const ComplaintsList());
        }
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(3.4.w),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.border,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  complaint.ticketNumber ?? '-',
                  style: TextStyle(
                    fontSize: 13.5.sp,
                    fontFamily: AppFonts.bold,
                    color: AppColors.primary,
                  ),
                ),
                SizedBox(width: 2.w),
                Expanded(
                  child: Text(
                    complaint.client?.name ?? '-',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5.sp,
                      fontFamily: AppFonts.semiBold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                SizedBox(width: 2.w),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 2.6.w,
                    vertical: 0.35.h,
                  ),
                  decoration: BoxDecoration(
                    color: isResolved
                        ? AppColors.success.withValues(alpha: 0.14)
                        : AppColors.secondarySurface,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status.isEmpty ? '-' : status,
                    style: TextStyle(
                      fontSize: 11.5.sp,
                      fontFamily: AppFonts.bold,
                      color: isResolved
                          ? AppColors.success
                          : AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 0.8.h),
            Text(
              complaint.issueDescription ?? '-',
              style: TextStyle(
                fontSize: 12.5.sp,
                fontFamily: AppFonts.regular,
                color: AppColors.textSecondary,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVisitCardItem(dynamic visit) {
    final status = visit.status ?? '';
    final bool isCompleted = status.toLowerCase() == 'completed';

    return InkWell(
      onTap: () {
        if (visit.id != null) {
          Get.to(() => ServiceVisitsDetails(visitId: visit.id));
        } else {
          Get.to(() => const ServiceVisitsList());
        }
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(3.4.w),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.border,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    text: TextSpan(
                      text: '#${visit.id ?? '-'} ',
                      style: TextStyle(
                        fontSize: 13.5.sp,
                        fontFamily: AppFonts.bold,
                        color: AppColors.primary,
                      ),
                      children: [
                        TextSpan(
                          text: '${visit.visitType ?? ''} ',
                          style: TextStyle(
                            fontSize: 13.5.sp,
                            fontFamily: AppFonts.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        TextSpan(
                          text: visit.amc?.client?.name ?? '-',
                          style: TextStyle(
                            fontSize: 13.5.sp,
                            fontFamily: AppFonts.semiBold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 0.6.h),
                  Text(
                    '${_formatVisitDate(visit.scheduledDate)} • ${visit.amc?.contractNumber ?? '-'}',
                    style: TextStyle(
                      fontSize: 12.sp,
                      fontFamily: AppFonts.regular,
                      color: AppColors.textSecondary,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(width: 2.5.w),

            Container(
              padding: EdgeInsets.symmetric(
                horizontal: 2.8.w,
                vertical: 0.45.h,
              ),
              decoration: BoxDecoration(
                color: isCompleted
                    ? AppColors.success.withValues(alpha: 0.14)
                    : AppColors.secondarySurface,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                status.isEmpty ? '-' : status,
                style: TextStyle(
                  fontSize: 11.5.sp,
                  fontFamily: AppFonts.bold,
                  color: isCompleted
                      ? AppColors.success
                      : AppColors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
