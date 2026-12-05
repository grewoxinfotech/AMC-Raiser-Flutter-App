import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:raiser_amc/core/utils/currency_formatter.dart';
import 'package:raiser_amc/core/utils/custom_app_bar.dart';
import 'package:raiser_amc/core/utils/custom_loader.dart';
import 'package:raiser_amc/core/utils/custom_side_drawer.dart';
import 'package:raiser_amc/core/utils/map_launcher.dart';
import 'package:raiser_amc/ui/amc_contracts/view/create_update_amc_contracts.dart';
import 'package:raiser_amc/ui/equipment/controller/equipment_controller.dart';
import 'package:sizer/sizer.dart';

class EuipmentDetails extends StatefulWidget {
  final int? equipmentId;

  const EuipmentDetails({super.key, this.equipmentId});

  @override
  State<EuipmentDetails> createState() => _EuipmentDetailsState();
}

class _EuipmentDetailsState extends State<EuipmentDetails> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  late final EquipmentController _equipmentController;

  @override
  void initState() {
    super.initState();
    _equipmentController = Get.isRegistered<EquipmentController>()
        ? Get.find<EquipmentController>()
        : Get.put(EquipmentController());

    if (widget.equipmentId != null && widget.equipmentId! > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        CustomLoader.show(icon: Icons.view_in_ar_outlined);
        _equipmentController.getEquipmentOverview(id: widget.equipmentId!);
      });
    }
  }

  String _formatDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '-';
    final parsed = DateTime.tryParse(raw.trim());
    if (parsed == null) return raw;
    final local = parsed.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final year = (local.year % 100).toString().padLeft(2, '0');
    return '$day/$month/$year';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      key: _scaffoldKey,
      drawer: CustomSideDrawer(activeMenuId: 'equipment'),
      body: Stack(
        children: [
          Column(
            children: [
              SizedBox(height: 6.h),

              CustomAppBar(
                title: 'Equipment Details',
                isBack: true,
                isRightMenu: true,
                onMenuTap: () {
                  _scaffoldKey.currentState?.openDrawer();
                },
              ),

              SizedBox(height: 2.h),

              Expanded(
                child: Obx(() {
                  final data = _equipmentController.equipmentOverview.value?.data;
                  final client = data?.client;
                  final amcs = data?.amcs ?? [];
                  final int activeAmcs = amcs
                      .where((a) => (a.status ?? '').toLowerCase() == 'active')
                      .length;

                  final String itemType = data?.itemType ?? '-';
                  final String category = data?.category ?? '-';
                  final String brand =
                      (data?.brand ?? '').trim().isNotEmpty ? data!.brand! : '-';
                  final String model =
                      (data?.modelNumber ?? '').trim().isNotEmpty
                      ? data!.modelNumber!
                      : '-';
                  final String serial =
                      (data?.serialNumber ?? '').trim().isNotEmpty
                      ? data!.serialNumber!
                      : '-';
                  final String capacity =
                      (data?.capacity ?? '').trim().isNotEmpty
                      ? data!.capacity!
                      : 'N/A';
                  final String hsn =
                      (data?.hsnCode ?? '').trim().isNotEmpty
                      ? data!.hsnCode!
                      : '-';
                  final String taxRate =
                      (data?.taxRate ?? '').trim().isNotEmpty
                      ? data!.taxRate!
                      : '0';
                  final num? parsedPrice = num.tryParse(data?.price ?? '');
                  final String priceText =
                      (parsedPrice != null && parsedPrice > 0)
                      ? CurrencyFormatter.format(data!.price)
                      : 'N/A';
                  final String installDateText = _formatDate(
                    data?.installationDate,
                  );
                  final String warrantyDateText = _formatDate(
                    data?.warrantyExpiry,
                  );
                  final DateTime? warrantyDt = data?.warrantyExpiry != null
                      ? DateTime.tryParse(data!.warrantyExpiry!)
                      : null;
                  final bool isUnderWarranty =
                      warrantyDt != null && warrantyDt.isAfter(DateTime.now());
                  final String warrantyStatusText = warrantyDt == null
                      ? 'N/A'
                      : (isUnderWarranty ? 'Under Warranty' : 'Expired');
                  final String location =
                      (data?.location ?? '').trim().isNotEmpty
                      ? data!.location!.trim()
                      : '-';
                  final String description =
                      (data?.description ?? '').trim().isNotEmpty
                      ? data!.description!.trim()
                      : '-';
                  final String ownerName = client?.name ?? 'Unassigned';

                  return SingleChildScrollView(
                    padding: EdgeInsets.only(bottom: 3.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                      // 1. TOP SUMMARY CARD (Asset / Machine, Elevator, Brand, Owned by)
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(3.8.w),
                        decoration: BoxDecoration(
                          color: AppColors.secondarySurface, // Soft Lavender/Blue tint
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.18),
                            width: 1.1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.white.withValues(alpha: 0.95),
                              blurRadius: 6,
                              offset: const Offset(-2, -2),
                            ),
                            BoxShadow(
                              color: AppColors.textPrimary.withValues(alpha: 0.05),
                              blurRadius: 14,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Badges Row
                            Wrap(
                              spacing: 2.w,
                              runSpacing: 1.h,
                              children: [
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 3.w,
                                    vertical: 0.55.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: AppColors.primary.withValues(alpha: 0.2),
                                    ),
                                  ),
                                  child: Text(
                                    itemType,
                                    style: TextStyle(
                                      fontSize: 12.5.sp,
                                      fontFamily: AppFonts.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 3.w,
                                    vertical: 0.55.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: AppColors.border,
                                    ),
                                  ),
                                  child: Text(
                                    category,
                                    style: TextStyle(
                                      fontSize: 12.5.sp,
                                      fontFamily: AppFonts.semiBold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: 1.4.h),

                            Text(
                              '$brand  •  Model: $model  •  S/N: $serial',
                              style: TextStyle(
                                fontSize: 13.5.sp,
                                fontFamily: AppFonts.regular,
                                color: AppColors.textPrimary,
                              ),
                            ),

                            SizedBox(height: 0.6.h),

                            RichText(
                              text: TextSpan(
                                text: 'Owned by ',
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontFamily: AppFonts.regular,
                                  color: AppColors.textSecondary,
                                ),
                                children: [
                                  TextSpan(
                                    text: ownerName,
                                    style: TextStyle(
                                      fontSize: 15.sp,
                                      fontFamily: AppFonts.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 1.8.h),

                      // 2. KPI GRID ROW 1: Asset Category & Linked AMCs
                      Row(
                        children: [
                          // Asset Category Card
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
                                    'Asset Category',
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      fontFamily: AppFonts.regular,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  SizedBox(height: 0.8.h),
                                  Text(
                                    category,
                                    style: TextStyle(
                                      fontSize: 16.sp,
                                      fontFamily: AppFonts.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  SizedBox(height: 0.6.h),
                                  Text(
                                    itemType,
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

                          // Linked AMCs Card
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
                                    'Linked AMCs',
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      fontFamily: AppFonts.regular,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  SizedBox(height: 0.8.h),
                                  Text(
                                    '${amcs.length}',
                                    style: TextStyle(
                                      fontSize: 16.sp,
                                      fontFamily: AppFonts.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  SizedBox(height: 0.6.h),
                                  Text(
                                    '$activeAmcs Active Contract',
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

                      // 3. KPI GRID ROW 2: Unit Price & Warranty Status
                      Row(
                        children: [
                          // Unit Price Card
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
                                    'Unit Price',
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      fontFamily: AppFonts.regular,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  SizedBox(height: 0.8.h),
                                  Text(
                                    priceText,
                                    style: TextStyle(
                                      fontSize: 16.sp,
                                      fontFamily: AppFonts.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  SizedBox(height: 0.6.h),
                                  Text(
                                    'Tax: $taxRate% • HSN: $hsn',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11.5.sp,
                                      fontFamily: AppFonts.regular,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          SizedBox(width: 3.w),

                          // Warranty Status Card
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
                                    'Warranty Status',
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      fontFamily: AppFonts.regular,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  SizedBox(height: 0.8.h),
                                  Text(
                                    warrantyDateText,
                                    style: TextStyle(
                                      fontSize: 16.sp,
                                      fontFamily: AppFonts.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  SizedBox(height: 0.6.h),
                                  Text(
                                    warrantyStatusText,
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      fontFamily: AppFonts.bold,
                                      color: isUnderWarranty
                                          ? AppColors.success
                                          : AppColors.danger,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 2.h),

                      // 4. TECHNICAL SPECIFICATIONS CARD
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
                                  Icons.settings_outlined,
                                  color: AppColors.primary,
                                  size: 18.sp,
                                ),
                                SizedBox(width: 2.w),
                                Text(
                                  'Technical Specifications',
                                  style: TextStyle(
                                    fontSize: 15.sp,
                                    fontFamily: AppFonts.bold,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: 1.6.h),

                            // Row 1: Brand / Make & Model Number
                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 3.w,
                                      vertical: 1.3.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.background,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: AppColors.borderLight,
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Brand / Make',
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            fontFamily: AppFonts.regular,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                        SizedBox(height: 0.4.h),
                                        Text(
                                          brand,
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
                                SizedBox(width: 2.8.w),
                                Expanded(
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 3.w,
                                      vertical: 1.3.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.background,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: AppColors.borderLight,
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Model Number',
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            fontFamily: AppFonts.regular,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                        SizedBox(height: 0.4.h),
                                        Text(
                                          model,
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

                            SizedBox(height: 1.2.h),

                            // Row 2: Serial Number & Capacity / Rating
                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 3.w,
                                      vertical: 1.3.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.background,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: AppColors.borderLight,
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Serial Number',
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            fontFamily: AppFonts.regular,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                        SizedBox(height: 0.4.h),
                                        Text(
                                          serial,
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
                                SizedBox(width: 2.8.w),
                                Expanded(
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 3.w,
                                      vertical: 1.3.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.background,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: AppColors.borderLight,
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Capacity / Rating',
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            fontFamily: AppFonts.regular,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                        SizedBox(height: 0.4.h),
                                        Text(
                                          capacity,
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

                            SizedBox(height: 1.2.h),

                            // Row 3: Installation Date & HSN / SAC Code
                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 3.w,
                                      vertical: 1.3.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.background,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: AppColors.borderLight,
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Installation Date',
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            fontFamily: AppFonts.regular,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                        SizedBox(height: 0.4.h),
                                        Text(
                                          installDateText,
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
                                SizedBox(width: 2.8.w),
                                Expanded(
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 3.w,
                                      vertical: 1.3.h,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.background,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: AppColors.borderLight,
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'HSN / SAC Code',
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            fontFamily: AppFonts.regular,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                        SizedBox(height: 0.4.h),
                                        Text(
                                          hsn,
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

                            SizedBox(height: 1.4.h),

                            // Installation Location Box + Open Map Button
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.symmetric(
                                horizontal: 3.2.w,
                                vertical: 1.3.h,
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
                                  Icon(
                                    Icons.location_on_outlined,
                                    color: AppColors.primary,
                                    size: 18.sp,
                                  ),
                                  SizedBox(width: 2.5.w),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Installation Location',
                                          style: TextStyle(
                                            fontSize: 13.sp,
                                            fontFamily: AppFonts.regular,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),
                                        SizedBox(height: 0.2.h),
                                        Text(
                                          location,
                                          style: TextStyle(
                                            fontSize: 14.sp,
                                            fontFamily: AppFonts.bold,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  InkWell(
                                    onTap: () {
                                      MapLauncher.open(
                                        mapUrl: data?.mapUrl?.toString(),
                                        addressParts: [
                                          data?.location?.toString(),
                                          data?.client?.street,
                                          data?.client?.city,
                                          data?.client?.state,
                                          data?.client?.postalCode,
                                          data?.client?.country,
                                        ],
                                      );
                                    },
                                    borderRadius: BorderRadius.circular(8),
                                    child: Container(
                                      padding: EdgeInsets.symmetric(
                                        horizontal: 3.w,
                                        vertical: 0.7.h,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.white,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: AppColors.primary.withValues(alpha: 0.25),
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: AppColors.textPrimary.withValues(alpha: 0.04),
                                            blurRadius: 4,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: Text(
                                        'Open Map',
                                        style: TextStyle(
                                          fontSize: 12.5.sp,
                                          fontFamily: AppFonts.bold,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            SizedBox(height: 1.5.h),

                            // Description & Notes
                            Text(
                              'Description & Notes',
                              style: TextStyle(
                                fontSize: 13.sp,
                                fontFamily: AppFonts.semiBold,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            SizedBox(height: 0.8.h),
                            Container(
                              width: double.infinity,
                              padding: EdgeInsets.symmetric(
                                horizontal: 3.2.w,
                                vertical: 1.4.h,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.borderLight,
                                ),
                              ),
                              child: Text(
                                description,
                                style: TextStyle(
                                  fontSize: 13.5.sp,
                                  fontFamily: AppFonts.regular,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 2.h),

                      // 5. CUSTOMER DETAILS CARD (Shivalik Business Hub)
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
                                        client?.name ?? 'Unassigned',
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
                                          fontSize: 13.sp,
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
                                        ? client!.city!.toUpperCase()
                                        : '-',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      fontFamily: AppFonts.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: 1.5.h),

                            // Contact Inner Container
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
                                          fontSize: 14.sp,
                                          fontFamily: AppFonts.regular,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      Text(
                                        client?.phone ?? '-',
                                        style: TextStyle(
                                          fontSize: 14.sp,
                                          fontFamily: AppFonts.bold,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 1.h),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Email',
                                        style: TextStyle(
                                          fontSize: 13.sp,
                                          fontFamily: AppFonts.regular,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      Text(
                                        client?.email ?? '-',
                                        style: TextStyle(
                                          fontSize: 14.sp,
                                          fontFamily: AppFonts.semiBold,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 1.2.h),
                                  Divider(
                                    height: 1,
                                    thickness: 0.8,
                                    color: AppColors.borderLight,
                                  ),
                                  SizedBox(height: 1.h),
                                  Builder(
                                    builder: (context) {
                                      final addr = [
                                        client?.street,
                                        client?.landmark?.toString(),
                                        client?.city,
                                        client?.state,
                                        client?.postalCode,
                                        client?.country,
                                      ]
                                          .where(
                                            (e) =>
                                                e != null &&
                                                e.trim().isNotEmpty,
                                          )
                                          .join(', ');
                                      return Text(
                                        addr.isNotEmpty ? addr : '-',
                                        style: TextStyle(
                                          fontSize: 13.sp,
                                          fontFamily: AppFonts.regular,
                                          color: AppColors.textSecondary,
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),

                            SizedBox(height: 1.4.h),

                            // Open in Google Maps Button
                            InkWell(
                              onTap: () {
                                MapLauncher.open(
                                  mapUrl:
                                      data?.client?.mapUrl?.toString() ??
                                      data?.mapUrl?.toString(),
                                  addressParts: [
                                    data?.client?.street,
                                    data?.client?.city,
                                    data?.client?.state,
                                    data?.client?.postalCode,
                                    data?.client?.country,
                                    data?.location?.toString(),
                                  ],
                                );
                              },
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 3.5.w,
                                  vertical: 1.h,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.white,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: AppColors.primary.withValues(alpha: 0.3),
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.primary.withValues(alpha: 0.08),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.map_outlined,
                                      color: AppColors.primary,
                                      size: 16.sp,
                                    ),
                                    SizedBox(width: 2.w),
                                    Text(
                                      'Open in Google Maps',
                                      style: TextStyle(
                                        fontSize: 13.sp,
                                        fontFamily: AppFonts.bold,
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

                      // 6. LINKED AMC CONTRACTS CARD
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
                              children: [
                                Icon(
                                  Icons.verified_user_outlined,
                                  color: AppColors.primary,
                                  size: 18.sp,
                                ),
                                SizedBox(width: 2.w),
                                Expanded(
                                  child: Text(
                                    'Linked AMC Contracts (${amcs.length})',
                                    style: TextStyle(
                                      fontSize: 15.sp,
                                      fontFamily: AppFonts.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                                InkWell(
                                  onTap: () {
                                    Get.to(()=> CreateUpdateAmcContracts());
                                  },
                                  borderRadius: BorderRadius.circular(6),
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 1.5.w,
                                      vertical: 0.4.h,
                                    ),
                                    child: Text(
                                      '+ Create AMC',
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontFamily: AppFonts.bold,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: 1.5.h),

                            if (amcs.isEmpty)
                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.all(4.w),
                                decoration: BoxDecoration(
                                  color: AppColors.background,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: AppColors.border),
                                ),
                                child: Center(
                                  child: Text(
                                    'No linked AMC contracts',
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      fontFamily: AppFonts.medium,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              )
                            else
                              ListView.separated(
                                shrinkWrap: true,
                                padding: EdgeInsets.zero,

                                itemCount: amcs.length,
                                separatorBuilder: (_, _) =>
                                    SizedBox(height: 1.5.h),
                                itemBuilder: (context, index) {
                                  final amc = amcs[index];
                                  final String amcStatus = amc.status ?? '-';
                                  final bool isActiveAmc =
                                      amcStatus.toLowerCase() == 'active';
                                  final visits = amc.serviceVisits ?? [];
                                  final int doneVisits = visits
                                      .where(
                                        (v) =>
                                            (v.status ?? '').toLowerCase() ==
                                            'completed',
                                      )
                                      .length;
                                  final complaints = amc.complaints ?? [];

                                  return Container(
                                    width: double.infinity,
                                    padding: EdgeInsets.all(3.5.w),
                                    decoration: BoxDecoration(
                                      color: AppColors.background,
                                      borderRadius: BorderRadius.circular(14),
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
                                            Text(
                                              amc.contractNumber ?? '-',
                                              style: TextStyle(
                                                fontSize: 14.5.sp,
                                                fontFamily: AppFonts.bold,
                                                color: AppColors.primary,
                                              ),
                                            ),
                                            SizedBox(width: 2.w),
                                            Container(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 2.5.w,
                                                vertical: 0.3.h,
                                              ),
                                              decoration: BoxDecoration(
                                                color:
                                                    (isActiveAmc
                                                            ? AppColors.success
                                                            : AppColors.warning)
                                                        .withValues(
                                                          alpha: 0.14,
                                                        ),
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                              child: Text(
                                                amcStatus,
                                                style: TextStyle(
                                                  fontSize: 12.sp,
                                                  fontFamily: AppFonts.bold,
                                                  color: isActiveAmc
                                                      ? AppColors.success
                                                      : AppColors.warning,
                                                ),
                                              ),
                                            ),
                                            const Spacer(),
                                            Text(
                                              CurrencyFormatter.format(
                                                amc.totalAmount,
                                              ),
                                              style: TextStyle(
                                                fontSize: 15.sp,
                                                fontFamily: AppFonts.bold,
                                                color: AppColors.textPrimary,
                                              ),
                                            ),
                                          ],
                                        ),

                                        SizedBox(height: 0.6.h),

                                        Text(
                                          '${amc.amcType ?? '-'} • ${amc.serviceFrequency ?? '-'}',
                                          style: TextStyle(
                                            fontSize: 13.sp,
                                            fontFamily: AppFonts.regular,
                                            color: AppColors.textSecondary,
                                          ),
                                        ),

                                        SizedBox(height: 1.2.h),

                                        Divider(
                                          height: 1,
                                          thickness: 0.8,
                                          color: AppColors.borderLight,
                                        ),

                                        SizedBox(height: 1.2.h),

                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Duration',
                                                  style: TextStyle(
                                                    fontSize: 12.sp,
                                                    fontFamily:
                                                        AppFonts.regular,
                                                    color:
                                                        AppColors.textSecondary,
                                                  ),
                                                ),
                                                SizedBox(height: 0.3.h),
                                                Text(
                                                  '${_formatDate(amc.startDate)} -\n${_formatDate(amc.endDate)}',
                                                  style: TextStyle(
                                                    fontSize: 12.5.sp,
                                                    fontFamily: AppFonts.bold,
                                                    color:
                                                        AppColors.textPrimary,
                                                  ),
                                                ),
                                              ],
                                            ),

                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  'Visits',
                                                  style: TextStyle(
                                                    fontSize: 12.sp,
                                                    fontFamily:
                                                        AppFonts.regular,
                                                    color:
                                                        AppColors.textSecondary,
                                                  ),
                                                ),
                                                SizedBox(height: 0.3.h),
                                                RichText(
                                                  text: TextSpan(
                                                    text:
                                                        '$doneVisits/${visits.length} ',
                                                    style: TextStyle(
                                                      fontSize: 12.5.sp,
                                                      fontFamily: AppFonts.bold,
                                                      color:
                                                          AppColors.textPrimary,
                                                    ),
                                                    children: [
                                                      TextSpan(
                                                        text: 'Done',
                                                        style: TextStyle(
                                                          fontSize: 12.5.sp,
                                                          fontFamily:
                                                              AppFonts.bold,
                                                          color:
                                                              AppColors.success,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),

                                            Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.end,
                                              children: [
                                                Text(
                                                  'Complaints',
                                                  style: TextStyle(
                                                    fontSize: 12.sp,
                                                    fontFamily:
                                                        AppFonts.regular,
                                                    color:
                                                        AppColors.textSecondary,
                                                  ),
                                                ),
                                                SizedBox(height: 0.3.h),
                                                RichText(
                                                  text: TextSpan(
                                                    text:
                                                        '${complaints.length} ',
                                                    style: TextStyle(
                                                      fontSize: 12.5.sp,
                                                      fontFamily: AppFonts.bold,
                                                      color:
                                                          AppColors.textPrimary,
                                                    ),
                                                    children: [
                                                      TextSpan(
                                                        text: 'Total',
                                                        style: TextStyle(
                                                          fontSize: 12.5.sp,
                                                          fontFamily:
                                                              AppFonts.bold,
                                                          color: Colors
                                                              .orange
                                                              .shade700,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  );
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
            ],
          ).paddingSymmetric(horizontal: 4.w, vertical: 1.h),
        ],
      ),
    );
  }
}