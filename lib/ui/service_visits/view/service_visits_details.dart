import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:raiser_amc/core/utils/custom_app_bar.dart';
import 'package:raiser_amc/core/utils/custom_button.dart';
import 'package:raiser_amc/core/utils/custom_side_drawer.dart';
import 'package:raiser_amc/core/utils/custom_snackbar.dart';
import 'package:raiser_amc/ui/service_visits/controller/service_visits_controller.dart';
import 'package:raiser_amc/ui/service_visits/view/update_service_visits.dart';
import 'package:raiser_amc/ui/service_visits/widget/complete_visit_bottom_sheet.dart';
import 'package:sizer/sizer.dart';
import 'package:url_launcher/url_launcher.dart';

class ServiceVisitsDetails extends StatefulWidget {
  final int? visitId;
  const ServiceVisitsDetails({super.key, this.visitId});

  @override
  State<ServiceVisitsDetails> createState() => _ServiceVisitsDetailsState();
}

class _ServiceVisitsDetailsState extends State<ServiceVisitsDetails> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final ServiceVisitsController _serviceVisitsController =
      Get.isRegistered<ServiceVisitsController>()
          ? Get.find<ServiceVisitsController>()
          : Get.put(ServiceVisitsController());

  @override
  void initState() {
    super.initState();
    _serviceVisitsController.serviceVisitDetails.value = null;
    if (widget.visitId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _serviceVisitsController.getServiceVisitDetails(id: widget.visitId!);
      });
    }
  }

  String _formatDateTime(String? raw) {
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
    final hour12 = local.hour == 0
        ? 12
        : (local.hour > 12 ? local.hour - 12 : local.hour);
    final hourStr = hour12.toString().padLeft(2, '0');
    final minStr = local.minute.toString().padLeft(2, '0');
    final period = local.hour >= 12 ? 'PM' : 'AM';
    return '${months[local.month - 1]} ${local.day}, ${local.year}, $hourStr:$minStr $period';
  }

  String _formatShortDateTime(String? raw) {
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
    final hour12 = local.hour == 0
        ? 12
        : (local.hour > 12 ? local.hour - 12 : local.hour);
    final hourStr = hour12.toString().padLeft(2, '0');
    final minStr = local.minute.toString().padLeft(2, '0');
    final period = local.hour >= 12 ? 'PM' : 'AM';
    return '${months[local.month - 1]} ${local.day}, $hourStr:$minStr $period';
  }

  String _formatShortDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '—';
    final dt = DateTime.tryParse(raw.trim());
    if (dt == null) return raw;
    final local = dt.toLocal();
    final d = local.day.toString().padLeft(2, '0');
    final m = local.month.toString().padLeft(2, '0');
    final y = (local.year % 100).toString().padLeft(2, '0');
    return '$d/$m/$y';
  }

  String _resolvePhotoUrl(String raw) {
    final trimmed = raw.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    if (trimmed.startsWith('/')) {
      return 'https://amcapi.raiser.in$trimmed';
    }
    return 'https://amcapi.raiser.in/$trimmed';
  }

  Future<void> _openMapUrl(String? rawUrl) async {
    final trimmed = (rawUrl ?? '').trim();
    if (trimmed.isEmpty) {
      AppSnackbar.show(
        title: 'Map Unavailable',
        message: 'Google Maps link is not available for this customer.',
        isSuccess: false,
      );
      return;
    }
    final uri = Uri.tryParse(trimmed);
    if (uri == null ||
        !(await launchUrl(uri, mode: LaunchMode.externalApplication))) {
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
      drawer: CustomSideDrawer(
        activeMenuId: 'service_visits',
      ),
      body: Stack(
        children: [
          Column(
            children: [
              SizedBox(height: 6.h),
              CustomAppBar(
                title: 'Service Visit Details',
                isBack: true,
                isRightMenu: true,
                onMenuTap: () {
                  _scaffoldKey.currentState?.openDrawer();
                },
              ),
              SizedBox(height: 2.h),
              Expanded(
                child: Obx(() {
                  final data =
                      _serviceVisitsController.serviceVisitDetails.value?.data;
                  final amc = data?.amc;
                  final equip = amc?.equipment;
                  final client = amc?.client;
                  final tech = data?.technician;
                  final List<String> photos = data?.photoUrls ?? [];

                  final String visitStatus = (data?.status ?? 'Scheduled').trim();
                  final String statusLower = visitStatus.toLowerCase();
                  final Color statusColor = statusLower == 'completed'
                      ? AppColors.success
                      : statusLower == 'in progress'
                          ? AppColors.info
                          : statusLower == 'cancelled'
                              ? AppColors.danger
                              : Colors.orange.shade800;
                  final Color statusBg = statusLower == 'completed'
                      ? AppColors.successSurface
                      : statusLower == 'in progress'
                          ? AppColors.infoSurface
                          : statusLower == 'cancelled'
                              ? AppColors.dangerSurface
                              : Colors.amber.withValues(alpha: 0.16);
                  final Color statusBorder = statusLower == 'completed'
                      ? AppColors.success.withValues(alpha: 0.3)
                      : statusLower == 'in progress'
                          ? AppColors.info.withValues(alpha: 0.3)
                          : statusLower == 'cancelled'
                              ? AppColors.danger.withValues(alpha: 0.3)
                              : Colors.amber.withValues(alpha: 0.35);

                  final String visitType = (data?.visitType ?? 'Routine').trim();
                  final String techName = (tech?.name ?? '').trim();
                  final String techInitial = techName.isNotEmpty
                      ? techName[0].toUpperCase()
                      : '?';

                  final String customerAddress = [
                    client?.street,
                    client?.landmark?.toString(),
                    client?.city,
                    client?.state,
                    client?.postalCode,
                  ]
                      .where((e) => e != null && e.trim().isNotEmpty)
                      .map((e) => e!.trim())
                      .join(', ');

                  final String equipMeta = [
                    if ((equip?.modelNumber ?? '').trim().isNotEmpty)
                      'Model: ${equip!.modelNumber!.trim()}',
                    if ((equip?.serialNumber ?? '').trim().isNotEmpty)
                      'S/N: ${equip!.serialNumber!.trim()}',
                    if ((equip?.location?.toString() ?? '').trim().isNotEmpty)
                      equip!.location!.toString().trim(),
                  ].join(' • ');

                  final String amcStatus = (amc?.status ?? 'Active').trim();
                  final bool isAmcActive =
                      amcStatus.toLowerCase() == 'active';

                  return SingleChildScrollView(
                  padding: EdgeInsets.only(bottom: 3.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. TOP VISIT ACTION CARD (Badges, Description, Start Visit & Mark Complete)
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
                              color: AppColors.white.withValues(alpha: 0.95),
                              blurRadius: 6,
                              offset: const Offset(-2, -2),
                            ),
                            BoxShadow(
                              color: AppColors.textPrimary.withValues(alpha: 0.05),
                              blurRadius: 16,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Status & Visit Type Badges
                            Wrap(
                              spacing: 2.w,
                              runSpacing: 1.h,
                              children: [
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 2.8.w,
                                    vertical: 0.45.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: statusBg,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: statusBorder,
                                    ),
                                  ),
                                  child: Text(
                                    visitStatus,
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontFamily: AppFonts.bold,
                                      color: statusColor,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 2.8.w,
                                    vertical: 0.45.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primarySurface,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: AppColors.primary.withValues(alpha: 0.18),
                                    ),
                                  ),
                                  child: Text(
                                    '$visitType Visit',
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontFamily: AppFonts.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: 1.4.h),

                            // RichText Description
                            RichText(
                              text: TextSpan(
                                text: statusLower == 'completed'
                                    ? 'Completed on '
                                    : 'Scheduled for ',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontFamily: AppFonts.regular,
                                  color: AppColors.textSecondary,
                                  height: 1.4,
                                ),
                                children: [
                                  TextSpan(
                                    text: _formatDateTime(
                                      statusLower == 'completed'
                                          ? (data?.completedDate ??
                                              data?.scheduledDate)
                                          : data?.scheduledDate,
                                    ),
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontFamily: AppFonts.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const TextSpan(text: ' on '),
                                  TextSpan(
                                    text: equip?.name ?? '—',
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontFamily: AppFonts.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  const TextSpan(text: ' for '),
                                  TextSpan(
                                    text: '${client?.name ?? '—'}.',
                                    style: TextStyle(
                                      fontSize: 14.sp,
                                      fontFamily: AppFonts.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Action Buttons Row (Start Visit & Mark Complete)
                            if (statusLower != 'completed' &&
                                statusLower != 'cancelled') ...[
                              SizedBox(height: 1.8.h),
                              Row(
                                children: [
                                  if (statusLower == 'scheduled') ...[
                                    Expanded(
                                      child: CustomButton(
                                        text: 'Start Visit',
                                        onPressed: () {
                                          final int? id =
                                              widget.visitId ?? data?.id;
                                          if (id != null) {
                                            _serviceVisitsController
                                                .updateServiceVisitStatus(
                                              id: id,
                                              status: 'In Progress',
                                            );
                                          }
                                        },
                                        isOutlined: true,
                                        backgroundColor: AppColors.white,
                                        textColor: AppColors.primary,
                                        height: 5.h,
                                        fontSize: 14.sp,
                                      ),
                                    ),
                                    SizedBox(width: 2.8.w),
                                  ],
                                  Expanded(
                                    child: CustomButton(
                                      text: 'Mark Complete',
                                      onPressed: () {
                                        final int? id =
                                            widget.visitId ?? data?.id;
                                        if (id != null) {
                                          showCompleteServiceVisitBottomSheet(
                                            context: context,
                                            visitId: id,
                                            controller:
                                                _serviceVisitsController,
                                            onCompleted: () =>
                                                _serviceVisitsController
                                                    .getServiceVisitDetails(
                                              id: id,
                                            ),
                                          );
                                        }
                                      },
                                      isOutlined: false,
                                      height: 5.h,
                                      fontSize: 14.sp,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),

                      SizedBox(height: 1.8.h),

                      // 2. KPI GRID ROW 1: Visit Status & Scheduled Date
                      Row(
                        children: [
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
                                    color: AppColors.textPrimary.withValues(alpha: 0.05),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Visit Status',
                                    style: TextStyle(
                                      fontSize: 12.5.sp,
                                      fontFamily: AppFonts.regular,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  SizedBox(height: 0.7.h),
                                  Text(
                                    visitStatus,
                                    style: TextStyle(
                                      fontSize: 15.5.sp,
                                      fontFamily: AppFonts.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  SizedBox(height: 0.5.h),
                                  Text(
                                    '$visitType Service',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      fontFamily: AppFonts.regular,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(width: 3.w),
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
                                    color: AppColors.textPrimary.withValues(alpha: 0.05),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Scheduled Date',
                                    style: TextStyle(
                                      fontSize: 12.5.sp,
                                      fontFamily: AppFonts.regular,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  SizedBox(height: 0.7.h),
                                  Text(
                                    _formatShortDateTime(data?.scheduledDate),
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
                                    data?.completedDate != null
                                        ? 'Done ${_formatShortDate(data?.completedDate)}'
                                        : 'Awaiting Completion',
                                    style: TextStyle(
                                      fontSize: 12.sp,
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

                      SizedBox(height: 1.5.h),

                      // 3. KPI GRID ROW 2: AMC Contract & Assigned Tech
                      Row(
                        children: [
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
                                    color: AppColors.textPrimary.withValues(alpha: 0.05),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'AMC Contract',
                                    style: TextStyle(
                                      fontSize: 12.5.sp,
                                      fontFamily: AppFonts.regular,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  SizedBox(height: 0.7.h),
                                  Text(
                                    amc?.contractNumber ?? '—',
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
                                    '$amcStatus Contract',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      fontFamily: AppFonts.regular,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(width: 3.w),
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
                                    color: AppColors.textPrimary.withValues(alpha: 0.05),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Assigned Tech',
                                    style: TextStyle(
                                      fontSize: 12.5.sp,
                                      fontFamily: AppFonts.regular,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  SizedBox(height: 0.7.h),
                                  Text(
                                    techName.isNotEmpty
                                        ? techName
                                        : 'Unassigned',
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
                                    (tech?.phone ?? '').trim().isNotEmpty
                                        ? tech!.phone!.trim()
                                        : '—',
                                    style: TextStyle(
                                      fontSize: 12.sp,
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

                      // 4. SERVICE NOTES, PHOTOS & CLIENT SIGNATURE CARD
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(3.8.w),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(20),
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
                              color: AppColors.textPrimary.withValues(alpha: 0.06),
                              blurRadius: 18,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Section A: Service Notes & Work Summary
                            Row(
                              children: [
                                Icon(
                                  Icons.description_outlined,
                                  color: AppColors.secondary,
                                  size: 17.sp,
                                ),
                                SizedBox(width: 2.w),
                                Text(
                                  'Service Notes & Work Summary',
                                  style: TextStyle(
                                    fontSize: 14.5.sp,
                                    fontFamily: AppFonts.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 1.h),
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.symmetric(
                                horizontal: 3.4.w,
                                vertical: 1.5.h,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.borderLight,
                                ),
                              ),
                              child: Text(
                                (data?.serviceNotes ?? '').trim().isNotEmpty
                                    ? data!.serviceNotes!.trim()
                                    : 'No service notes added.',
                                style: TextStyle(
                                  fontSize: 13.sp,
                                  fontFamily: AppFonts.regular,
                                  color: AppColors.textPrimary,
                                  height: 1.4,
                                ),
                              ),
                            ),

                            SizedBox(height: 1.8.h),

                            // Section B: Service Photos
                            Row(
                              children: [
                                Icon(
                                  Icons.photo_library_outlined,
                                  color: AppColors.secondary,
                                  size: 17.sp,
                                ),
                                SizedBox(width: 2.w),
                                Text(
                                  'Service Photos (${photos.length})',
                                  style: TextStyle(
                                    fontSize: 14.5.sp,
                                    fontFamily: AppFonts.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 1.h),
                            if (photos.isEmpty)
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.symmetric(
                                  horizontal: 3.4.w,
                                  vertical: 1.5.h,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.background,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppColors.borderLight,
                                  ),
                                ),
                                child: Text(
                                  'No service photos uploaded for this visit.',
                                  style: TextStyle(
                                    fontSize: 13.sp,
                                    fontFamily: AppFonts.regular,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              )
                            else
                              LayoutBuilder(
                                builder: (context, constraints) {
                                  const double spacing = 8;
                                  final double cardWidth =
                                      (constraints.maxWidth - (spacing * 2)) /
                                          3;
                                  return SizedBox(
                                    height: 11.h,
                                    child: ListView.separated(
                                      scrollDirection: Axis.horizontal,
                                      physics: const BouncingScrollPhysics(),
                                      itemCount: photos.length,
                                      separatorBuilder: (_, _) =>
                                          const SizedBox(width: spacing),
                                      itemBuilder: (context, index) {
                                        final String imageUrl =
                                            _resolvePhotoUrl(photos[index]);
                                        return Container(
                                          width: cardWidth,
                                          decoration: BoxDecoration(
                                            color: AppColors.background,
                                            borderRadius:
                                                BorderRadius.circular(12),
                                            border: Border.all(
                                              color: AppColors.borderLight,
                                            ),
                                          ),
                                          child: ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(11),
                                            child: Image.network(
                                              imageUrl,
                                              fit: BoxFit.cover,
                                              errorBuilder:
                                                  (context, error, stack) =>
                                                      Center(
                                                child: Icon(
                                                  Icons
                                                      .broken_image_outlined,
                                                  color:
                                                      AppColors.textSecondary,
                                                  size: 20.sp,
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  );
                                },
                              ),

                            SizedBox(height: 1.8.h),

                            // Section C: Client Signature
                            Row(
                              children: [
                                Icon(
                                  Icons.draw_outlined,
                                  color: AppColors.success,
                                  size: 17.sp,
                                ),
                                SizedBox(width: 2.w),
                                Text(
                                  'Client Signature',
                                  style: TextStyle(
                                    fontSize: 14.5.sp,
                                    fontFamily: AppFonts.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 1.h),
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.symmetric(
                                horizontal: 3.4.w,
                                vertical: 1.5.h,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.borderLight,
                                ),
                              ),
                              child: Row(
                                children: [
                                  if ((data?.clientSignature ?? '')
                                      .trim()
                                      .isNotEmpty) ...[
                                    Icon(
                                      Icons.verified_rounded,
                                      color: AppColors.success,
                                      size: 16.sp,
                                    ),
                                    SizedBox(width: 2.w),
                                  ],
                                  Expanded(
                                    child: Text(
                                      (data?.clientSignature ?? '')
                                              .trim()
                                              .isNotEmpty
                                          ? 'Client signature captured & verified.'
                                          : 'Client signature not captured yet.',
                                      style: TextStyle(
                                        fontSize: 13.sp,
                                        fontFamily:
                                            (data?.clientSignature ?? '')
                                                    .trim()
                                                    .isNotEmpty
                                                ? AppFonts.semiBold
                                                : AppFonts.regular,
                                        color: (data?.clientSignature ?? '')
                                                .trim()
                                                .isNotEmpty
                                            ? AppColors.success
                                            : AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 2.h),

                      // 5. ASSIGNED TECHNICIAN CARD
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(3.8.w),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(20),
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
                              color: AppColors.textPrimary.withValues(alpha: 0.06),
                              blurRadius: 18,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header Row
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  'ASSIGNED TECHNICIAN',
                                  style: TextStyle(
                                    fontSize: 12.sp,
                                    fontFamily: AppFonts.bold,
                                    color: AppColors.textSecondary,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 2.8.w,
                                    vertical: 0.4.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: tech != null
                                        ? AppColors.success.withValues(alpha: 0.14)
                                        : AppColors.dangerSurface,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    tech != null ? 'Assigned' : 'Unassigned',
                                    style: TextStyle(
                                      fontSize: 11.5.sp,
                                      fontFamily: AppFonts.bold,
                                      color: tech != null
                                          ? AppColors.success
                                          : AppColors.danger,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: 1.5.h),

                            // Tech Avatar + Name + Phone + Email
                            Row(
                              children: [
                                Container(
                                  height: 12.w,
                                  width: 12.w,
                                  decoration: BoxDecoration(
                                    color: AppColors.secondarySurface,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: AppColors.secondary.withValues(alpha: 0.2),
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    techInitial,
                                    style: TextStyle(
                                      fontSize: 17.sp,
                                      fontFamily: AppFonts.bold,
                                      color: AppColors.secondary,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 3.w),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        techName.isNotEmpty
                                            ? techName
                                            : 'Unassigned',
                                        style: TextStyle(
                                          fontSize: 15.sp,
                                          fontFamily: AppFonts.bold,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      SizedBox(height: 0.3.h),
                                      Text(
                                        (tech?.phone ?? '').trim().isNotEmpty
                                            ? tech!.phone!.trim()
                                            : '—',
                                        style: TextStyle(
                                          fontSize: 13.sp,
                                          fontFamily: AppFonts.bold,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                      SizedBox(height: 0.2.h),
                                      Text(
                                        (tech?.email ?? '').trim().isNotEmpty
                                            ? tech!.email!.trim()
                                            : '—',
                                        style: TextStyle(
                                          fontSize: 12.5.sp,
                                          fontFamily: AppFonts.regular,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: 1.5.h),

                            // Scheduled Date & Created On Inner Box
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(3.2.w),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.borderLight,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Scheduled Date',
                                        style: TextStyle(
                                          fontSize: 12.5.sp,
                                          fontFamily: AppFonts.regular,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      Text(
                                        _formatDateTime(data?.scheduledDate),
                                        style: TextStyle(
                                          fontSize: 12.5.sp,
                                          fontFamily: AppFonts.bold,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 0.8.h),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Created On',
                                        style: TextStyle(
                                          fontSize: 12.5.sp,
                                          fontFamily: AppFonts.regular,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      Text(
                                        _formatShortDate(data?.createdAt),
                                        style: TextStyle(
                                          fontSize: 12.5.sp,
                                          fontFamily: AppFonts.bold,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),

                            SizedBox(height: 1.5.h),

                            // Reassign / Reschedule Visit Outlined Button
                            InkWell(
                              onTap: () async {
                                final int? id = widget.visitId ?? data?.id;
                                if (id != null) {
                                  await Get.to(
                                    () => UpdateServiceVisits(visitId: id),
                                  );
                                  await _serviceVisitsController
                                      .getServiceVisitDetails(id: id);
                                }
                              },
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                width: double.infinity,
                                padding: EdgeInsets.symmetric(vertical: 1.2.h),
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: AppColors.border,
                                    width: 1.2,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  'Reassign / Reschedule Visit',
                                  style: TextStyle(
                                    fontSize: 13.5.sp,
                                    fontFamily: AppFonts.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 2.h),

                      // 6. CONNECTED CONTRACT & EQUIPMENT CARD
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(3.8.w),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(20),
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
                              color: AppColors.textPrimary.withValues(alpha: 0.06),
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
                                  Icons.inventory_2_outlined,
                                  color: AppColors.secondary,
                                  size: 18.sp,
                                ),
                                SizedBox(width: 2.w),
                                Text(
                                  'Connected Contract & Equipment',
                                  style: TextStyle(
                                    fontSize: 14.5.sp,
                                    fontFamily: AppFonts.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: 1.5.h),

                            // Equipment Sub-Card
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
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          '${(equip?.category ?? '').trim().toUpperCase()}${(equip?.brand ?? '').trim().isNotEmpty ? ' • ${equip!.brand!.trim()}' : ''}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 11.5.sp,
                                            fontFamily: AppFonts.bold,
                                            color: AppColors.secondary,
                                          ),
                                        ),
                                      ),
                                      InkWell(
                                        onTap: () {
                                          // Navigate to Equipment Details
                                        },
                                        child: Text(
                                          'Details',
                                          style: TextStyle(
                                            fontSize: 12.5.sp,
                                            fontFamily: AppFonts.bold,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 0.6.h),
                                  Text(
                                    equip?.name ?? '—',
                                    style: TextStyle(
                                      fontSize: 14.5.sp,
                                      fontFamily: AppFonts.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  SizedBox(height: 0.4.h),
                                  Text(
                                    equipMeta.isNotEmpty ? equipMeta : '—',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      fontFamily: AppFonts.regular,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            SizedBox(height: 1.2.h),

                            // AMC Sub-Card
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
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        amc?.contractNumber ?? '—',
                                        style: TextStyle(
                                          fontSize: 14.sp,
                                          fontFamily: AppFonts.bold,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 2.5.w,
                                          vertical: 0.3.h,
                                        ),
                                        decoration: BoxDecoration(
                                          color: isAmcActive
                                              ? AppColors.success.withValues(alpha: 0.14)
                                              : AppColors.dangerSurface,
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          amcStatus,
                                          style: TextStyle(
                                            fontSize: 11.5.sp,
                                            fontFamily: AppFonts.bold,
                                            color: isAmcActive
                                                ? AppColors.success
                                                : AppColors.danger,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 0.6.h),
                                  Text(
                                    '${_formatShortDate(amc?.startDate)} - ${_formatShortDate(amc?.endDate)} • ${amc?.serviceFrequency ?? '—'} • ${amc?.numberOfServices ?? 0} Preventive Visits',
                                    style: TextStyle(
                                      fontSize: 12.sp,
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

                      // 7. CUSTOMER DETAILS CARD (Shivalik Business Hub)
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(3.8.w),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(20),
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
                              color: AppColors.textPrimary.withValues(alpha: 0.06),
                              blurRadius: 18,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header Row
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        client?.name ?? '—',
                                        style: TextStyle(
                                          fontSize: 15.5.sp,
                                          fontFamily: AppFonts.bold,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      SizedBox(height: 0.3.h),
                                      Text(
                                        'CUSTOMER',
                                        style: TextStyle(
                                          fontSize: 11.5.sp,
                                          fontFamily: AppFonts.bold,
                                          color: AppColors.textSecondary,
                                          letterSpacing: 0.6,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 2.8.w,
                                    vertical: 0.5.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.secondarySurface,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: AppColors.secondary.withValues(alpha: 0.18),
                                    ),
                                  ),
                                  child: Text(
                                    (client?.city ?? '').trim().isNotEmpty
                                        ? client!.city!.trim().toUpperCase()
                                        : '—',
                                    style: TextStyle(
                                      fontSize: 11.5.sp,
                                      fontFamily: AppFonts.bold,
                                      color: AppColors.secondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: 1.5.h),


                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(3.2.w),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: AppColors.borderLight,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Phone',
                                        style: TextStyle(
                                          fontSize: 13.sp,
                                          fontFamily: AppFonts.regular,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      Text(
                                        (client?.phone ?? '').trim().isNotEmpty
                                            ? client!.phone!.trim()
                                            : '—',
                                        style: TextStyle(
                                          fontSize: 13.5.sp,
                                          fontFamily: AppFonts.bold,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 0.8.h),
                                  Text(
                                    (client?.email ?? '').trim().isNotEmpty
                                        ? client!.email!.trim()
                                        : '—',
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      fontFamily: AppFonts.regular,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  SizedBox(height: 1.h),
                                  Divider(
                                    height: 1,
                                    thickness: 0.8,
                                    color: AppColors.borderLight,
                                  ),
                                  SizedBox(height: 1.h),
                                  Text(
                                    customerAddress.isNotEmpty
                                        ? customerAddress
                                        : '—',
                                    style: TextStyle(
                                      fontSize: 12.5.sp,
                                      fontFamily: AppFonts.regular,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            SizedBox(height: 1.4.h),

                            // Open in Google Maps Button
                            InkWell(
                              onTap: () =>
                                  _openMapUrl(client?.mapUrl?.toString()),
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 3.5.w,
                                  vertical: 1.h,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.secondarySurface,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: AppColors.secondary.withValues(alpha: 0.25),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.map_outlined,
                                      color: AppColors.secondary,
                                      size: 16.sp,
                                    ),
                                    SizedBox(width: 2.w),
                                    Text(
                                      'Open in Google Maps',
                                      style: TextStyle(
                                        fontSize: 13.sp,
                                        fontFamily: AppFonts.bold,
                                        color: AppColors.secondary,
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
