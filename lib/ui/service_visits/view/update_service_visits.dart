
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:raiser_amc/core/utils/custom_app_bar.dart';
import 'package:raiser_amc/core/utils/custom_button.dart';
import 'package:raiser_amc/core/utils/custom_dropdown.dart';
import 'package:raiser_amc/core/utils/custom_side_drawer.dart';
import 'package:raiser_amc/core/utils/custom_text_field.dart';
import 'package:sizer/sizer.dart';

class UpdateServiceVisits extends StatefulWidget {
  UpdateServiceVisits({super.key});

  @override
  State<UpdateServiceVisits> createState() =>
      _UpdateServiceVisitsState();
}

class _UpdateServiceVisitsState extends State<UpdateServiceVisits> {
  final GlobalKey<ScaffoldState> _scaffoldKey =
  GlobalKey<ScaffoldState>();

  final TextEditingController serviceNotesController =
  TextEditingController();

  final TextEditingController serviceDateController =
  TextEditingController();

  final ImagePicker imagePicker = ImagePicker();

  DateTime? selectedDate;

  String? selectedContract;
  String? selectedTechnician;
  String? selectedVisitType = 'Routine';
  String? selectedPriority = 'Medium';

  // Multiple Service Photos
  List<XFile> servicePhotos = [];

  // Single Client Signature
  XFile? clientSignature;

  final List<String> contractList = [
    'AMC-GREW-1009 - Ramesh Patel (9825012345) - OT & Stretcher Bed Elevator (16 Passenger)',
    'AMC-GREW-1010 - Jignesh Shah (9879054321) - Daikin VRV IV Central AC Plant',
  ];

  final List<String> technicianList = [
    'Haresh Vaghela',
    'Mahesh Makwana'
  ];

  final List<String> visitTypeList = [
    'Routine',
    'Complaint',
    'Breakdown',
    'Installation',
  ];

  final List<String> priorityList = [
    'Low',
    'Medium',
    'High',
    'Urgent'
  ];

  @override
  void dispose() {
    serviceNotesController.dispose();
    serviceDateController.dispose();
    super.dispose();
  }

  // ================= SERVICE PHOTOS MULTIPLE =================


  Future<void> pickServicePhotos() async {
    try {
      final List<XFile> images =
      await imagePicker.pickMultiImage(
        imageQuality: 85,
      );

      if (images.isEmpty || !mounted) return;

      setState(() {
        isServicePhotosLoading = true;
      });

      // Wait until all selected images are decoded.
      for (final image in images) {
        await decodeImageFromList(
          await image.readAsBytes(),
        );
      }

      if (!mounted) return;

      setState(() {
        servicePhotos.addAll(images);
        isServicePhotosLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isServicePhotosLoading = false;
      });

      Get.snackbar(
        'Error',
        'Unable to load service photos',
      );
    }
  }


  // Remove Service Photo
  void removeServicePhoto(int index) {
    setState(() {
      servicePhotos.removeAt(index);
    });
  }

  // ================= CLIENT SIGNATURE SINGLE =================

