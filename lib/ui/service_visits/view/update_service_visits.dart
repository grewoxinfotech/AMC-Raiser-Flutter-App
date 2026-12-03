import 'dart:convert';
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
import 'package:raiser_amc/ui/amc_contracts/controller/amc_contracts_controller.dart';
import 'package:raiser_amc/ui/amc_contracts/modal/amc_contracts_modal.dart'
    as amc_modal;
import 'package:raiser_amc/ui/service_visits/controller/service_visits_controller.dart';
import 'package:raiser_amc/ui/technicians/controller/technicians_controller.dart';
import 'package:raiser_amc/ui/technicians/modal/technicians__list_modal.dart'
    as tech_modal;
import 'package:sizer/sizer.dart';

class UpdateServiceVisits extends StatefulWidget {
  final int? visitId;
  const UpdateServiceVisits({super.key, this.visitId});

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

  final TextEditingController completedDateController =
  TextEditingController();

  final ImagePicker imagePicker = ImagePicker();

  DateTime? selectedDate;
  DateTime? completedDate;

  amc_modal.Amcs? selectedContract;
  tech_modal.Users? selectedTechnician;
  String? selectedVisitType = 'Routine';
  String? selectedPriority = 'Medium';
  String _visitStatus = 'Scheduled';

  late final AmcContractsController _amcController;
  late final TechniciansController _techController;
  late final ServiceVisitsController _serviceVisitsController;

  // Multiple Service Photos
  List<XFile> servicePhotos = [];
  List<String> existingPhotoUrls = [];

  // Single Client Signature
  XFile? clientSignature;
  String? existingClientSignature;

  String _resolveImageUrl(String raw) {
    final trimmed = raw.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    if (trimmed.startsWith('/')) {
      return 'https://amcapi.raiser.in$trimmed';
    }
    return 'https://amcapi.raiser.in/$trimmed';
  }

  String _formatDateTimeString(DateTime dt) {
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
    final String month = months[dt.month - 1];
    final String day = dt.day.toString();
    final String year = dt.year.toString();
    final int hour12 =
        dt.hour == 0 ? 12 : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
    final String hourStr = hour12.toString().padLeft(2, '0');
    final String minStr = dt.minute.toString().padLeft(2, '0');
    final String period = dt.hour >= 12 ? 'PM' : 'AM';

    return '$month $day, $year, $hourStr:$minStr $period';
  }

