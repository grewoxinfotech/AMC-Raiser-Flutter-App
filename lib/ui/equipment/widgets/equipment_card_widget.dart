import 'package:flutter/material.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:sizer/sizer.dart';

class EquipmentCardWidget extends StatelessWidget {
  final int id;
  final String brand;
  final String category;
  final String typeBadge;
  final String title;
  final String location;
  final String mapUrl;

  final bool isAssigned;
  final String clientName;
  final String clientPhone;

  final String modelNo;
  final String serialNo;
  final String installDate;
  final String price;

  final VoidCallback? onMapTap;
  final VoidCallback? onCallTap;
  final VoidCallback? onEditTap;
  final VoidCallback? onViewTap;
  final VoidCallback? onDeleteTap;
  final VoidCallback? onAssignTap;

  const EquipmentCardWidget({
    super.key,
    required this.id,
    required this.brand,
    required this.category,
    required this.typeBadge,
    required this.title,
    required this.location,
    this.mapUrl = '',
    required this.isAssigned,
    this.clientName = '',
    this.clientPhone = '',
    required this.modelNo,
    required this.serialNo,
    required this.installDate,
    this.price = '',
    this.onMapTap,
    this.onCallTap,
    this.onEditTap,
    this.onDeleteTap,
    this.onAssignTap,
    this.onViewTap,
  });

  static const Color primaryColor = Color(0xFF3568F5);
  static const Color textColor = Color(0xFF17233C);
  static const Color secondaryColor = Color(0xFF8493AE);
  static const Color borderColor = Color(0xFFE8EDF5);
  static const Color lightBlue = Color(0xFFEEF4FF);
  static const Color lightGrey = Color(0xFFF7F9FC);

  bool _hasValue(String? val) {
    if (val == null) return false;
    final trimmed = val.trim();
    return trimmed.isNotEmpty &&
        trimmed != '-' &&
        trimmed.toLowerCase() != 'n/a' &&
        trimmed.toLowerCase() != 'null';
  }

