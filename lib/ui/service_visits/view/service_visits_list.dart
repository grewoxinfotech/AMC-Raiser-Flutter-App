
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_utils/get_utils.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:raiser_amc/core/utils/custom_app_bar.dart';
import 'package:raiser_amc/core/utils/custom_bottom_bar.dart';
import 'package:raiser_amc/core/utils/custom_button.dart';
import 'package:raiser_amc/core/utils/custom_dropdown.dart';
import 'package:raiser_amc/core/utils/custom_side_drawer.dart';
import 'package:raiser_amc/core/utils/custom_text_field.dart';
import 'package:raiser_amc/ui/service_visits/view/create_update_service_visits.dart';
import 'package:raiser_amc/ui/service_visits/view/update_service_visits.dart';
import 'package:raiser_amc/ui/service_visits/widget/service_visits_card_widget.dart';
import 'package:sizer/sizer.dart';

class ServiceVisitsList extends StatefulWidget {
  const ServiceVisitsList({super.key});

  @override
  State<ServiceVisitsList> createState() => _ServiceVisitsListState();
}

class _ServiceVisitsListState extends State<ServiceVisitsList> {
  final GlobalKey<ScaffoldState> _scaffoldKey =
  GlobalKey<ScaffoldState>();

  final TextEditingController searchController =
  TextEditingController();

  String selectedStatus = 'All';
  String selectedType = 'All Types';
  DateTimeRange? selectedDateRange;

  final List<String> statusList = [
    'All',
    'Completed',
    'Scheduled',
    'Active',
    'Inactive',
    'Blocked',
  ];

  final List<String> typeList = [
    'All Types',
    'Routine',
    'Complaint',
    'Breakdown',
    'Installation',
  ];

  final List<Map<String, dynamic>> allVisits = [
    {
      'visitId': '#24',
      'visitType': 'Routine',
      'status': 'Completed',
      'contractNo': 'AMC-GREW-1010',
      'clientName': 'Jignesh Shah',
      'technicianName': 'Mahesh Makwana',
      'technicianPhone': '9727033445',
      'visitDateObj': DateTime(2026, 10, 18),
      'scheduledDate': 'Oct 18, 2026, 05:30 PM',
      'completedDate': 'Oct 18, 2026, 05:30 PM',
    },
    {
      'visitId': '#21',
      'visitType': 'Routine',
      'status': 'Scheduled',
      'contractNo': 'AMC-GREW-1009',
      'clientName': 'Ramesh Patel',
      'technicianName': 'Haresh Vaghela',
      'technicianPhone': '9909011223',
      'visitDateObj': DateTime(2026, 10, 22),
      'scheduledDate': 'Oct 22, 2026, 12:00 AM',
      'completedDate': '',
    },
  ];

  late List<Map<String, dynamic>> filteredVisits;

  @override
  void initState() {
    super.initState();
    filteredVisits = List<Map<String, dynamic>>.from(allVisits);
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }


  void _applyServiceFilters() {
    final query = searchController.text.trim().toLowerCase();

    setState(() {
      filteredVisits = allVisits.where((visit) {


        final matchesSearch = query.isEmpty ||
            visit['visitId']
                .toString()
                .toLowerCase()
                .contains(query) ||
            visit['contractNo']
                .toString()
                .toLowerCase()
                .contains(query) ||
            visit['clientName']
                .toString()
                .toLowerCase()
                .contains(query) ||
            visit['technicianName']
                .toString()
                .toLowerCase()
                .contains(query);

        // 2. Status Filter
        final matchesStatus = selectedStatus == 'All' ||
            visit['status']
                .toString()
                .toLowerCase() ==
                selectedStatus.toLowerCase();

        // 3. Visit Type Filter
        final matchesType = selectedType == 'All Types' ||
            visit['visitType']
                .toString()
                .toLowerCase() ==
                selectedType.toLowerCase();

        // 4. Date Range Filter
        bool matchesDate = true;

        if (selectedDateRange != null) {
          final DateTime visitDate =
          visit['visitDateObj'] as DateTime;

          final DateTime startDate = DateTime(
            selectedDateRange!.start.year,
            selectedDateRange!.start.month,
            selectedDateRange!.start.day,
          );

          final DateTime endDate = DateTime(
            selectedDateRange!.end.year,
            selectedDateRange!.end.month,
            selectedDateRange!.end.day,
            23,
            59,
            59,
          );

          matchesDate = !visitDate.isBefore(startDate) &&
              !visitDate.isAfter(endDate);
        }

        return matchesSearch &&
            matchesStatus &&
            matchesType &&
            matchesDate;
      }).toList();
    });
  }

  // Reset All Filters
  void _resetFilters() {
    setState(() {
      selectedStatus = 'All';
      selectedType = 'All Types';
      selectedDateRange = null;
      searchController.clear();

      filteredVisits =
      List<Map<String, dynamic>>.from(allVisits);
    });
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
      floatingActionButton: CustomButton(
        text: 'Add Service Visits',
        icon: Icons.add_rounded,
        iconAtStart: true,
        width: 50.w,
        height: 5.6.h,
        fontSize: 14.5.sp,
        onPressed: () {
          Get.to(()=> CreateServiceVisits());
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
                    _applyServiceFilters();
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
            child: filteredVisits.isEmpty
                ? Center(
              child: Text(
                'No Service Visits Found',
                style: TextStyle(
                  fontSize: 15.sp,
                  fontFamily: AppFonts.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            )
                : ListView.builder(
              padding: EdgeInsets.only(
                top: 0.5.h,
                bottom: 3.h,
              ),
              itemCount: filteredVisits.length,
              itemBuilder: (context, index) {
                final Map<String, dynamic> item = filteredVisits[index];

                return ServiceVisitsCardWidget(
                  visitId: '#${index + 1}',
                  visitType: item['visitType'].toString(),
                  status: item['status'].toString(),
                  contractNo: item['contractNo'].toString(),
                  clientName: item['clientName'].toString(),
                  technicianName: item['technicianName'].toString(),
                  technicianPhone: item['technicianPhone'].toString(),
                  scheduledDate: item['scheduledDate'].toString(),
                  completedDate: item['completedDate'].toString(),
                  onCallTap: () {},
                  onViewTap: () {},
                  onEditTap: () {
                    Get.to(()=> UpdateServiceVisits());
                  },
                  onCompleteTap: () {},
                );
              },
            ),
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
    String tempStatus = selectedStatus;
    String tempType = selectedType;
    DateTimeRange? tempDateRange = selectedDateRange;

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
                              setState(() {
                                selectedStatus = tempStatus;
                                selectedDateRange =
                                    tempDateRange;
                                selectedType = tempType;
                              });

                              _applyServiceFilters();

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
