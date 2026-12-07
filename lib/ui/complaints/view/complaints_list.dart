
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_utils/get_utils.dart';
import 'package:raiser_amc/core/storage/store_user_data.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:raiser_amc/core/utils/custom_app_bar.dart';
import 'package:raiser_amc/core/utils/custom_bottom_bar.dart';
import 'package:raiser_amc/core/utils/custom_button.dart';
import 'package:raiser_amc/core/utils/custom_dialog.dart';
import 'package:raiser_amc/core/utils/custom_dropdown.dart';
import 'package:raiser_amc/core/utils/custom_side_drawer.dart';
import 'package:raiser_amc/core/utils/custom_text_field.dart';
import 'package:raiser_amc/ui/complaints/controller/complaints_controller.dart';
import 'package:raiser_amc/ui/complaints/modal/complaints_list_modal.dart';
import 'package:raiser_amc/ui/complaints/view/complaints_details.dart';
import 'package:raiser_amc/ui/complaints/view/create_update_complaint.dart';
import 'package:raiser_amc/ui/complaints/widget/complaints_card_widget.dart';
import 'package:raiser_amc/ui/technicians/controller/technicians_controller.dart';
import 'package:raiser_amc/ui/technicians/modal/technicians__list_modal.dart'
    as tech_modal;
import 'package:sizer/sizer.dart';

class ComplaintsList extends StatefulWidget {
  const ComplaintsList({super.key});

  @override
  State<ComplaintsList> createState() => _ComplaintsListState();
}

class _ComplaintsListState extends State<ComplaintsList> {
  final GlobalKey<ScaffoldState> _scaffoldKey =
  GlobalKey<ScaffoldState>();

  final TextEditingController searchController =
  TextEditingController();

  final ScrollController _scrollController = ScrollController();

  final ComplaintsController complaintsController =
      Get.isRegistered<ComplaintsController>()
          ? Get.find<ComplaintsController>()
          : Get.put(ComplaintsController());

  final TechniciansController techniciansController =
      Get.isRegistered<TechniciansController>()
          ? Get.find<TechniciansController>()
          : Get.put(TechniciansController());

  final List<String> statusList = [
    'All',
    'Open',
    'Assigned',
    'In Progress',
    'Resolved',
    'closed',
  ];

  final List<String> priorityList = [
    'All Priorities',
    'Critical',
    'High',
    'Medium',
    'Low',
  ];

