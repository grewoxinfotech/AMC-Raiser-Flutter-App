import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:raiser_amc/core/storage/store_user_data.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:raiser_amc/core/utils/custom_app_bar.dart';
import 'package:raiser_amc/core/utils/custom_bottom_bar.dart';
import 'package:raiser_amc/core/utils/custom_button.dart';
import 'package:raiser_amc/core/utils/custom_side_drawer.dart';
import 'package:raiser_amc/ui/amc_contracts/view/amc_contracts_list.dart';
import 'package:raiser_amc/ui/company_profile/controller/profile_controller.dart';
import 'package:raiser_amc/ui/company_profile/view/personal_information.dart';
import 'package:raiser_amc/ui/complaints/view/complaints_list.dart';
import 'package:raiser_amc/ui/complaints/view/create_update_complaint.dart';
import 'package:raiser_amc/ui/home_screen/controller/home_controller.dart';
import 'package:raiser_amc/ui/invoices/view/invoice_list.dart';
import 'package:raiser_amc/ui/service_visits/view/service_visits_list.dart';
import 'package:sizer/sizer.dart';

class ClientHomeScreen extends StatefulWidget {
  const ClientHomeScreen({super.key});

  @override
  State<ClientHomeScreen> createState() => _ClientHomeScreenState();
}