  Future<void> pickClientSignature() async {
    try {
      final XFile? image = await imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 90,
      );

      if (image != null) {
        setState(() {
          clientSignature = image;
        });
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Unable to select client signature',
      );
    }
  }

  // Remove Client Signature
  void removeClientSignature() {
    setState(() {
      clientSignature = null;
    });
  }

  // ================= DATE PICKER =================

  Future<void> selectServiceDate() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primary,
            ),
          ),
          child: child!,
        );
      },
    );

    if (pickedDate != null) {
      setState(() {
        selectedDate = pickedDate;

        serviceDateController.text =
        '${pickedDate.day.toString().padLeft(2, '0')}/'
            '${pickedDate.month.toString().padLeft(2, '0')}/'
            '${pickedDate.year}';
      });
    }
  }

  // ================= SECTION TITLE =================

  Widget sectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(1.8.w),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            size: 19.sp,
            color: AppColors.white,
          ),
        ),
        SizedBox(width: 2.5.w),
        Text(
          title,
          style: TextStyle(
            fontSize: 16.sp,
            fontFamily: AppFonts.bold,
            color: AppColors.textPrimary,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }

  bool isServicePhotosLoading = false;

  // ================= SERVICE PHOTOS UI =================


  Widget servicePhotosSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.photo_library_outlined,
              color: AppColors.primary,
              size: 19.sp,
            ),
            SizedBox(width: 2.w),
            Text(
              'Service Photos',
              style: TextStyle(
                fontSize: 14.sp,
                fontFamily: AppFonts.semiBold,
                color: AppColors.textPrimary,
              ),
            ),
            const Spacer(),
            Text(
              '${servicePhotos.length} Selected',
              style: TextStyle(
                fontSize: 14.sp,
                fontFamily: AppFonts.medium,
                color: AppColors.primary,
              ),
            ),
          ],
        ),

        SizedBox(height: 1.h),

        Text(
          'Upload multiple photos of completed service work.',
          style: TextStyle(
            fontSize: 13.sp,
            fontFamily: AppFonts.regular,
            color: AppColors.textSecondary,
          ),
        ),

        SizedBox(height: 1.5.h),

        // ================= UPLOAD BUTTON =================

        InkWell(
          onTap: isServicePhotosLoading ? null : pickServicePhotos,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 2.2.h),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.primary.withOpacity(0.5),
                width: 1,
              ),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.add_photo_alternate_outlined,
                  size: 30.sp,
                  color: AppColors.primary,
                ),
                SizedBox(height: 0.8.h),
                Text(
                  'Add Service Photos',
                  style: TextStyle(
                    fontSize: 13.sp,
                    fontFamily: AppFonts.semiBold,
                    color: AppColors.primary,
                  ),
                ),
                SizedBox(height: 0.4.h),
                Text(
                  'You can select multiple images',
                  style: TextStyle(
                    fontSize: 10.5.sp,
                    fontFamily: AppFonts.regular,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),

        // ================= LOADER =================

        if (isServicePhotosLoading) ...[
          SizedBox(height: 2.h),

          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 3.h),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.04),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.border,
              ),
            ),
            child: Column(
              children: [
                SizedBox(
                  height: 32,
                  width: 32,
                  child: CircularProgressIndicator(
                    strokeWidth: 3,
                    color: AppColors.primary,
                  ),
                ),
                SizedBox(height: 1.5.h),
                Text(
                  'Loading Service Photos...',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontFamily: AppFonts.semiBold,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 0.5.h),
                Text(
                  'Please wait while photos are loading',
                  style: TextStyle(
                    fontSize: 10.5.sp,
                    fontFamily: AppFonts.regular,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],

        // ================= SELECTED PHOTOS =================

        if (servicePhotos.isNotEmpty && !isServicePhotosLoading) ...[
          SizedBox(height: 1.h),


          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: servicePhotos.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 2.w,
              mainAxisSpacing: 1.5.h,
              childAspectRatio: 1,
            ),
            itemBuilder: (context, index) {
              return Stack(
                children: [
                  Container(
                    width: double.infinity,
                    height: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.border,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(11),

                      // IMAGE LOADING
                      child: FutureBuilder<Uint8List>(
                        future: File(servicePhotos[index].path).readAsBytes(),
                        builder: (context, snapshot) {

                          // LOADER
                          if (snapshot.connectionState == ConnectionState.waiting) {
                            return Center(
                              child: SizedBox(
                                height: 25,
                                width: 25,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: AppColors.primary,
                                ),
                              ),
                            );
                          }

                          // ERROR
                          if (snapshot.hasError || !snapshot.hasData) {
                            return Center(
                              child: Icon(
                                Icons.broken_image_outlined,
                                color: Colors.red,
                                size: 25.sp,
                              ),
                            );
                          }

                          // IMAGE PREVIEW
                          return Image.memory(
                            snapshot.data!,
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Center(
                                child: Icon(
                                  Icons.broken_image_outlined,
                                  color: Colors.red,
                                  size: 25.sp,
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ),

                  // REMOVE BUTTON
                  Positioned(
                    top: 5,
                    right: 5,
                    child: InkWell(
                      onTap: () => removeServicePhoto(index),
                      child: Container(
                        padding: EdgeInsets.all(1.w),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.close,
                          size: 13.sp,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),

        ],
      ],
    );
  }


  // ================= CLIENT SIGNATURE UI =================

  Widget clientSignatureSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.draw_outlined,
              color: AppColors.primary,
              size: 19.sp,
            ),
            SizedBox(width: 2.w),
            Text(
              'Client Signature',
              style: TextStyle(
                fontSize: 14.sp,
                fontFamily: AppFonts.semiBold,
                color: AppColors.textPrimary,
              ),
            ),
            SizedBox(width: 1.5.w),
            Text(
              '(Optional)',
              style: TextStyle(
                fontSize: 10.5.sp,
                fontFamily: AppFonts.medium,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),

        SizedBox(height: 1.h),

        Text(
          'Upload client signature for service confirmation.',
          style: TextStyle(
            fontSize: 11.5.sp,
            fontFamily: AppFonts.regular,
            color: AppColors.textSecondary,
          ),
        ),

        SizedBox(height: 1.5.h),

        if (clientSignature == null)

        // Signature Upload
          InkWell(
            onTap: pickClientSignature,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 2.5.h),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppColors.border,
                  width: 1,
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.add_a_photo_outlined,
                    size: 30.sp,
                    color: AppColors.primary,
                  ),
                  SizedBox(height: 0.8.h),
                  Text(
                    'Upload Client Signature',
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontFamily: AppFonts.semiBold,
                      color: AppColors.primary,
                    ),
                  ),
                  SizedBox(height: 0.4.h),
                  Text(
                    'Select only one image',
                    style: TextStyle(
                      fontSize: 10.5.sp,
                      fontFamily: AppFonts.regular,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          )
        else

        // Signature Preview
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(2.w),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.border,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 15.sp,
                    ),
                    SizedBox(width: 1.5.w),
                    Text(
                      'Signature Uploaded',
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontFamily: AppFonts.semiBold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    InkWell(
                      onTap: removeClientSignature,
                      child: Icon(
                        Icons.delete_outline,
                        color: Colors.red,
                        size: 19.sp,
                      ),
                    ),
                  ],
                ),

                SizedBox(height: 1.5.h),

                Container(
                  height: 17.h,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.file(
                      File(clientSignature!.path),
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  // ================= MAIN BUILD =================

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
                title: 'Update Service Visits',
                isBack: true,
                isRightMenu: true,
                onMenuTap: () {
                  _scaffoldKey.currentState?.openDrawer();
                },
              ),

              SizedBox(height: 2.h),

              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.only(bottom: 4.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      // SERVICE VISIT DETAILS

                      Container(
                        padding: EdgeInsets.only(bottom: 1.2.h),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: AppColors.border,
                              width: 1,
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(2.2.w),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                borderRadius:
                                BorderRadius.circular(10),
                              ),
                              child: Icon(
                                Icons.assignment_outlined,
                                size: 19.sp,
                                color: AppColors.white,
                              ),
                            ),
                            SizedBox(width: 2.8.w),
                            Expanded(
                              child: Text(
                                'Service Visit Details',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontFamily: AppFonts.bold,
                                  color: AppColors.textPrimary,
                                  letterSpacing: 0.2,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: 2.h),

                      // AMC CONTRACT

                      CustomDropdown<String>(
                        label: 'AMC Contract',
                        hintText: 'Select AMC Contract',
                        prefixIcon: Icons.description_outlined,
                        value: selectedContract,
                        items: contractList,
                        itemLabel: (item) => item,
                        isSearch: true,
                        searchHintText: 'Search AMC contract...',
                        onChanged: (val) {
                          setState(() {
                            selectedContract = val;
                          });
                        },
                        validator: (val) => val == null
                            ? 'Please select an AMC contract'
                            : null,
                      ),

                      SizedBox(height: 2.h),

                      // TECHNICIAN

                      CustomDropdown<String>(
                        label: 'Technician (Optional)',
                        hintText: 'Select Technician',
                        prefixIcon: Icons.person_outline_rounded,
                        value: selectedTechnician,
                        items: technicianList,
                        itemLabel: (item) => item,
                        isSearch: true,
                        searchHintText: 'Search technician...',
                        onChanged: (val) {
                          setState(() {
                            selectedTechnician = val;
                          });
                        },
                      ),

                      SizedBox(height: 2.h),

                      // SERVICE DATE

                      CustomTextField(
                        label: 'Service Visit Date',
                        hintText: 'Select service visit date',
                        controller: serviceDateController,
                        prefixIcon: Icons.calendar_month_rounded,
                        isReadOnly: true,
                        onTap: selectServiceDate,
                      ),

                      SizedBox(height: 2.h),

                      // VISIT TYPE & PRIORITY

                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: CustomDropdown<String>(
                              label: 'Visit Type',
                              hintText: 'Routine',
                              value: selectedVisitType,
                              items: visitTypeList,
                              itemLabel: (item) => item,
                              isSearch: false,
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() {
                                    selectedVisitType = val;
                                  });
                                }
                              },
                            ),
                          ),

                          SizedBox(width: 3.w),

                          Expanded(
                            child: CustomDropdown<String>(
                              label: 'Priority',
                              hintText: 'Medium',
                              value: selectedPriority,
                              items: priorityList,
                              itemLabel: (item) => item,
                              isSearch: false,
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() {
                                    selectedPriority = val;
                                  });
                                }
                              },
                            ),
                          ),
                        ],
                      ),

                      SizedBox(height: 2.8.h),

                      // ADDITIONAL INFORMATION

                      sectionTitle(
                        'Additional Information',
                        Icons.note_alt_rounded,
                      ),

                      SizedBox(height: 2.h),

                      CustomTextField(
                        label: 'Service Notes',
                        hintText:
                        'Add any notes for the technician...',
                        controller: serviceNotesController,
                        maxLines: 4,
                        prefixIcon: Icons.note_add,
                        onTap: () {},
                      ),

                      SizedBox(height: 2.5.h),

                      // SERVICE PHOTOS

                      servicePhotosSection(),

                      SizedBox(height: 2.5.h),

                      Divider(
                        color: AppColors.border,
                        thickness: 1,
                      ),

                      SizedBox(height: 2.h),

                      // CLIENT SIGNATURE

                      clientSignatureSection(),

                      SizedBox(height: 3.h),

                      // BOTTOM BUTTONS

                      Row(
                        children: [
                          Expanded(
                            child: CustomButton(
                              text: 'Cancel',
                              height: 5.6.h,
                              fontSize: 15.sp,
                              isOutlined: true,
                              textColor: AppColors.primary,
                              backgroundColor: AppColors.white,
                              onPressed: () {
                                Get.back();
                              },
                            ),
                          ),

                          SizedBox(width: 3.w),

                          Expanded(
                            child: CustomButton(
                              text: 'Edit Service Visit',
                              height: 5.6.h,
                              fontSize: 15.sp,
                              onPressed: () {
                                if (selectedContract == null) {
                                  Get.snackbar(
                                    'Required',
                                    'Please select AMC Contract',
                                  );
                                  return;
                                }

                                if (selectedDate == null) {
                                  Get.snackbar(
                                    'Required',
                                    'Please select Service Visit Date',
                                  );
                                  return;
                                }

                                // Selected data is ready for API integration.
                                // Upload servicePhotos and clientSignature
                                // using multipart/form-data.

                                Get.snackbar(
                                  'Ready',
                                  'Service visit details are ready to update.',
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ).paddingSymmetric(
            horizontal: 4.w,
            vertical: 1.h,
          ),
        ],
      ),
    );
  }
}