  @override
  void initState() {
    super.initState();
    _amcController = Get.isRegistered<AmcContractsController>()
        ? Get.find<AmcContractsController>()
        : Get.put(AmcContractsController());
    _techController = Get.isRegistered<TechniciansController>()
        ? Get.find<TechniciansController>()
        : Get.put(TechniciansController());
    _serviceVisitsController = Get.isRegistered<ServiceVisitsController>()
        ? Get.find<ServiceVisitsController>()
        : Get.put(ServiceVisitsController());

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final detailsFuture = widget.visitId != null
          ? _serviceVisitsController.getServiceVisitDetails(id: widget.visitId!)
          : Future.value(null);

      await Future.wait([
        if (_amcController.items.isEmpty && !_amcController.isLoading.value)
          _amcController.loadInitial()
        else
          Future.value(),
        if (_techController.items.isEmpty && !_techController.isLoading.value)
          _techController.loadInitial()
        else
          Future.value(),
        detailsFuture,
      ]);

      final details = await detailsFuture;
      if (!mounted || details?.data == null) return;

      final data = details!.data!;

      final int? targetAmcId = data.amcId ?? data.amc?.id;
      amc_modal.Amcs? matchedContract = _amcController.items.firstWhereOrNull(
        (c) => c.id == targetAmcId,
      );
      if (matchedContract == null && data.amc != null) {
        matchedContract = amc_modal.Amcs(
          id: data.amc!.id,
          contractNumber: data.amc!.contractNumber,
          client: data.amc!.client != null
              ? amc_modal.Client(
                  id: data.amc!.client!.id,
                  name: data.amc!.client!.name,
                  phone: data.amc!.client!.phone,
                )
              : null,
          equipment: data.amc!.equipment != null
              ? amc_modal.Equipment(
                  id: data.amc!.equipment!.id,
                  name: data.amc!.equipment!.name,
                )
              : null,
        );
        _amcController.items.add(matchedContract);
      }

      final int? targetTechId = data.technicianId ?? data.technician?.id;
      tech_modal.Users? matchedTech = _techController.items.firstWhereOrNull(
        (t) => t.id == targetTechId,
      );
      if (matchedTech == null && data.technician != null) {
        matchedTech = tech_modal.Users(
          id: data.technician!.id,
          name: data.technician!.name,
          phone: data.technician!.phone,
          email: data.technician!.email,
        );
        _techController.items.add(matchedTech);
      }

      final DateTime? parsedScheduledDate = data.scheduledDate != null
          ? DateTime.tryParse(data.scheduledDate!)?.toLocal()
          : null;

      final DateTime? parsedCompletedDate = data.completedDate != null
          ? DateTime.tryParse(data.completedDate!)?.toLocal()
          : null;

      setState(() {
        selectedContract = matchedContract;
        selectedTechnician = matchedTech;
        selectedDate = parsedScheduledDate;
        completedDate = parsedCompletedDate;

        if (parsedScheduledDate != null) {
          serviceDateController.text =
              '${parsedScheduledDate.day.toString().padLeft(2, '0')}/'
              '${parsedScheduledDate.month.toString().padLeft(2, '0')}/'
              '${parsedScheduledDate.year}';
        }

        if (parsedCompletedDate != null) {
          completedDateController.text =
              _formatDateTimeString(parsedCompletedDate);
        }

        if (data.visitType != null &&
            visitTypeList.contains(data.visitType)) {
          selectedVisitType = data.visitType;
        }
        if (data.status != null && data.status!.trim().isNotEmpty) {
          _visitStatus = data.status!.trim();
        }
        serviceNotesController.text = data.serviceNotes ?? '';
        existingPhotoUrls = List<String>.from(data.photoUrls ?? []);
        final sig = (data.clientSignature ?? '').trim();
        existingClientSignature = sig.isEmpty ? null : sig;
      });
    });
  }

  String _formatContractLabel(amc_modal.Amcs item) {
    final String contractNo = (item.contractNumber ?? '').trim();
    final String clientName = (item.client?.name ?? '').trim();
    final String clientPhone = (item.client?.phone ?? '').trim();
    final String equipName = (item.equipment?.name ?? '').trim();

    final String clientPart =
        clientPhone.isNotEmpty ? '$clientName ($clientPhone)' : clientName;

    return [
      if (contractNo.isNotEmpty) contractNo,
      if (clientPart.isNotEmpty) clientPart,
      if (equipName.isNotEmpty) equipName,
    ].join(' - ');
  }

  String _formatTechnicianLabel(tech_modal.Users item) {
    final String name = (item.name ?? '').trim();
    final String phone = (item.phone ?? '').trim();
    return phone.isNotEmpty ? '$name ($phone)' : name;
  }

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
    completedDateController.dispose();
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
      existingClientSignature = null;
    });
  }

  // ================= DATE PICKERS =================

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

  Future<void> selectCompletedDate() async {
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: completedDate ?? DateTime.now(),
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

    if (pickedDate != null && mounted) {
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(completedDate ?? DateTime.now()),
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

      final DateTime finalDateTime = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime?.hour ?? 0,
        pickedTime?.minute ?? 0,
      );

      setState(() {
        completedDate = finalDateTime;
        completedDateController.text = _formatDateTimeString(finalDateTime);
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
              '${existingPhotoUrls.length + servicePhotos.length} Selected',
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

        if ((existingPhotoUrls.isNotEmpty || servicePhotos.isNotEmpty) &&
            !isServicePhotosLoading) ...[
          SizedBox(height: 1.h),


          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: existingPhotoUrls.length + servicePhotos.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 2.w,
              mainAxisSpacing: 1.5.h,
              childAspectRatio: 1,
            ),
            itemBuilder: (context, index) {
              final bool isExisting = index < existingPhotoUrls.length;
              final int localIndex = index - existingPhotoUrls.length;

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
                      child: isExisting
                          ? Image.network(
                              _resolveImageUrl(existingPhotoUrls[index]),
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
                            )
                          : FutureBuilder<Uint8List>(
                              future:
                                  File(servicePhotos[localIndex].path).readAsBytes(),
                              builder: (context, snapshot) {
                                if (snapshot.connectionState ==
                                    ConnectionState.waiting) {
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

                                if (snapshot.hasError || !snapshot.hasData) {
                                  return Center(
                                    child: Icon(
                                      Icons.broken_image_outlined,
                                      color: Colors.red,
                                      size: 25.sp,
                                    ),
                                  );
                                }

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
                      onTap: () {
                        if (isExisting) {
                          setState(() {
                            existingPhotoUrls.removeAt(index);
                          });
                        } else {
                          removeServicePhoto(localIndex);
                        }
                      },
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


  Widget _buildExistingSignaturePreview(String sig) {
    if (sig.startsWith('data:image/svg+xml') || sig.startsWith('<svg')) {
      return Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.verified_rounded, color: Colors.green, size: 20.sp),
            SizedBox(width: 2.w),
            Text(
              'Verified Client Signature',
              style: TextStyle(
                fontSize: 13.5.sp,
                fontFamily: AppFonts.semiBold,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      );
    }

    if (sig.startsWith('data:image/') && sig.contains('base64,')) {
      try {
        final String base64Str = sig.split('base64,').last;
        return Image.memory(
          base64Decode(base64Str),
          fit: BoxFit.contain,
        );
      } catch (_) {}
    }

    return Image.network(
      _resolveImageUrl(sig),
      fit: BoxFit.contain,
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

        if (clientSignature == null && existingClientSignature == null)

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
                    child: clientSignature != null
                        ? Image.file(
                            File(clientSignature!.path),
                            fit: BoxFit.contain,
                          )
                        : _buildExistingSignaturePreview(
                            existingClientSignature!,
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

                      Obx(() {
                        final contracts = _amcController.items.toList();
                        return CustomDropdown<amc_modal.Amcs>(
                          label: 'AMC Contract',
                          hintText: 'Select AMC Contract',
                          prefixIcon: Icons.description_outlined,
                          value: selectedContract,
                          items: contracts,
                          itemLabel: _formatContractLabel,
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
                        );
                      }),

                      SizedBox(height: 2.h),

                      // TECHNICIAN

                      Obx(() {
                        final technicians = _techController.items.toList();
                        return CustomDropdown<tech_modal.Users>(
                          label: 'Technician (Optional)',
                          hintText: 'Select Technician',
                          prefixIcon: Icons.person_outline_rounded,
                          value: selectedTechnician,
                          items: technicians,
                          itemLabel: _formatTechnicianLabel,
                          isSearch: true,
                          searchHintText: 'Search technician...',
                          validator: (val) => val == null ? 'Please select a technician' : null,
                          onChanged: (val) {
                            setState(() {
                              selectedTechnician = val;
                            });
                          },
                        );
                      }),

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

                      // COMPLETED DATE

                      CustomTextField(
                        label: 'Completed Date',
                        hintText: 'Select completed date (Optional)',
                        controller: completedDateController,
                        prefixIcon: Icons.verified_outlined,
                        isReadOnly: true,
                        onTap: selectCompletedDate,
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

                                if (widget.visitId == null) return;

                                if (_visitStatus.toLowerCase() == 'completed') {
                                  _serviceVisitsController.completeServiceVisit(
                                    id: widget.visitId!,
                                    serviceNotes: serviceNotesController.text,
                                    photos: servicePhotos,
                                    signature: clientSignature,
                                    closeScreenOnSuccess: true,
                                  );
                                } else {
                                  _serviceVisitsController.updateServiceVisit(
                                    id: widget.visitId!,
                                    amcId: '${selectedContract?.id ?? ''}',
                                    technicianId:
                                        selectedTechnician?.id != null
                                            ? '${selectedTechnician!.id}'
                                            : null,
                                    scheduledDate: selectedDate!,
                                    completedDate: completedDate,
                                    visitType: selectedVisitType ?? 'Routine',
                                    status: _visitStatus,
                                    serviceNotes: serviceNotesController.text,
                                    photos: servicePhotos,
                                    signature: clientSignature,
                                  );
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
