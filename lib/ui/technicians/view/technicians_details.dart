import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:raiser_amc/core/utils/custom_app_bar.dart';
import 'package:raiser_amc/core/utils/custom_dropdown.dart';
import 'package:raiser_amc/core/utils/custom_side_drawer.dart';
import 'package:raiser_amc/core/utils/custom_snackbar.dart';
import 'package:raiser_amc/core/utils/custom_text_field.dart';
import 'package:raiser_amc/ui/technicians/controller/technicians_controller.dart';
import 'package:raiser_amc/ui/technicians/modal/technicians_overview_modal.dart';
import 'package:sizer/sizer.dart';
import 'package:url_launcher/url_launcher.dart';

class TechniciansDetails extends StatefulWidget {
  final String? technicianUuid;
  const TechniciansDetails({super.key, this.technicianUuid});

  @override
  State<TechniciansDetails> createState() => _TechniciansDetailsState();
}

class _TechniciansDetailsState extends State<TechniciansDetails> {
  final TechniciansController techController =
      Get.isRegistered<TechniciansController>()
          ? Get.find<TechniciansController>()
          : Get.put(TechniciansController());

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  int selectedTabIndex = 0;
  String selectedVisitStatus = 'All Statuses';
  final TextEditingController visitSearchController = TextEditingController();

  final List<String> visitStatusOptions = [
    'All Statuses',
    'Completed',
    'Scheduled',
    'In Progress',
    'Cancelled',
    'Open',
    'Resolved',
    'Closed',
  ];

