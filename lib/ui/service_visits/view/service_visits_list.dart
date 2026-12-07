
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:raiser_amc/core/storage/store_user_data.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:raiser_amc/core/utils/custom_app_bar.dart';
import 'package:raiser_amc/core/utils/custom_bottom_bar.dart';
import 'package:raiser_amc/core/utils/custom_button.dart';
import 'package:raiser_amc/core/utils/custom_dropdown.dart';
import 'package:raiser_amc/core/utils/custom_side_drawer.dart';
import 'package:raiser_amc/core/utils/custom_text_field.dart';
import 'package:raiser_amc/ui/service_visits/controller/service_visits_controller.dart';
import 'package:raiser_amc/ui/service_visits/view/create_service_visits.dart';
import 'package:raiser_amc/ui/service_visits/view/service_visits_details.dart';
import 'package:raiser_amc/ui/service_visits/view/update_service_visits.dart';
import 'package:raiser_amc/ui/service_visits/widget/complete_visit_bottom_sheet.dart';
import 'package:raiser_amc/ui/service_visits/widget/service_visits_card_widget.dart';
import 'package:sizer/sizer.dart';

class ServiceVisitsList extends StatefulWidget {
  const ServiceVisitsList({super.key});

  @override
  State<ServiceVisitsList> createState() => _ServiceVisitsListState();
}

class _ServiceVisitsListState extends State<ServiceVisitsList> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final TextEditingController searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final ServiceVisitsController serviceVisitsController =
      Get.isRegistered<ServiceVisitsController>()
          ? Get.find<ServiceVisitsController>()
          : Get.put(ServiceVisitsController());

  final List<String> statusList = [
    'All',
    'Completed',
    'Scheduled',
    'In Progress',
    'Cancelled',
  ];

  final List<String> typeList = [
    'All Types',
    'Routine',
    'Complaint',
    'Breakdown',
    'Installation',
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

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      serviceVisitsController.loadMore();
    }
  }

  String _formatDateTime(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '';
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
    final hour12 = local.hour == 0
        ? 12
        : (local.hour > 12 ? local.hour - 12 : local.hour);
    final hourStr = hour12.toString().padLeft(2, '0');
    final minStr = local.minute.toString().padLeft(2, '0');
    final period = local.hour >= 12 ? 'PM' : 'AM';
    return '${months[local.month - 1]} $day, ${local.year}, $hourStr:$minStr $period';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      key: _scaffoldKey,
      drawer: CustomSideDrawer(
        activeMenuId: 'service_visits',
      ),
      bottomNavigationBar: const CustomBottomBar(selected: -2),
      floatingActionButton: (_isTechnician || _isClient)
          ? null
          : CustomButton(
              text: 'Add Service Visits',
              icon: Icons.add_rounded,
              iconAtStart: true,
              width: 50.w,
              height: 5.6.h,
              fontSize: 14.5.sp,
              onPressed: () {
                Get.to(() => CreateServiceVisits());
              },
            ),
      body: Column(
        children: [
          SizedBox(height: 6.h),

          // App Bar
          CustomAppBar(
            title: 'Service Visits',
            isMenu: true,
            onMenuTap: () {
              _scaffoldKey.currentState?.openDrawer();
            },
          ),

          SizedBox(height: 2.h),


          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: CustomTextField(
                  label: "",
                  hintText: "Search Service Visits....",
                  prefixIcon: Icons.search,
                  controller: searchController,
                  onChanged: (value) {
                    serviceVisitsController.onSearchChanged(value);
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

          SizedBox(height: 2.h),


          Expanded(
            child: Obx(() {
              final visits = serviceVisitsController.items;
              final bool isLoading = serviceVisitsController.isLoading.value;
              final bool isPaging = serviceVisitsController.isPaging.value;

              if (visits.isEmpty && !isLoading) {
                return RefreshIndicator(
                  onRefresh: () => serviceVisitsController.refreshList(),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      SizedBox(height: 22.h),
                      Center(
                        child: Text(
                          'No Service Visits Found',
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontFamily: AppFonts.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                onRefresh: () => serviceVisitsController.refreshList(),
                child: ListView.builder(
                  key: const PageStorageKey('service_visits_list_view'),
                  controller: _scrollController,
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.only(
                    top: 0.5.h,
                    bottom: 3.h,
                  ),
                  itemCount: visits.length + (isPaging ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index >= visits.length) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }

                    final visit = visits[index];

                    return ServiceVisitsCardWidget(
                      key: ValueKey(visit.id ?? index),
                      visitId: '#${visit.id ?? (index + 1)}',
                      visitType: visit.visitType ?? '-',
                      status: visit.status ?? '-',
                      contractNo: visit.amc?.contractNumber ?? '-',
                      clientName: visit.amc?.client?.name ?? '-',
                      technicianName: visit.technician?.name ?? '-',
                      technicianPhone: visit.technician?.phone ?? '',
                      scheduledDate: _formatDateTime(visit.scheduledDate),
                      completedDate: _formatDateTime(visit.completedDate),
                      onCallTap: () {},
                      onViewTap: () {
                        Get.to(() => ServiceVisitsDetails(visitId: visit.id));
                      },
                      onEditTap: _isClient
                          ? null
                          : () {
                        Get.to(() => UpdateServiceVisits(visitId: visit.id));
                      },
                      onCompleteTap: _isClient
                          ? null
                          : () {
                        if (visit.id != null) {
                          showCompleteServiceVisitBottomSheet(
                            context: context,
                            visitId: visit.id!,
                            controller: serviceVisitsController,
                          );
                        }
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
    String tempStatus = serviceVisitsController.selectedStatus.value;
    String tempType = serviceVisitsController.selectedType.value;
    DateTimeRange? tempDateRange =
        serviceVisitsController.selectedDateRange.value;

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
                          'Filter Service Visits',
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

                    // Status + Type Dropdown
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
                            label: 'Type',
                            hintText: 'All Types',
                            prefixIcon: Icons.category_outlined,
                            value: tempType,
                            items: typeList,
                            itemLabel: (item) => item,
                            isSearch: false,
                            onChanged: (val) {
                              if (val != null) {
                                setDialogState(() {
                                  tempType = val;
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
                                tempDateRange = null;
                                tempType = 'All Types';
                              });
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
                              serviceVisitsController.applyFilters(
                                status: tempStatus,
                                type: tempType,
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
}