  @override
  Widget build(BuildContext context) {
    final bool hasBrand = _hasValue(brand);
    final bool hasCategory = _hasValue(category);
    final bool hasTypeBadge = _hasValue(typeBadge);
    final bool hasTitle = _hasValue(title);
    final bool hasLocation = _hasValue(location);
    final bool hasClientName = _hasValue(clientName);
    final bool hasClientPhone = _hasValue(clientPhone);
    final bool hasModelNo = _hasValue(modelNo);
    final bool hasSerialNo = _hasValue(serialNo);
    final bool hasInstallDate = _hasValue(installDate);
    final bool hasPrice = _hasValue(price) &&
        price.trim() != '₹0' &&
        price.trim() != '₹-';

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 1.5.h),
      padding: EdgeInsets.all(3.5.w),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: borderColor.withOpacity(0.7), width: 0.8),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF263B65).withOpacity(0.10),
            blurRadius: 18,
            spreadRadius: 0,
            offset: const Offset(0, 7),
          ),
          BoxShadow(
            color: const Color(0xFF263B65).withOpacity(0.04),
            blurRadius: 5,
            spreadRadius: 0,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // HEADER ROW
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 12.w,
                width: 12.w,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFDCE8FF)),
                ),
                child: Icon(
                  Icons.precision_manufacturing_outlined,
                  color: AppColors.white,
                  size: 22.sp,
                ),
              ),

              SizedBox(width: 3.w),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (hasBrand || hasCategory) ...[
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 2.w,
                        runSpacing: 0.5.h,
                        children: [
                          if (hasBrand)
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 2.w,
                                vertical: 0.4.h,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius: BorderRadius.circular(5),
                              ),
                              child: Text(
                                brand.trim().toUpperCase(),
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontFamily: AppFonts.bold,
                                  color: AppColors.white,
                                ),
                              ),
                            ),
                          if (hasCategory)
                            Text(
                              category.trim(),
                              style: TextStyle(
                                fontSize: 14.sp,
                                fontFamily: AppFonts.regular,
                                color: AppColors.textSecondary,
                              ),
                            ),
                        ],
                      ),
                      SizedBox(height: 0.5.h),
                    ],

                    Text(
                      hasTitle ? title.trim() : 'N/A',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15.sp,
                        height: 1.25,
                        fontFamily: AppFonts.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),

              if (hasTypeBadge) ...[
                SizedBox(width: 1.w),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 2.2.w,
                    vertical: 0.6.h,
                  ),
                  decoration: BoxDecoration(
                    color: lightBlue,
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Text(
                    typeBadge.trim(),
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontFamily: AppFonts.medium,
                      color: primaryColor,
                    ),
                  ),
                ),
              ],
            ],
          ),

          // LOCATION CONTAINER
          if (hasLocation) ...[
            SizedBox(height: 1.8.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.2.h),
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(9),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    color: AppColors.primary,
                    size: 18.sp,
                  ),
                  SizedBox(width: 1.5.w),
                  Expanded(
                    child: Text(
                      location.trim(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.sp,
                        height: 1.3,
                        fontFamily: AppFonts.regular,
                        color: textColor,
                      ),
                    ),
                  ),
                  if (onMapTap != null) ...[
                    SizedBox(width: 1.w),
                    Material(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(8),
                      child: InkWell(
                        onTap: onMapTap,
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          height: 8.w,
                          width: 8.w,
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.location_on,
                            size: 18.sp,
                            color: AppColors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],

          // INSTALLED FOR CLIENT SECTION
          if (isAssigned && hasClientName) ...[
            SizedBox(height: 1.5.h),
            Row(
              children: [
                Container(
                  height: 10.w,
                  width: 10.w,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.30),
                        blurRadius: 10,
                        spreadRadius: 1,
                        offset: const Offset(0, 4),
                      ),
                      BoxShadow(
                        color: Colors.black.withOpacity(0.10),
                        blurRadius: 5,
                        spreadRadius: 0,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.person_outline_rounded,
                    color: AppColors.white,
                    size: 18.sp,
                  ),
                ),
                SizedBox(width: 2.5.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Installed For',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontFamily: AppFonts.regular,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      SizedBox(height: 0.2.h),
                      RichText(
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        text: TextSpan(
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontFamily: AppFonts.medium,
                            color: AppColors.textPrimary,
                          ),
                          children: [
                            TextSpan(
                              text: clientName.trim(),
                              style: TextStyle(fontFamily: AppFonts.bold),
                            ),
                            if (hasClientPhone)
                              TextSpan(
                                text: ' (${clientPhone.trim()})',
                                style: TextStyle(
                                  fontSize: 14.sp,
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
                if (onCallTap != null)
                  InkWell(
                    onTap: onCallTap,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 2.5.w,
                        vertical: 0.9.h,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.call_outlined,
                        size: 18.sp,
                        color: AppColors.white,
                      ),
                    ),
                  ),
              ],
            ),
          ],

          // MODEL, SERIAL, INSTALL DATE SECTION
          if (hasModelNo || hasSerialNo || hasInstallDate) ...[
            SizedBox(height: 1.5.h),
            Container(
              height: 1,
              width: double.infinity,
              color: AppColors.divider,
            ),
            SizedBox(height: 1.5.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 1.5.h, horizontal: 2.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border:
                    Border.all(color: lightGrey.withOpacity(0.8), width: 0.8),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    spreadRadius: 1,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  if (hasModelNo)
                    Expanded(child: _infoItem('MODEL NO.', modelNo.trim())),
                  if (hasModelNo && (hasSerialNo || hasInstallDate))
                    _verticalDivider(),
                  if (hasSerialNo)
                    Expanded(child: _infoItem('SERIAL NO.', serialNo.trim())),
                  if (hasSerialNo && hasInstallDate) _verticalDivider(),
                  if (hasInstallDate)
                    Expanded(
                      child: _infoItem('INSTALL DATE', installDate.trim()),
                    ),
                ],
              ),
            ),
          ],

          SizedBox(height: 1.5.h),

          // PRICE & ACTION BUTTONS ROW
          Row(
            children: [
              if (hasPrice) ...[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'PRICE',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontFamily: AppFonts.medium,
                          color: AppColors.textSecondary,
                          letterSpacing: 0.8,
                        ),
                      ),
                      SizedBox(height: 0.4.h),
                      Text(
                        price.trim(),
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontFamily: AppFonts.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                const Spacer(),
              ],

              _actionButton(
                icon: Icons.visibility_outlined,
                color: AppColors.white,
                background: AppColors.primary,
                onTap: onViewTap,
              ),
              if (onEditTap != null) ...[
                SizedBox(width: 2.5.w),
                _actionButton(
                  icon: Icons.edit_outlined,
                  color: AppColors.white,
                  background: AppColors.primary,
                  onTap: onEditTap,
                ),
              ],
              if (onDeleteTap != null) ...[
                SizedBox(width: 2.5.w),
                _actionButton(
                  icon: Icons.delete_outline_rounded,
                  color: AppColors.white,
                  background: AppColors.danger,
                  onTap: onDeleteTap,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoItem(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          maxLines: 1,
          style: TextStyle(
            fontSize: 12.5.sp,
            fontFamily: AppFonts.medium,
            color: AppColors.textSecondary,
          ),
        ),
        SizedBox(height: 0.5.h),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 1.w),
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5.sp,
              fontFamily: AppFonts.medium,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _verticalDivider() {
    return Container(height: 3.5.h, width: 1, color: borderColor);
  }

  Widget _actionButton({
    required IconData icon,
    required Color color,
    required Color background,
    required VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: 8.w,
        width: 9.w,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color, size: 18.sp),
      ),
    );
  }
}