  bool _isTechnician = SaveDataLocal.isTechnicianCached;
  bool _isClient = SaveDataLocal.isClientCached;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    SaveDataLocal.isTechnician().then((val) {
      if (mounted && val != _isTechnician) {
        setState(() => _isTechnician = val);
      }
    });
    SaveDataLocal.isClient().then((val) {
      if (mounted && val != _isClient) {
        setState(() => _isClient = val);
      }
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      complaintsController.loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    searchController.dispose();
    super.dispose();
  }

  String _formatIsoDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '-';
    final dt = DateTime.tryParse(raw.trim())?.toLocal();
    if (dt == null) return '-';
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
    return '${months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      key: _scaffoldKey,
      drawer: CustomSideDrawer(
        activeMenuId: 'complaints',
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: const CustomBottomBar(selected: -3),
      floatingActionButton: _isTechnician
          ? null
          : CustomButton(
              text: 'Add Complaints',
              icon: Icons.add_rounded,
              iconAtStart: true,
              width: 50.w,
              height: 5.6.h,
              fontSize: 14.5.sp,
              onPressed: () {
                Get.to(() => CreateUpdateComplaint(isEdit: false));
              },
            ),
      body: Column(
        children: [
          SizedBox(height: 6.h),

          // App Bar
          CustomAppBar(
            title: 'Complaints',
            isMenu: true,
            onMenuTap: () {
              _scaffoldKey.currentState?.openDrawer();
            },
          ),

          SizedBox(height: 2.h),

          // Search + Filter Button
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: CustomTextField(
                  label: "",
                  hintText: "Search Complaints....",
                  prefixIcon: Icons.search,
                  controller: searchController,
                  onChanged: (value) {
                    complaintsController.onSearchChanged(value);
                  },
                ),
              ),

              SizedBox(width: 3.w),

              Container(
                height: 5.5.h,
                width: 5.5.h,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.grey.shade300,
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.black.withOpacity(0.10),
                      offset: const Offset(2, 3),
                      blurRadius: 8,
                      spreadRadius: 0,
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: _showFilterDialog,
                    child: Center(
                      child: Icon(
                        Icons.filter_list_rounded,
                        color: AppColors.white,
                        size: 23.sp,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 1.5.h),

          // Complaints List
          Expanded(
            child: Obx(() {
              if (complaintsController.isLoading.value &&
                  complaintsController.items.isEmpty) {
                return const SizedBox.shrink();
              }

              if (complaintsController.items.isEmpty) {
                return RefreshIndicator(
                  onRefresh: () => complaintsController.refreshList(),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      SizedBox(height: 22.h),
                      Center(
                        child: Text(
                          'No Complaints Found',
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontFamily: AppFonts.medium,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () => complaintsController.refreshList(),
                child: ListView.builder(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.only(
                    top: 0.5.h,
                    bottom: 10.h,
                  ),
                  itemCount:
                      complaintsController.items.length +
                      (complaintsController.isPaging.value ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index >= complaintsController.items.length) {
                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: 2.h),
                        child: const Center(
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }

                    final Complaints item =
                        complaintsController.items[index];
                    final equipment = item.amc?.equipment;
                    final String modelAndSerial = [
                      equipment?.modelNumber,
                      if ((equipment?.serialNumber ?? '').trim().isNotEmpty)
                        'S/N: ${equipment!.serialNumber}',
                    ]
                        .where((e) => e != null && e.trim().isNotEmpty)
                        .join(' • ');

                    return ComplaintsCardWidget(
                      ticketNo: item.ticketNumber ?? '-',
                      priority: item.priority ?? '-',
                      status: item.status ?? '-',
                      issueDescription: item.issueDescription ?? '-',
                      organizationName:
                          item.client?.name ??
                          item.amc?.company?.name ??
                          '-',
                      clientName:
                          (item.assignedTechnician?.name ?? '')
                                  .trim()
                                  .isNotEmpty
                              ? 'Tech: ${item.assignedTechnician!.name}'
                              : 'Unassigned',
                      clientPhone: item.client?.phone ?? '',
                      equipmentName: equipment?.name ?? '-',
                      brand: equipment?.brand ?? '-',
                      modelAndSerial:
                          modelAndSerial.isNotEmpty ? modelAndSerial : '-',
                      createdDate: _formatIsoDate(item.createdAt),

                      onCallTap: () {},

                      onCompleteTap: _isClient
                          ? null
                          : () {
                              _showCompleteComplaintBottomSheet(item);
                            },

                      onViewTap: () {
                        Get.to(() => ComplaintsDetails(complaintId: item.id));
                      },

                      onEditTap: () {
                        Get.to(
                          () => CreateUpdateComplaint(
                            isEdit: true,
                            ticketNumber: item.ticketNumber,
                            complaintId: item.id,
                          ),
                        );
                      },

                      onDeleteTap: () {
                        FocusManager.instance.primaryFocus?.unfocus();
                        showCustomDialog(
                          title: "Delete Complaint",
                          message:
                              "Are you sure you want to delete this complaint?",
                          customIcon: Icons.delete_outline_rounded,
                          isSuccess: false,
                          yesButtonText: "Yes",
                          noButtonText: "No",
                          onYes: () {
                            if (item.id != null) {
                              complaintsController.deleteComplaint(
                                id: item.id!,
                              );
                            }
                          },
                        );
                      },
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ).paddingSymmetric(
        horizontal: 4.w,
        vertical: 1.h,
      ),
    );
  }

  // Filter Dialog
  void _showFilterDialog() {
    String tempStatus = complaintsController.selectedStatus.value;
    String tempPriority = complaintsController.selectedPriority.value;
    DateTimeRange? tempDateRange = complaintsController.selectedDateRange.value;

    String formatDate(DateTime date) {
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

      return '${months[date.month - 1]} ${date.day}, ${date.year}';
    }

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
              insetPadding: EdgeInsets.symmetric(
                horizontal: 4.w,
              ),
              child: Padding(
                padding: EdgeInsets.all(4.5.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Filter Complaints',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontFamily: AppFonts.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),

                        GestureDetector(
                          onTap: () {
                            Navigator.pop(dialogContext);
                          },
                          child: Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.borderLight,
                                width: 1,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.black
                                      .withOpacity(0.06),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.close_rounded,
                              size: 19.sp,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 2.2.h),

                    // Status + Priority Dropdown
                    Row(
                      children: [
                        Expanded(
                          child: CustomDropdown<String>(
                            label: 'Status',
                            hintText: 'All',
                            prefixIcon:
                            Icons.toggle_on_outlined,
                            value: tempStatus,
                            items: statusList,
                            itemLabel: (item) => item,
                            isSearch: false,
                            onChanged: (val) {
                              if (val != null) {
                                setDialogState(() {
                                  tempStatus = val;
                                });
                              }
                            },
                          ),
                        ),

                        SizedBox(width: 3.w),

                        Expanded(
                          child: CustomDropdown<String>(
                            label: 'Priority',
                            hintText: 'All Priorities',
                            prefixIcon: Icons.flag_outlined,
                            value: tempPriority,
                            items: priorityList,
                            itemLabel: (item) => item,
                            isSearch: false,
                            onChanged: (val) {
                              if (val != null) {
                                setDialogState(() {
                                  tempPriority = val;
                                });
                              }
                            },
                          ),
                        ),
                      ],
                    ),

                    SizedBox(height: 2.h),

                    // Duration
                    Text(
                      'Duration',
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontFamily: AppFonts.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),

                    SizedBox(height: 1.5.h),

                    // Date Range Picker
                    GestureDetector(
                      onTap: () async {
                        final picked =
                        await showDateRangePicker(
                          context: context,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2035),
                          initialDateRange: tempDateRange,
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

                        if (picked != null) {
                          setDialogState(() {
                            tempDateRange = picked;
                          });
                        }
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 3.5.w,
                          vertical: 1.45.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.border,
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.calendar_today_outlined,
                              size: 19.sp,
                              color: AppColors.primary,
                            ),

                            SizedBox(width: 2.5.w),

                            Expanded(
                              child: Text(
                                tempDateRange != null
                                    ? '${formatDate(tempDateRange!.start)} — ${formatDate(tempDateRange!.end)}'
                                    : 'Start — End',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  fontFamily: tempDateRange != null
                                      ? AppFonts.medium
                                      : AppFonts.regular,
                                  color: tempDateRange != null
                                      ? AppColors.textPrimary
                                      : AppColors.textSecondary,
                                ),
                              ),
                            ),

                            if (tempDateRange != null)
                              GestureDetector(
                                onTap: () {
                                  setDialogState(() {
                                    tempDateRange = null;
                                  });
                                },
                                child: Icon(
                                  Icons.close_rounded,
                                  size: 17.sp,
                                  color: AppColors.iconMuted,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),

                    SizedBox(height: 2.8.h),

                    // Reset + Apply Buttons
                    Row(
                      children: [
                        Expanded(
                          child: CustomButton(
                            text: 'Reset',
                            height: 5.2.h,
                            fontSize: 14.sp,
                            isOutlined: true,
                            onPressed: () {
                              setDialogState(() {
                                tempStatus = 'All';
                                tempPriority = 'All Priorities';
                                tempDateRange = null;
                              });
                              searchController.clear();
                              complaintsController.searchQuery.value = '';
                              complaintsController.resetFilters();
                              Navigator.pop(dialogContext);
                            },
                          ),
                        ),

                        SizedBox(width: 3.w),

                        Expanded(
                          child: CustomButton(
                            text: 'Apply Filter',
                            height: 5.2.h,
                            fontSize: 14.sp,
                            onPressed: () {
                              complaintsController.applyFilters(
                                status: tempStatus,
                                priority: tempPriority,
                                dateRange: tempDateRange,
                              );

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

  void _showCompleteComplaintBottomSheet(Complaints item) {
    final TextEditingController resolutionNotesController =
        TextEditingController(text: item.resolutionNotes ?? '');
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    final tech_modal.Users noneTechnician = tech_modal.Users(
      id: -1,
      name: '-- None / Unassigned --',
    );

    tech_modal.Users selectedTechnician =
        techniciansController.items.firstWhereOrNull(
          (t) => t.id == item.assignedTechnicianId,
        ) ??
        noneTechnician;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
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
                            decoration: BoxDecoration(
                              color: AppColors.border,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                        SizedBox(height: 1.5.h),

                        // Header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Complete ID: ${item.ticketNumber ?? '-'}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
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
                                padding: EdgeInsets.all(2.w),
                                decoration: BoxDecoration(
                                  color: AppColors.primary,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: AppColors.border,
                                    width: 1,
                                  ),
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

                        SizedBox(height: 1.4.h),
                        Divider(color: AppColors.border, thickness: 1),
                        SizedBox(height: 1.4.h),

                        // Summary Card

                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.all(4.w),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: AppColors.border.withOpacity(0.8),
                              width: 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.035),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Customer
                              Row(
                                children: [
                                  Icon(
                                    Icons.person_outline_rounded,
                                    size: 20.sp,
                                    color: AppColors.primary,
                                  ),
                                  SizedBox(width: 2.w),
                                  Text(
                                    'Customer',
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      fontFamily: AppFonts.semiBold,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const Spacer(),
                                  Flexible(
                                    flex: 2,
                                    child: Text(
                                      item.client?.name ??
                                          item.amc?.company?.name ??
                                          '-',
                                      textAlign: TextAlign.end,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontFamily: AppFonts.semiBold,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              SizedBox(height: 1.5.h),

                              // Equipment
                              Row(
                                children: [
                                  Icon(
                                    Icons.precision_manufacturing_outlined,
                                    size: 20.sp,
                                    color: AppColors.primary,
                                  ),
                                  SizedBox(width: 2.w),
                                  Text(
                                    'Equipment',
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      fontFamily: AppFonts.semiBold,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const Spacer(),
                                  Flexible(
                                    flex: 2,
                                    child: Text(
                                      item.amc?.equipment?.name ?? '-',
                                      textAlign: TextAlign.end,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 14.sp,
                                        fontFamily: AppFonts.semiBold,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              Padding(
                                padding: EdgeInsets.symmetric(vertical: 1.8.h),
                                child: Divider(
                                  height: 1,
                                  thickness: 0.8,
                                  color: AppColors.border,
                                ),
                              ),

                              // Issue Header
                              Row(
                                children: [
                                  Icon(
                                    Icons.report_problem_outlined,
                                    size: 20.sp,
                                    color: AppColors.danger,
                                  ),
                                  SizedBox(width: 2.w),
                                  Text(
                                    'Issue Description',
                                    style: TextStyle(
                                      fontSize: 13.sp,
                                      fontFamily: AppFonts.semiBold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),

                              SizedBox(height: 1.h),


                              Container(
                                width: double.infinity,
                                padding: EdgeInsets.all(3.w),
                                decoration: BoxDecoration(
                                  color: AppColors.background,
                                  borderRadius: BorderRadius.circular(9),
                                  border: Border.all(
                                    color: AppColors.border.withOpacity(0.7),
                                  ),
                                ),
                                child: Text(
                                  item.issueDescription?.isNotEmpty == true
                                      ? item.issueDescription!
                                      : '-',
                                  style: TextStyle(
                                    fontSize: 14.sp,
                                    height: 1.5,
                                    fontFamily: AppFonts.regular,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),


                        SizedBox(height: 2.h),

                        // Technician Dropdown
                        Obx(() {
                          final List<tech_modal.Users> techOptions = [
                            noneTechnician,
                            ...techniciansController.items,
                          ];
                          if (!techOptions.any(
                            (t) => t.id == selectedTechnician.id,
                          )) {
                            selectedTechnician = noneTechnician;
                          }
                          return CustomDropdown<tech_modal.Users>(
                            label: 'Attended / Resolved By Technician',
                            hintText: '-- None / Unassigned --',
                            prefixIcon: Icons.engineering_outlined,
                            value: selectedTechnician,
                            items: techOptions,
                            itemLabel: (t) {
                              if (t.id == -1) return '-- None / Unassigned --';
                              final name = t.name ?? '-';
                              final phone = (t.phone ?? '').trim();
                              return phone.isNotEmpty ? '$name ($phone)' : name;
                            },
                            isSearch: false,
                            onChanged: (val) {
                              if (val != null) {
                                setModalState(() {
                                  selectedTechnician = val;
                                });
                              }
                            },
                          );
                        }),

                        SizedBox(height: 2.h),

                        // Resolution Notes
                        CustomTextField(
                          label: 'Resolution Notes',
                          hintText: 'Enter resolution / work done notes...',
                          controller: resolutionNotesController,
                          prefixIcon: Icons.note_alt_outlined,
                          maxLines: 3,
                          validator: (val) {
                            if (val == null || val.trim().isEmpty) {
                              return 'Resolution notes are required';
                            }
                            return null;
                          },
                        ),

                        SizedBox(height: 2.2.h),
                        Divider(color: AppColors.border, thickness: 1),
                        SizedBox(height: 1.5.h),

                        // Action Buttons
                        Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: CustomButton(
                                text: 'Cancel',
                                height: 5.4.h,
                                fontSize: 14.sp,
                                isOutlined: true,
                                onPressed: () => Navigator.pop(sheetContext),
                              ),
                            ),
                            SizedBox(width: 3.w),
                            Expanded(
                              flex: 4,
                              child: CustomButton(
                                text: 'Mark as Completed',
                                icon: Icons.check_circle_outline_rounded,
                                iconAtStart: true,
                                height: 5.4.h,
                                fontSize: 14.sp,
                                onPressed: () async {
                                  FocusManager.instance.primaryFocus
                                      ?.unfocus();
                                  if (!(formKey.currentState?.validate() ??
                                      false)) {
                                    return;
                                  }
                                  if (item.id == null) return;

                                  final int? techId =
                                      (selectedTechnician.id != null &&
                                              selectedTechnician.id != -1)
                                          ? selectedTechnician.id
                                          : null;

                                  final bool success =
                                      await complaintsController
                                          .updateComplaintStatus(
                                            id: item.id!,
                                            status: 'Resolved',
                                            resolutionNotes:
                                                resolutionNotesController.text
                                                    .trim(),
                                            assignedTechnicianId: techId,
                                          );

                                  if (success && sheetContext.mounted) {
                                    Navigator.pop(sheetContext);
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
      Future.delayed(const Duration(milliseconds: 400), () {
        resolutionNotesController.dispose();
      });
    });
  }
}
