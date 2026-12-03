import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:raiser_amc/core/utils/custom_button.dart';
import 'package:raiser_amc/core/utils/custom_text_field.dart';
import 'package:raiser_amc/ui/service_visits/controller/service_visits_controller.dart';
import 'package:sizer/sizer.dart';

void showCompleteServiceVisitBottomSheet({
  required BuildContext context,
  required int visitId,
  required ServiceVisitsController controller,
  Future<void> Function()? onCompleted,
}) {
  final TextEditingController notesController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final ImagePicker imagePicker = ImagePicker();

  List<XFile> selectedServicePhotos = [];
  bool isLoadingServicePhotos = false;
  XFile? selectedSignature;

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (context, setModalState) {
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

                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(3.5.w),
                        decoration: BoxDecoration(
                          color: AppColors.primarySurface.withValues(alpha: 0.75),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.18),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: EdgeInsets.all(2.w),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.14),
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

                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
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
                                          .withValues(alpha: 0.85),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: AppColors.primary.withValues(
                                          alpha: 0.25,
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
                                                  color: AppColors.primary,
                                                ),
                                              ),
                                              SizedBox(height: 0.8.h),
                                              Text(
                                                'Loading Photos...',
                                                style: TextStyle(
                                                  fontSize: 11.sp,
                                                  fontFamily: AppFonts.semiBold,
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
                                                  fontFamily: AppFonts.semiBold,
                                                  color: AppColors.primary,
                                                ),
                                              ),
                                              Text(
                                                'Multiple allowed',
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  fontSize: 9.5.sp,
                                                  fontFamily: AppFonts.regular,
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
                            separatorBuilder: (_, _) => SizedBox(width: 2.w),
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
                                if (isLoadingServicePhotos) return;

                                if (!formKey.currentState!.validate()) {
                                  return;
                                }

                                final String notes = notesController.text;
                                Navigator.pop(sheetContext);
                                await Future.delayed(
                                  const Duration(milliseconds: 250),
                                );

                                final bool ok =
                                    await controller.completeServiceVisit(
                                  id: visitId,
                                  serviceNotes: notes,
                                  photos: selectedServicePhotos,
                                  signature: selectedSignature,
                                );
                                if (ok && onCompleted != null) {
                                  await onCompleted();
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
    Future.delayed(
      const Duration(milliseconds: 350),
      notesController.dispose,
    );
  });
}