  @override
  void initState() {
    super.initState();
    techController.technicianOverview.value = null;
    if (widget.technicianUuid != null && widget.technicianUuid!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        techController.getTechnicianOverview(uuid: widget.technicianUuid!);
      });
    }
  }

  @override
  void dispose() {
    visitSearchController.dispose();
    super.dispose();
  }

  String _formatDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '—';
    final dt = DateTime.tryParse(raw.trim());
    if (dt == null) return raw;
    const months = [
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
    final local = dt.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    return '${months[local.month - 1]} $day, ${local.year}';
  }

  Future<void> _openMapUrl(String? rawUrl) async {
    final trimmed = (rawUrl ?? '').trim();
    if (trimmed.isEmpty) {
      AppSnackbar.show(
        title: 'Map Unavailable',
        message: 'Google Maps link is not available for this technician.',
        isSuccess: false,
      );
      return;
    }
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !(await launchUrl(uri, mode: LaunchMode.externalApplication))) {
      AppSnackbar.show(
        title: 'Invalid Map Link',
        message: 'Could not open Google Maps link.',
        isSuccess: false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      key: _scaffoldKey,
      drawer: CustomSideDrawer(activeMenuId: 'technicians'),
      body: Stack(
        children: [
          Column(
            children: [
              SizedBox(height: 6.h),
              CustomAppBar(
                title: 'Technicians Details',
                isBack: true,
                isRightMenu: true,
                onMenuTap: () {
                  _scaffoldKey.currentState?.openDrawer();
                },
              ),
              SizedBox(height: 2.h),

              Expanded(
                child: Obx(() {
                  final overview = techController.technicianOverview.value?.data;
                  final tech = overview?.technician;
                  final stats = overview?.stats;
                  final List<ServiceVisits> serviceVisits =
                      overview?.serviceVisits ?? [];
                  final List<Complaints> complaints =
                      overview?.complaints ?? [];

                  final String techName = (tech?.name ?? '').trim();
                  final String initial = techName.isNotEmpty
                      ? techName[0].toUpperCase()
                      : '?';
                  final String techStatus = (tech?.status ?? 'Active').trim();
                  final bool isBlocked = techStatus.toLowerCase() == 'blocked';
                  final bool isInactive =
                      techStatus.toLowerCase() == 'inactive';
                  final Color statusColor = isBlocked
                      ? AppColors.danger
                      : isInactive
                          ? AppColors.warning
                          : AppColors.success;
                  final Color statusBg = isBlocked
                      ? AppColors.dangerSurface
                      : isInactive
                          ? AppColors.warningSurface
                          : AppColors.successSurface;

                  final String docStatus =
                      (tech?.documentStatus ?? 'Non-Verified').trim();
                  final bool isDocVerified =
                      docStatus.toLowerCase() == 'verified';

                  final String fullAddress = [
                    tech?.street,
                    tech?.landmark?.toString(),
                    tech?.city,
                    tech?.state,
                    tech?.postalCode,
                  ]
                      .where((e) => e != null && e.trim().isNotEmpty)
                      .map((e) => e!.trim())
                      .join(', ');

                  final int completionRate = stats?.completionRate ?? 0;

                  return SingleChildScrollView(
                  child: Column(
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
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Container(
                                  height: 14.w,
                                  width: 14.w,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: AppColors.white.withOpacity(0.25),
                                      width: 1.5,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.primary.withOpacity(
                                          0.40,
                                        ),
                                        blurRadius: 12,
                                        spreadRadius: 2,
                                        offset: const Offset(0, 5),
                                      ),
                                      BoxShadow(
                                        color: Colors.white.withOpacity(0.20),
                                        blurRadius: 4,
                                        offset: const Offset(-2, -2),
                                      ),
                                    ],
                                  ),
                                  child: Text(
                                    initial,
                                    style: TextStyle(
                                      fontSize: 20.sp,
                                      fontFamily: AppFonts.bold,
                                      color: AppColors.white,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 3.5.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        techName.isNotEmpty ? techName : '—',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 15.sp,
                                          fontFamily: AppFonts.bold,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      SizedBox(height: 0.5.h),
                                      Text(
                                        'Field Service Engineer • Staff ID #${tech?.id ?? '—'} • Registered ${_formatDate(tech?.createdAt)}',
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 14.sp,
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

                            SizedBox(height: 1.6.h),

                            Wrap(
                              spacing: 2.w,
                              runSpacing: 0.8.h,
                              children: [
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 3.w,
                                    vertical: 0.5.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: statusBg,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    techStatus,
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      fontFamily: AppFonts.semiBold,
                                      color: statusColor,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 3.w,
                                    vertical: 0.5.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primarySurface,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    tech?.role ?? 'Technician',
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      fontFamily: AppFonts.semiBold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 3.w,
                                    vertical: 0.5.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isDocVerified
                                        ? AppColors.successSurface
                                        : AppColors.dangerSurface,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    'Document $docStatus',
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      fontFamily: AppFonts.semiBold,
                                      color: isDocVerified
                                          ? AppColors.success
                                          : AppColors.danger,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: 1.8.h),

                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.symmetric(
                                horizontal: 3.5.w,
                                vertical: 1.5.h,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceSecondary,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: AppColors.primary.withOpacity(0.12),
                                  width: 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.08),
                                    blurRadius: 10,
                                    spreadRadius: 1,
                                    offset: const Offset(0, 4),
                                  ),
                                  BoxShadow(
                                    color: Colors.white.withOpacity(0.04),
                                    blurRadius: 4,
                                    offset: const Offset(0, -2),
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  // Primary Phone & Alt Phone
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.call_outlined,
                                        size: 18.sp,
                                        color: AppColors.primary,
                                      ),
                                      SizedBox(width: 2.5.w),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Primary Phone',
                                              style: TextStyle(
                                                fontSize: 14.sp,
                                                fontFamily: AppFonts.regular,
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                            SizedBox(height: 0.3.h),
                                            Text(
                                              (tech?.phone ?? '').trim().isNotEmpty
                                                  ? tech!.phone!.trim()
                                                  : '—',
                                              style: TextStyle(
                                                fontSize: 15.sp,
                                                fontFamily: AppFonts.bold,
                                                color: AppColors.primary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      RichText(
                                        text: TextSpan(
                                          text: 'Alt: ',
                                          style: TextStyle(
                                            fontSize: 14.sp,
                                            fontFamily: AppFonts.regular,
                                            color: AppColors.textSecondary,
                                          ),
                                          children: [
                                            TextSpan(
                                              text: (tech?.alternatePhone
                                                              ?.toString() ??
                                                          '')
                                                      .trim()
                                                      .isNotEmpty
                                                  ? tech!.alternatePhone!
                                                      .toString()
                                                      .trim()
                                                  : '—',
                                              style: TextStyle(
                                                fontSize: 15.sp,
                                                fontFamily: AppFonts.medium,
                                                color: AppColors.textPrimary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),

                                  Padding(
                                    padding: EdgeInsets.symmetric(
                                      vertical: 1.2.h,
                                    ),
                                    child: Divider(
                                      height: 1,
                                      thickness: 1,
                                      color: AppColors.divider,
                                    ),
                                  ),

                                  // Email Address
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.mail_outline_rounded,
                                        size: 18.sp,
                                        color: AppColors.primary,
                                      ),
                                      SizedBox(width: 2.5.w),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Email Address',
                                              style: TextStyle(
                                                fontSize: 14.sp,
                                                fontFamily: AppFonts.regular,
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                            SizedBox(height: 0.3.h),
                                            Text(
                                              (tech?.email ?? '').trim().isNotEmpty
                                                  ? tech!.email!.trim()
                                                  : '—',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 15.sp,
                                                fontFamily: AppFonts.medium,
                                                color: AppColors.textPrimary,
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
                          ],
                        ),
                      ),

                      SizedBox(height: 2.h),

                      // SERVICE SUMMARY STATS (2x2 GRID)
                      Column(
                        children: [
                          // Row 1: Total Services & Completed
                          Row(
                            children: [
                              // 1. Total Services Card
                              Expanded(
                                child: Container(
                                  padding: EdgeInsets.all(3.5.w),
                                  decoration: BoxDecoration(
                                    color: AppColors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: AppColors.border.withOpacity(0.7),
                                      width: 1,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.primaryDark
                                            .withOpacity(0.08),
                                        blurRadius: 18,
                                        spreadRadius: 1,
                                        offset: const Offset(0, 6),
                                      ),
                                      BoxShadow(
                                        color: Colors.white.withOpacity(0.8),
                                        blurRadius: 4,
                                        offset: const Offset(0, -2),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Total Services',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 14.sp,
                                                fontFamily: AppFonts.medium,
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                            SizedBox(height: 0.8.h),
                                            Text(
                                              '${stats?.totalServices ?? 0}',
                                              style: TextStyle(
                                                fontSize: 19.sp,
                                                fontFamily: AppFonts.bold,
                                                color: AppColors.textPrimary,
                                              ),
                                            ),
                                            SizedBox(height: 0.6.h),
                                            Text(
                                              'Assigned visits',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 12.sp,
                                                fontFamily: AppFonts.regular,
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      SizedBox(width: 2.w),
                                      Container(
                                        height: 10.w,
                                        width: 10.w,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: AppColors.primary,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Icon(
                                          Icons.build_outlined,
                                          size: 18.sp,
                                          color: AppColors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              SizedBox(width: 3.w),

                              // 2. Completed Card (with 0% Badge)
                              Expanded(
                                child: Container(
                                  padding: EdgeInsets.all(3.5.w),
                                  decoration: BoxDecoration(
                                    color: AppColors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: AppColors.border.withOpacity(0.7),
                                      width: 1,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.primaryDark
                                            .withOpacity(0.08),
                                        blurRadius: 16,
                                        spreadRadius: 1,
                                        offset: const Offset(0, 5),
                                      ),
                                      BoxShadow(
                                        color: Colors.white.withOpacity(0.7),
                                        blurRadius: 4,
                                        offset: const Offset(0, -2),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Completed',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 14.sp,
                                                fontFamily: AppFonts.medium,
                                                color: AppColors.textSecondary,
                                              ),
                                            ),

                                            SizedBox(height: 0.8.h),

                                            Text(
                                              '${stats?.completedServices ?? 0}',
                                              style: TextStyle(
                                                fontSize: 19.sp,
                                                fontFamily: AppFonts.bold,
                                                color: AppColors.textPrimary,
                                              ),
                                            ),

                                            SizedBox(height: 0.8.h),

                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    'Services done',
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                    style: TextStyle(
                                                      fontSize: 12.sp,
                                                      fontFamily:
                                                          AppFonts.regular,
                                                      color: AppColors
                                                          .textSecondary,
                                                    ),
                                                  ),
                                                ),

                                                SizedBox(width: 2.w),

                                                Container(
                                                  padding: EdgeInsets.symmetric(
                                                    horizontal: 2.2.w,
                                                    vertical: 0.4.h,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: AppColors
                                                        .successSurface,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          20,
                                                        ),
                                                    border: Border.all(
                                                      color: AppColors.success
                                                          .withOpacity(0.15),
                                                      width: 1,
                                                    ),
                                                  ),
                                                  child: Text(
                                                    '$completionRate%',
                                                    style: TextStyle(
                                                      fontSize: 12.sp,
                                                      fontFamily:
                                                          AppFonts.semiBold,
                                                      color: AppColors.success,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),

                                      SizedBox(width: 2.w),

                                      Container(
                                        height: 10.w,
                                        width: 10.w,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: AppColors.success,
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                          border: Border.all(
                                            color: AppColors.success
                                                .withOpacity(0.25),
                                            width: 1,
                                          ),
                                        ),
                                        child: Icon(
                                          Icons.check_circle_outline_rounded,
                                          size: 19.sp,
                                          color: AppColors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),

                          SizedBox(height: 1.5.h),

                          // Row 2: Pending / Due & In Progress
                          Row(
                            children: [
                              // 3. Pending / Due Card
                              Expanded(
                                child: Container(
                                  padding: EdgeInsets.all(3.5.w),
                                  decoration: BoxDecoration(
                                    color: AppColors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: AppColors.border.withOpacity(0.85),
                                      width: 1,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.primaryDark
                                            .withOpacity(0.06),
                                        blurRadius: 14,
                                        offset: const Offset(0, 5),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Pending / Due',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 14.sp,
                                                fontFamily: AppFonts.medium,
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                            SizedBox(height: 0.8.h),
                                            Text(
                                              '${stats?.pendingServices ?? 0}',
                                              style: TextStyle(
                                                fontSize: 19.sp,
                                                fontFamily: AppFonts.bold,
                                                color: AppColors.textPrimary,
                                              ),
                                            ),
                                            SizedBox(height: 0.6.h),
                                            Text(
                                              'Scheduled visits',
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
                                      SizedBox(width: 2.w),
                                      Container(
                                        height: 10.w,
                                        width: 10.w,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: AppColors.warning,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Icon(
                                          Icons.access_time_rounded,
                                          size: 18.sp,
                                          color: AppColors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              SizedBox(width: 3.w),

                              // 4. In Progress Card
                              Expanded(
                                child: Container(
                                  padding: EdgeInsets.all(3.5.w),
                                  decoration: BoxDecoration(
                                    color: AppColors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: AppColors.border.withOpacity(0.85),
                                      width: 1,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.primaryDark
                                            .withOpacity(0.06),
                                        blurRadius: 14,
                                        offset: const Offset(0, 5),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'In Progress',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 14.sp,
                                                fontFamily: AppFonts.medium,
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                            SizedBox(height: 0.8.h),
                                            Text(
                                              '${stats?.inProgressServices ?? 0}',
                                              style: TextStyle(
                                                fontSize: 19.sp,
                                                fontFamily: AppFonts.bold,
                                                color: AppColors.textPrimary,
                                              ),
                                            ),
                                            SizedBox(height: 0.6.h),
                                            Text(
                                              'Active on field',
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
                                      SizedBox(width: 2.w),
                                      Container(
                                        height: 10.w,
                                        width: 10.w,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: AppColors.primary,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Icon(
                                          Icons.trending_up_rounded,
                                          size: 18.sp,
                                          color: AppColors.white,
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

                      SizedBox(height: 2.h),

                      //SERVICE VISITS & COMPLAINTS SECTION
                      Container(
                        width: double.infinity,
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
                              offset: const Offset(0, 7),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // 1. Segmented Tab Bar (Service Visits & Complaints)
                            Container(
                              padding: EdgeInsets.all(1.w),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceSecondary,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  // Tab 1: Service Visits
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          selectedTabIndex = 0;
                                        });
                                      },
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                          vertical: 1.1.h,
                                        ),
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: selectedTabIndex == 0
                                              ? AppColors.white
                                              : Colors.transparent,
                                          borderRadius: BorderRadius.circular(
                                            11,
                                          ),
                                          boxShadow: selectedTabIndex == 0
                                              ? [
                                                  BoxShadow(
                                                    color: AppColors.black
                                                        .withOpacity(0.05),
                                                    blurRadius: 6,
                                                    offset: const Offset(0, 2),
                                                  ),
                                                ]
                                              : null,
                                        ),
                                        child: Text(
                                          'Service Visits (${serviceVisits.length})',
                                          style: TextStyle(
                                            fontSize: 13.5.sp,
                                            fontFamily: selectedTabIndex == 0
                                                ? AppFonts.bold
                                                : AppFonts.medium,
                                            color: selectedTabIndex == 0
                                                ? AppColors.primary
                                                : AppColors.textSecondary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),

                                  // Tab 2: Complaints
                                  Expanded(
                                    child: GestureDetector(
                                      onTap: () {
                                        setState(() {
                                          selectedTabIndex = 1;
                                        });
                                      },
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                          vertical: 1.1.h,
                                        ),
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          color: selectedTabIndex == 1
                                              ? AppColors.white
                                              : Colors.transparent,
                                          borderRadius: BorderRadius.circular(
                                            11,
                                          ),
                                          boxShadow: selectedTabIndex == 1
                                              ? [
                                                  BoxShadow(
                                                    color: AppColors.black
                                                        .withOpacity(0.05),
                                                    blurRadius: 6,
                                                    offset: const Offset(0, 2),
                                                  ),
                                                ]
                                              : null,
                                        ),
                                        child: Text(
                                          'Complaints (${complaints.length})',
                                          style: TextStyle(
                                            fontSize: 13.5.sp,
                                            fontFamily: selectedTabIndex == 1
                                                ? AppFonts.bold
                                                : AppFonts.medium,
                                            color: selectedTabIndex == 1
                                                ? AppColors.primary
                                                : AppColors.textSecondary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            SizedBox(height: 1.8.h),

                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  flex: 4,
                                  child: CustomDropdown<String>(
                                    label: '',
                                    hintText: 'All Statuses',
                                    value: selectedVisitStatus,
                                    items: visitStatusOptions,
                                    itemLabel: (item) => item,
                                    isSearch: false,
                                    onChanged: (val) {
                                      if (val != null) {
                                        setState(() {
                                          selectedVisitStatus = val;
                                        });
                                      }
                                    },
                                  ),
                                ),
                                SizedBox(width: 2.5.w),
                                Expanded(
                                  flex: 5,
                                  child: CustomTextField(
                                    label: '',
                                    hintText: selectedTabIndex == 0
                                        ? 'Search visits...'
                                        : 'Search complaints...',
                                    prefixIcon: Icons.search,
                                    controller: visitSearchController,
                                    onChanged: (_) => setState(() {}),
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: 1.8.h),

                            Builder(
                              builder: (context) {
                                final query = visitSearchController.text
                                    .trim()
                                    .toLowerCase();

                                final List<Map<String, String>> mappedItems =
                                    selectedTabIndex == 0
                                        ? serviceVisits.map((v) {
                                            return {
                                              'visitId': '#${v.id ?? ''}',
                                              'type': v.visitType ?? 'Routine',
                                              'status': v.status ?? 'Scheduled',
                                              'amcNo':
                                                  v.amc?.contractNumber ?? '—',
                                              'clientName':
                                                  v.amc?.client?.name ?? '—',
                                              'schedLabel': 'Sched: ',
                                              'schedDate':
                                                  _formatDate(v.scheduledDate),
                                              'doneLabel': 'Done: ',
                                              'doneDate':
                                                  _formatDate(v.completedDate),
                                              'extra':
                                                  v.amc?.equipment?.name ?? '',
                                            };
                                          }).toList()
                                        : complaints.map((c) {
                                            return {
                                              'visitId': c.ticketNumber ??
                                                  '#${c.id ?? ''}',
                                              'type': c.priority ?? 'Medium',
                                              'status':
                                                  c.status ?? 'In Progress',
                                              'amcNo':
                                                  c.amc?.contractNumber ?? '—',
                                              'clientName':
                                                  c.client?.name ?? '—',
                                              'schedLabel': 'Created: ',
                                              'schedDate':
                                                  _formatDate(c.createdAt),
                                              'doneLabel': 'Resolved: ',
                                              'doneDate': _formatDate(
                                                c.resolvedAt?.toString(),
                                              ),
                                              'extra': c.issueDescription ?? '',
                                            };
                                          }).toList();

                                final filteredList = mappedItems.where((item) {
                                  final matchesStatus =
                                      selectedVisitStatus == 'All Statuses' ||
                                      (item['status'] ?? '').toLowerCase() ==
                                          selectedVisitStatus.toLowerCase();

                                  final matchesSearch =
                                      query.isEmpty ||
                                      (item['visitId'] ?? '')
                                          .toLowerCase()
                                          .contains(query) ||
                                      (item['amcNo'] ?? '')
                                          .toLowerCase()
                                          .contains(query) ||
                                      (item['clientName'] ?? '')
                                          .toLowerCase()
                                          .contains(query) ||
                                      (item['type'] ?? '')
                                          .toLowerCase()
                                          .contains(query) ||
                                      (item['extra'] ?? '')
                                          .toLowerCase()
                                          .contains(query);

                                  return matchesStatus && matchesSearch;
                                }).toList();

                                return SizedBox(
                                  height: 44.h,
                                  child: filteredList.isEmpty
                                      ? Center(
                                          child: Text(
                                            selectedTabIndex == 0
                                                ? 'No Service Visits Found'
                                                : 'No Complaints Found',
                                            style: TextStyle(
                                              fontSize: 13.5.sp,
                                              fontFamily: AppFonts.medium,
                                              color: AppColors.textSecondary,
                                            ),
                                          ),
                                        )
                                      : ListView.builder(
                                          primary: false,
                                          physics:
                                              const BouncingScrollPhysics(),
                                          padding: EdgeInsets.zero,
                                          itemCount: filteredList.length,
                                          itemBuilder: (context, index) {
                                            final visit = filteredList[index];
                                            final status =
                                                visit['status'] ?? 'Scheduled';

                                            Color badgeColor =
                                                AppColors.warning;
                                            Color badgeBg =
                                                AppColors.warningSurface;
                                            if (status.toLowerCase() ==
                                                    'completed' ||
                                                status.toLowerCase() ==
                                                    'resolved') {
                                              badgeColor = AppColors.success;
                                              badgeBg =
                                                  AppColors.successSurface;
                                            } else if (status.toLowerCase() ==
                                                    'in progress' ||
                                                status.toLowerCase() ==
                                                    'open') {
                                              badgeColor = AppColors.info;
                                              badgeBg = AppColors.infoSurface;
                                            } else if (status.toLowerCase() ==
                                                'cancelled') {
                                              badgeColor = AppColors.danger;
                                              badgeBg = AppColors.dangerSurface;
                                            }

                                            return Container(
                                              width: double.infinity,
                                              margin: EdgeInsets.only(
                                                bottom: 1.3.h,
                                              ),
                                              padding: EdgeInsets.all(3.2.w),
                                              decoration: BoxDecoration(
                                                color:
                                                    AppColors.surfaceSecondary,
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                                border: Border.all(
                                                  color: AppColors.border,
                                                  width: 1,
                                                ),
                                              ),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      Row(
                                                        children: [
                                                          Text(
                                                            visit['visitId'] ??
                                                                '',
                                                            style: TextStyle(
                                                              fontSize: 14.5.sp,
                                                              fontFamily:
                                                                  AppFonts.bold,
                                                              color: AppColors
                                                                  .primary,
                                                            ),
                                                          ),
                                                          SizedBox(width: 2.w),
                                                          Container(
                                                            padding:
                                                                EdgeInsets.symmetric(
                                                                  horizontal:
                                                                      2.5.w,
                                                                  vertical:
                                                                      0.35.h,
                                                                ),
                                                            decoration: BoxDecoration(
                                                              color: AppColors
                                                                  .borderLight,
                                                              borderRadius:
                                                                  BorderRadius.circular(
                                                                    20,
                                                                  ),
                                                            ),
                                                            child: Text(
                                                              visit['type'] ??
                                                                  '',
                                                              style: TextStyle(
                                                                fontSize: 14.sp,
                                                                fontFamily:
                                                                    AppFonts
                                                                        .semiBold,
                                                                color: AppColors
                                                                    .textPrimary,
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      Container(
                                                        padding:
                                                            EdgeInsets.symmetric(
                                                              horizontal: 2.6.w,
                                                              vertical: 0.4.h,
                                                            ),
                                                        decoration: BoxDecoration(
                                                          color: badgeBg,
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                20,
                                                              ),
                                                        ),
                                                        child: Text(
                                                          status,
                                                          style: TextStyle(
                                                            fontSize: 13.sp,
                                                            fontFamily: AppFonts
                                                                .semiBold,
                                                            color: badgeColor,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),

                                                  SizedBox(height: 1.h),

                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      Text(
                                                        'AMC: ${visit['amcNo'] ?? ''}',
                                                        style: TextStyle(
                                                          fontSize: 14.sp,
                                                          fontFamily:
                                                              AppFonts.semiBold,
                                                          color: AppColors
                                                              .textPrimary,
                                                        ),
                                                      ),
                                                      Flexible(
                                                        child: Text(
                                                          visit['clientName'] ??
                                                              '',
                                                          maxLines: 1,
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                          style: TextStyle(
                                                            fontSize: 13.sp,
                                                            fontFamily:
                                                                AppFonts.medium,
                                                            color: AppColors
                                                                .textSecondary,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),

                                                  Padding(
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                          vertical: 0.9.h,
                                                        ),
                                                    child: Divider(
                                                      height: 1,
                                                      thickness: 1,
                                                      color: AppColors.border,
                                                    ),
                                                  ),

                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      RichText(
                                                        text: TextSpan(
                                                          text: visit[
                                                                  'schedLabel'] ??
                                                              'Sched: ',
                                                          style: TextStyle(
                                                            fontSize: 13.sp,
                                                            fontFamily: AppFonts
                                                                .regular,
                                                            color: AppColors
                                                                .textSecondary,
                                                          ),
                                                          children: [
                                                            TextSpan(
                                                              text:
                                                                  visit['schedDate'] ??
                                                                      '',
                                                              style: TextStyle(
                                                                fontSize: 14.sp,
                                                                fontFamily:
                                                                    AppFonts
                                                                        .semiBold,
                                                                color: AppColors
                                                                    .textPrimary,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                      RichText(
                                                        text: TextSpan(
                                                          text: visit[
                                                                  'doneLabel'] ??
                                                              'Done: ',
                                                          style: TextStyle(
                                                            fontSize: 13.sp,
                                                            fontFamily: AppFonts
                                                                .semiBold,
                                                            color: AppColors
                                                                .success,
                                                          ),
                                                          children: [
                                                            TextSpan(
                                                              text:
                                                                  visit['doneDate'] ??
                                                                      '—',
                                                              style: TextStyle(
                                                                fontSize: 14.sp,
                                                                fontFamily:
                                                                    AppFonts
                                                                        .semiBold,
                                                                color: AppColors
                                                                    .success,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            );
                                          },
                                        ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 2.h),
                      // BASE LOCATION CARD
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
                            // 1. Header Row: Pin Icon + BASE LOCATION + City Pill Badge (Gandhinagar)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.location_on_outlined,
                                      size: 18.sp,
                                      color: AppColors.primary,
                                    ),
                                    SizedBox(width: 1.8.w),
                                    Text(
                                      'BASE LOCATION',
                                      style: TextStyle(
                                        fontSize: 15.sp,
                                        fontFamily: AppFonts.bold,
                                        color: AppColors.textPrimary,
                                        letterSpacing: 0.4,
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
                                    (tech?.city ?? '').trim().isNotEmpty
                                        ? tech!.city!.trim()
                                        : '—',
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontFamily: AppFonts.semiBold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: 1.4.h),

                            // 2. Full Address Text
                            Text(
                              fullAddress.isNotEmpty ? fullAddress : '—',
                              style: TextStyle(
                                fontSize: 15.sp,
                                height: 1.4,
                                fontFamily: AppFonts.regular,
                                color: AppColors.textPrimary,
                              ),
                            ),

                            SizedBox(height: 1.8.h),
                            InkWell(
                              onTap: () => _openMapUrl(tech?.mapUrl?.toString()),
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

                      SizedBox(height: 2.h),

// ==================== PERFORMANCE RATE CARD ====================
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
                            // 1. Header Row: Chart Icon + PERFORMANCE RATE + Percentage (0%)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.trending_up_rounded,
                                      size: 18.sp,
                                      color: AppColors.success,
                                    ),
                                    SizedBox(width: 2.w),
                                    Text(
                                      'PERFORMANCE RATE',
                                      style: TextStyle(
                                        fontSize: 13.5.sp,
                                        fontFamily: AppFonts.bold,
                                        color: AppColors.textPrimary,
                                        letterSpacing: 0.4,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  '$completionRate%',
                                  style: TextStyle(
                                    fontSize: 15.5.sp,
                                    fontFamily: AppFonts.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: 1.5.h),

                            // 2. Progress Bar
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: LinearProgressIndicator(
                                value: (completionRate / 100).clamp(0.0, 1.0),
                                minHeight: 0.9.h,
                                backgroundColor: AppColors.surfaceSecondary,
                                valueColor: AlwaysStoppedAnimation<Color>(AppColors.success),
                              ),
                            ),

                            SizedBox(height: 1.8.h),

                            // 3. Bottom Row: COMPLAINTS DONE & VISITS DONE

                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'COMPLAINTS DONE',
                                      style: TextStyle(
                                        fontSize: 11.5.sp,
                                        fontFamily: AppFonts.semiBold,
                                        color: AppColors.textSecondary,
                                        letterSpacing: 0.3,
                                      ),
                                    ),
                                    SizedBox(height: 0.5.h),
                                    Text(
                                      '${stats?.resolvedComplaints ?? 0} / ${stats?.totalComplaints ?? 0}',
                                      style: TextStyle(
                                        fontSize: 15.5.sp,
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
                                      'VISITS DONE',
                                      style: TextStyle(
                                        fontSize: 11.5.sp,
                                        fontFamily: AppFonts.semiBold,
                                        color: AppColors.textSecondary,
                                        letterSpacing: 0.3,
                                      ),
                                    ),
                                    SizedBox(height: 0.5.h),
                                    Text(
                                      '${stats?.completedServices ?? 0} / ${stats?.totalServices ?? 0}',
                                      style: TextStyle(
                                        fontSize: 15.5.sp,
                                        fontFamily: AppFonts.bold,
                                        color: AppColors.success,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            )

                          ],
                        ),
                      ),

                      SizedBox(height: 2.h),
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
}