class _ClientHomeScreenState extends State<ClientHomeScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  late final HomeController homeController;
  late final ProfileController profileController;
  String _cachedUserName = '';

  @override
  void initState() {
    super.initState();
    homeController = Get.isRegistered<HomeController>()
        ? Get.find<HomeController>()
        : Get.put(HomeController());
    profileController = Get.isRegistered<ProfileController>()
        ? Get.find<ProfileController>()
        : Get.put(ProfileController());

    SaveDataLocal.getUserName().then((name) {
      if (mounted && name != null && name.trim().isNotEmpty) {
        setState(() => _cachedUserName = name.trim());
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (homeController.clientHomeData.value == null &&
          !homeController.isLoading.value) {
        homeController.getClientHomeData();
      }
      if (profileController.technicianProfile.value == null &&
          !profileController.isLoading.value) {
        profileController.fetchTechnicianProfile(showLoader: false);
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
      bottomNavigationBar: CustomBottomBar(selected: 0,),
      body: Stack(
        children: [
          Column(
            children: [
              SizedBox(height: 6.h),

              CustomAppBar(
                title: "Raiser AMC",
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
                  onRefresh: () => homeController.getClientHomeData(),
                  child: Obx(() {
                    final data = homeController.clientHomeData.value?.data;
                    final recentComplaints = data?.recentComplaints ?? [];
                    final recentVisits = data?.recentVisits ?? [];
                    final int pendingInvoices =
                        (data?.invoices?.pending ?? 0) +
                        (data?.invoices?.overdue ?? 0);

                    final String apiName =
                        (profileController.technicianProfile.value?.name ?? '')
                            .trim();
                    final String displayName = apiName.isNotEmpty
                        ? apiName
                        : (_cachedUserName.isNotEmpty
                              ? _cachedUserName
                              : 'Client');

                    return SingleChildScrollView(
                      padding: EdgeInsets.only(bottom: 3.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // =========================================================
                          // 1. WELCOME BANNER CARD + RAISE A COMPLAINT CTA
                          // =========================================================
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(4.w),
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
                                  color: AppColors.textPrimary.withValues(
                                    alpha: 0.06,
                                  ),
                                  blurRadius: 18,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Hello, $displayName!',
                                  style: TextStyle(
                                    fontSize: 16.5.sp,
                                    fontFamily: AppFonts.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                SizedBox(height: 0.5.h),
                                Text(
                                  'Welcome to your property maintenance portal.',
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    fontFamily: AppFonts.regular,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                SizedBox(height: 1.8.h),
                                CustomButton(
                                  text: 'Raise a Complaint',
                                  onPressed: () {
                                    Get.to(()=> CreateUpdateComplaint());
                                  },
                                  height: 5.h,
                                  fontSize: 15.sp,
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: 1.8.h),

                          // =========================================================
                          // 2. KPI GRID ROW 1: ACTIVE AMCS & OPEN COMPLAINTS
                          // =========================================================
                          Row(
                            children: [
                              // ACTIVE AMCS CARD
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
                                        color: AppColors.textPrimary.withValues(
                                          alpha: 0.05,
                                        ),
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
                                              'ACTIVE AMCS',
                                              style: TextStyle(
                                                fontSize: 14.sp,
                                                fontFamily: AppFonts.bold,
                                                color: AppColors.textSecondary,
                                                letterSpacing: 0.4,
                                              ),
                                            ),
                                            SizedBox(height: 0.8.h),
                                            Text(
                                              '${data?.activeAMCs ?? 0}',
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
                                          color: AppColors.success,
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        alignment: Alignment.center,
                                        child: Icon(
                                          Icons.verified_user_outlined,
                                          color: AppColors.white,
                                          size: 18.sp,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              SizedBox(width: 3.w),

                              // OPEN COMPLAINTS CARD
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
                                        color: AppColors.textPrimary.withValues(
                                          alpha: 0.05,
                                        ),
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
                                              'OPEN\nCOMPLAINTS',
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
                                              '${data?.openComplaints ?? 0}',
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
                                          color: Colors.amber,
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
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

                          // =========================================================
                          // 3. PENDING INVOICES FULL-WIDTH CARD
                          // =========================================================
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
                                  color: AppColors.textPrimary.withValues(
                                    alpha: 0.05,
                                  ),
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
                                      'PENDING INVOICES',
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontFamily: AppFonts.bold,
                                        color: AppColors.textSecondary,
                                        letterSpacing: 0.4,
                                      ),
                                    ),
                                    SizedBox(height: 0.6.h),
                                    Text(
                                      '$pendingInvoices',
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
                                    Icons.description_outlined,
                                    color: AppColors.white,
                                    size: 18.sp,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: 2.h),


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
                                  color: AppColors.textPrimary.withValues(
                                    alpha: 0.06,
                                  ),
                                  blurRadius: 18,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Header
                                Row(
                                  children: [
                                    Icon(
                                      Icons.error_outline_rounded,
                                      color: AppColors.danger,
                                      size: 20.sp,
                                    ),
                                    SizedBox(width: 2.w),
                                    Expanded(
                                      child: Text(
                                        'My Recent Complaints',
                                        style: TextStyle(
                                          fontSize: 15.sp,
                                          fontFamily: AppFonts.bold,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    InkWell(
                                      onTap: () {
                                        Get.to(()=> ComplaintsList());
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

                                // Complaints List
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
                                      'No recent complaints found.',
                                      style: TextStyle(
                                        fontSize: 15.sp,
                                        fontFamily: AppFonts.bold,
                                        color: AppColors.textPrimary,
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
                                        final item = recentComplaints[index];
                                        final String status = item.status ?? '';
                                        final bool isResolved =
                                            status.toLowerCase() == 'resolved' ||
                                            status.toLowerCase() == 'completed' ||
                                            status.toLowerCase() == 'closed';

                                        return Container(
                                          width: double.infinity,
                                          padding: EdgeInsets.all(3.4.w),
                                          decoration: BoxDecoration(
                                            color: AppColors.background,
                                            borderRadius: BorderRadius.circular(
                                              14,
                                            ),
                                            border: Border.all(
                                              color: AppColors.border,
                                            ),
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: RichText(
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      text: TextSpan(
                                                        text:
                                                            '${item.ticketNumber ?? '-'} ',
                                                        style: TextStyle(
                                                          fontSize: 14.sp,
                                                          fontFamily:
                                                              AppFonts.bold,
                                                          color:
                                                              AppColors.primary,
                                                        ),
                                                        children: [
                                                          TextSpan(
                                                            text:
                                                                item
                                                                    .amc
                                                                    ?.equipment
                                                                    ?.name ??
                                                                '',
                                                            style: TextStyle(
                                                              fontSize: 14.sp,
                                                              fontFamily: AppFonts
                                                                  .semiBold,
                                                              color: AppColors
                                                                  .textPrimary,
                                                            ),
                                                          ),
                                                        ],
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
                                                          ? AppColors.success
                                                                .withValues(
                                                                  alpha: 0.14,
                                                                )
                                                          : AppColors
                                                                .secondarySurface,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            20,
                                                          ),
                                                    ),
                                                    child: Text(
                                                      status.isEmpty
                                                          ? '-'
                                                          : status,
                                                      style: TextStyle(
                                                        fontSize: 13.sp,
                                                        fontFamily: AppFonts.bold,
                                                        color: isResolved
                                                            ? AppColors.success
                                                            : AppColors.primary,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              SizedBox(height: 0.7.h),
                                              Text(
                                                item.issueDescription ?? '-',
                                                style: TextStyle(
                                                  fontSize: 14.sp,
                                                  fontFamily: AppFonts.regular,
                                                  color: AppColors.textSecondary,
                                                  height: 1.35,
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                  )
                                else
                                  ListView.separated(
                                    shrinkWrap: true,

                                    padding: EdgeInsets.zero,
                                    itemCount: recentComplaints.length,
                                    separatorBuilder: (context, index) =>
                                        SizedBox(height: 1.2.h),
                                    itemBuilder: (context, index) {
                                      final item = recentComplaints[index];
                                      final String status = item.status ?? '';
                                      final bool isResolved =
                                          status.toLowerCase() == 'resolved' ||
                                          status.toLowerCase() == 'completed' ||
                                          status.toLowerCase() == 'closed';

                                      return Container(
                                        width: double.infinity,
                                        padding: EdgeInsets.all(3.4.w),
                                        decoration: BoxDecoration(
                                          color: AppColors.background,
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                          border: Border.all(
                                            color: AppColors.border,
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: RichText(
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    text: TextSpan(
                                                      text:
                                                          '${item.ticketNumber ?? '-'} ',
                                                      style: TextStyle(
                                                        fontSize: 14.sp,
                                                        fontFamily:
                                                            AppFonts.bold,
                                                        color:
                                                            AppColors.primary,
                                                      ),
                                                      children: [
                                                        TextSpan(
                                                          text:
                                                              item
                                                                  .amc
                                                                  ?.equipment
                                                                  ?.name ??
                                                              '',
                                                          style: TextStyle(
                                                            fontSize: 14.sp,
                                                            fontFamily: AppFonts
                                                                .semiBold,
                                                            color: AppColors
                                                                .textPrimary,
                                                          ),
                                                        ),
                                                      ],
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
                                                        ? AppColors.success
                                                              .withValues(
                                                                alpha: 0.14,
                                                              )
                                                        : AppColors
                                                              .secondarySurface,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          20,
                                                        ),
                                                  ),
                                                  child: Text(
                                                    status.isEmpty
                                                        ? '-'
                                                        : status,
                                                    style: TextStyle(
                                                      fontSize: 14.sp,
                                                      fontFamily: AppFonts.bold,
                                                      color: isResolved
                                                          ? AppColors.success
                                                          : AppColors.primary,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            SizedBox(height: 0.7.h),
                                            Text(
                                              item.issueDescription ?? '-',
                                              style: TextStyle(
                                                fontSize: 14.sp,
                                                fontFamily: AppFonts.regular,
                                                color: AppColors.textSecondary,
                                                height: 1.35,
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                              ],
                            ),
                          ),

                          SizedBox(height: 2.h),

                          // =========================================================
                          // 5. SERVICE VISITS CARD (2 ITEMS LIST)
                          // =========================================================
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
                                  color: AppColors.textPrimary.withValues(
                                    alpha: 0.06,
                                  ),
                                  blurRadius: 18,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Header
                                Row(
                                  children: [
                                    Icon(
                                      Icons.calendar_today_outlined,
                                      color: AppColors.primary,
                                      size: 20.sp,
                                    ),
                                    SizedBox(width: 2.w),
                                    Expanded(
                                      child: Text(
                                        'Service Visits',
                                        style: TextStyle(
                                          fontSize: 15.sp,
                                          fontFamily: AppFonts.bold,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    InkWell(
                                      onTap: () {
                                        Get.to(()=> ServiceVisitsList());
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

                                // Service Visits List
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
                                        fontSize: 15.sp,
                                        fontFamily: AppFonts.bold,
                                        color: AppColors.primary,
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
                                        final String status = visit.status ?? '';
                                        final bool isCompleted =
                                            status.toLowerCase() == 'completed';

                                        return Container(
                                          width: double.infinity,
                                          padding: EdgeInsets.all(3.4.w),
                                          decoration: BoxDecoration(
                                            color: AppColors.background,
                                            borderRadius: BorderRadius.circular(
                                              14,
                                            ),
                                            border: Border.all(
                                              color: AppColors.border,
                                            ),
                                          ),
                                          child: Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    RichText(
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      text: TextSpan(
                                                        text:
                                                            '#${visit.id ?? '-'} ',
                                                        style: TextStyle(
                                                          fontSize: 14.sp,
                                                          fontFamily:
                                                              AppFonts.bold,
                                                          color:
                                                              AppColors.primary,
                                                        ),
                                                        children: [
                                                          TextSpan(
                                                            text:
                                                                '${visit.visitType ?? ''} ',
                                                            style: TextStyle(
                                                              fontSize: 14.sp,
                                                              fontFamily:
                                                                  AppFonts.bold,
                                                              color: AppColors
                                                                  .textPrimary,
                                                            ),
                                                          ),
                                                          TextSpan(
                                                            text:
                                                                visit
                                                                    .technician
                                                                    ?.name ??
                                                                '-',
                                                            style: TextStyle(
                                                              fontSize: 15.sp,
                                                              fontFamily: AppFonts
                                                                  .regular,
                                                              color: AppColors
                                                                  .textSecondary,
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    SizedBox(height: 0.6.h),
                                                    Text(
                                                      '${_formatVisitDate(visit.scheduledDate)} • ${visit.amc?.contractNumber ?? '-'}',
                                                      style: TextStyle(
                                                        fontSize: 14.sp,
                                                        fontFamily:
                                                            AppFonts.regular,
                                                        color: AppColors
                                                            .textSecondary,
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
                                                      ? AppColors.success
                                                            .withValues(
                                                              alpha: 0.14,
                                                            )
                                                      : AppColors
                                                            .secondarySurface,
                                                  borderRadius:
                                                      BorderRadius.circular(20),
                                                ),
                                                child: Text(
                                                  status.isEmpty ? '-' : status,
                                                  style: TextStyle(
                                                    fontSize: 13.sp,
                                                    fontFamily: AppFonts.bold,
                                                    color: isCompleted
                                                        ? AppColors.success
                                                        : AppColors.primary,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        );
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
                                      final String status = visit.status ?? '';
                                      final bool isCompleted =
                                          status.toLowerCase() == 'completed';

                                      return Container(
                                        width: double.infinity,
                                        padding: EdgeInsets.all(3.4.w),
                                        decoration: BoxDecoration(
                                          color: AppColors.background,
                                          borderRadius: BorderRadius.circular(
                                            14,
                                          ),
                                          border: Border.all(
                                            color: AppColors.border,
                                          ),
                                        ),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  RichText(
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    text: TextSpan(
                                                      text:
                                                          '#${visit.id ?? '-'} ',
                                                      style: TextStyle(
                                                        fontSize: 14.sp,
                                                        fontFamily:
                                                            AppFonts.bold,
                                                        color:
                                                            AppColors.primary,
                                                      ),
                                                      children: [
                                                        TextSpan(
                                                          text:
                                                              '${visit.visitType ?? ''} ',
                                                          style: TextStyle(
                                                            fontSize: 14.sp,
                                                            fontFamily:
                                                                AppFonts.bold,
                                                            color: AppColors
                                                                .textPrimary,
                                                          ),
                                                        ),
                                                        TextSpan(
                                                          text:
                                                              visit
                                                                  .technician
                                                                  ?.name ??
                                                              '-',
                                                          style: TextStyle(
                                                            fontSize: 15.sp,
                                                            fontFamily: AppFonts
                                                                .regular,
                                                            color: AppColors
                                                                .textSecondary,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  SizedBox(height: 0.6.h),
                                                  Text(
                                                    '${_formatVisitDate(visit.scheduledDate)} • ${visit.amc?.contractNumber ?? '-'}',
                                                    style: TextStyle(
                                                      fontSize: 14.sp,
                                                      fontFamily:
                                                          AppFonts.regular,
                                                      color: AppColors
                                                          .textSecondary,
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
                                                    ? AppColors.success
                                                          .withValues(
                                                            alpha: 0.14,
                                                          )
                                                    : AppColors
                                                          .secondarySurface,
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                              child: Text(
                                                status.isEmpty ? '-' : status,
                                                style: TextStyle(
                                                  fontSize: 13.sp,
                                                  fontFamily: AppFonts.bold,
                                                  color: isCompleted
                                                      ? AppColors.success
                                                      : AppColors.primary,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                              ],
                            ),
                          ),

                          SizedBox(height: 2.h),

                          // =========================================================
                          // 6. QUICK LINKS CARD (My AMC Contracts, Service History, Billing & Invoices)
                          // =========================================================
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
                                  color: AppColors.textPrimary.withValues(
                                    alpha: 0.06,
                                  ),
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
                                      Icons.access_time_rounded,
                                      color: AppColors.primary,
                                      size: 20.sp,
                                    ),
                                    SizedBox(width: 2.w),
                                    Text(
                                      'Quick Links',
                                      style: TextStyle(
                                        fontSize: 15.sp,
                                        fontFamily: AppFonts.bold,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ],
                                ),

                                SizedBox(height: 1.5.h),

                                // Link 1: My AMC Contracts
                                InkWell(
                                  onTap: () {
                                    Get.to(()=> AmcContractsList());
                                  },
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 3.5.w,
                                      vertical: 1.4.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.background,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: AppColors.borderLight,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'My AMC Contracts',
                                          style: TextStyle(
                                            fontSize: 13.5.sp,
                                            fontFamily: AppFonts.bold,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        Icon(
                                          Icons.arrow_forward_rounded,
                                          color: AppColors.textSecondary,
                                          size: 16.sp,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                SizedBox(height: 1.1.h),

                                // Link 2: Service History
                                InkWell(
                                  onTap: () {
                                    Get.to(()=> ServiceVisitsList());
                                  },
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 3.5.w,
                                      vertical: 1.4.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.background,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: AppColors.borderLight,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Service History',
                                          style: TextStyle(
                                            fontSize: 13.5.sp,
                                            fontFamily: AppFonts.bold,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        Icon(
                                          Icons.arrow_forward_rounded,
                                          color: AppColors.textSecondary,
                                          size: 16.sp,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),

                                SizedBox(height: 1.1.h),

                                // Link 3: Billing & Invoices
                                InkWell(
                                  onTap: () {
                                    Get.to(()=> InvoiceList());
                                  },
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 3.5.w,
                                      vertical: 1.4.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.background,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: AppColors.borderLight,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Billing & Invoices',
                                          style: TextStyle(
                                            fontSize: 13.5.sp,
                                            fontFamily: AppFonts.bold,
                                            color: AppColors.textPrimary,
                                          ),
                                        ),
                                        Icon(
                                          Icons.arrow_forward_rounded,
                                          color: AppColors.textSecondary,
                                          size: 16.sp,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          SizedBox(height: 2.h),

                          // =========================================================
                          // 7. NEED HELP? SUPPORT BANNER CARD
                          // =========================================================
                          Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(4.w),
                            decoration: BoxDecoration(
                              color: AppColors.primarySurface,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: AppColors.primary.withValues(
                                  alpha: 0.2,
                                ),
                                width: 1.1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.white.withValues(alpha: 0.9),
                                  blurRadius: 6,
                                  offset: const Offset(-2, -2),
                                ),
                                BoxShadow(
                                  color: AppColors.secondary.withValues(
                                    alpha: 0.08,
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
                                  'Need Help?',
                                  style: TextStyle(
                                    fontSize: 15.5.sp,
                                    fontFamily: AppFonts.bold,
                                    color: AppColors.primary,
                                  ),
                                ),
                                SizedBox(height: 0.6.h),
                                Text(
                                  "If you're facing any issues with your equipment or our service, please don't hesitate to reach out. Our support team is here to assist you 24/7.",
                                  style: TextStyle(
                                    fontSize: 12.5.sp,
                                    fontFamily: AppFonts.regular,
                                    color: AppColors.textSecondary,
                                    height: 1.45,
                                  ),
                                ),
                                SizedBox(height: 1.6.h),
                                CustomButton(
                                  text: 'Contact Support',
                                  height: 5.5.h,
                                  fontSize: 15.sp,
                                  onPressed: () {
                                    Get.to(() => CreateUpdateComplaint());
                                  },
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
}
