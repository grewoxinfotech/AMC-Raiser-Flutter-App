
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
import 'package:raiser_amc/ui/company_panel/complaints/view/create_update_complaint.dart';
import 'package:raiser_amc/ui/company_panel/complaints/widget/complaints_card_widget.dart';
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

  String selectedStatus = 'All';
  String selectedPriority = 'All Priorities';
  DateTimeRange? selectedDateRange;

  final List<String> statusList = [
    'All',
    'Open',
    'Resolved',
    'Active',
    'Inactive',
    'Blocked',
  ];

  final List<String> priorityList = [
    'All Priorities',
    'Critical',
    'High',
    'Medium',
    'Low',
  ];

  // Sample Complaints Data
  final List<Map<String, dynamic>> allComplaints = [
    {
      'ticketNo': 'TKT202600016',
      'priority': 'High',
      'status': 'Open',
      'issueDescription': 'Abc .............',
      'organizationName': 'Shree Ram Hospital & Trauma Centre',
      'clientName': 'Ramesh Patel',
      'clientPhone': '9825012345',
      'equipmentName': 'OT & Stretcher Bed Elevator (16 Passenger)',
      'brand': 'Schindler',
      'modelAndSerial': 'SCH-5500-MED • S/N: SN-SCH-2024-8841',
      'dateObj': DateTime(2026, 11, 20),
      'createdDate': 'Nov 20, 2026',
    },
    {
      'ticketNo': 'TKT-5037',
      'priority': 'Critical',
      'status': 'Resolved',
      'issueDescription':
      'Abnormal rattling sound observed in drive unit',
      'organizationName': 'Shree Ram Hospital & Trauma Centre',
      'clientName': 'Ramesh Patel',
      'clientPhone': '9825012345',
      'equipmentName': 'OT & Stretcher Bed Elevator (16 Passenger)',
      'brand': 'Schindler',
      'modelAndSerial': 'SCH-5500-MED • S/N: SN-SCH-2024-8841',
      'dateObj': DateTime(2026, 11, 18),
      'createdDate': 'Nov 18, 2026',
    },
    {
      'ticketNo': 'TKT-5041',
      'priority': 'Medium',
      'status': 'Resolved',
      'issueDescription':
      'Door alignment slightly delayed when opening',
      'organizationName': 'Shree Ram Hospital & Trauma Centre',
      'clientName': 'Ramesh Patel',
      'clientPhone': '9825012345',
      'equipmentName': 'OT & Stretcher Bed Elevator (16 Passenger)',
      'brand': 'Schindler',
      'modelAndSerial': 'SCH-5500-MED • S/N: SN-SCH-2024-8841',
      'dateObj': DateTime(2026, 11, 18),
      'createdDate': 'Nov 18, 2026',
    },
    {
      'ticketNo': 'TKT-5043',
      'priority': 'Low',
      'status': 'Resolved',
      'issueDescription':
      'Indicator lights on main panel flickering intermittently',
      'organizationName': 'Akshar Heights Commercial Hub',
      'clientName': 'Jignesh Shah',
      'clientPhone': '9879054321',
      'equipmentName': 'Daikin VRV IV Central AC Plant',
      'brand': 'Daikin',
      'modelAndSerial': 'RXYQ24TY1 • S/N: DK-VRV-99214A',
      'dateObj': DateTime(2026, 11, 18),
      'createdDate': 'Nov 18, 2026',
    },
  ];

  late List<Map<String, dynamic>> filteredComplaints;

  @override
  void initState() {
    super.initState();

    filteredComplaints =
    List<Map<String, dynamic>>.from(allComplaints);
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // Apply Search + All Filters
  void _applyComplaintFilters() {
    final query = searchController.text.trim().toLowerCase();

    setState(() {
      filteredComplaints = allComplaints.where((item) {
        // 1. Search Filter
        final matchesSearch = query.isEmpty ||
            item['ticketNo']
                .toString()
                .toLowerCase()
                .contains(query) ||
            item['organizationName']
                .toString()
                .toLowerCase()
                .contains(query) ||
            item['clientName']
                .toString()
                .toLowerCase()
                .contains(query) ||
            item['equipmentName']
                .toString()
                .toLowerCase()
                .contains(query) ||
            item['issueDescription']
                .toString()
                .toLowerCase()
                .contains(query);

        // 2. Status Filter
        final matchesStatus = selectedStatus == 'All' ||
            item['status']
                .toString()
                .toLowerCase() ==
                selectedStatus.toLowerCase();

        // 3. Priority Filter
        final matchesPriority =
            selectedPriority == 'All Priorities' ||
                item['priority']
                    .toString()
                    .toLowerCase() ==
                    selectedPriority.toLowerCase();

        // 4. Date Range Filter
        bool matchesDate = true;

        if (selectedDateRange != null) {
          final DateTime itemDate =
          item['dateObj'] as DateTime;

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

          matchesDate = !itemDate.isBefore(startDate) &&
              !itemDate.isAfter(endDate);
        }

        return matchesSearch &&
            matchesStatus &&
            matchesPriority &&
            matchesDate;
      }).toList();
    });
  }

  // Reset Filters
  void _resetFilters() {
    setState(() {
      selectedStatus = 'All';
      selectedPriority = 'All Priorities';
      selectedDateRange = null;

      searchController.clear();

      filteredComplaints =
      List<Map<String, dynamic>>.from(allComplaints);
    });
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
      floatingActionButton: CustomButton(
        text: 'Add Complaints',
        icon: Icons.add_rounded,
        iconAtStart: true,
        width: 50.w,
        height: 5.6.h,
        fontSize: 14.5.sp,
        onPressed: () {
            Get.to(()=>CreateUpdateComplaint(isEdit: false,));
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
                    _applyComplaintFilters();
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
            child: filteredComplaints.isEmpty
                ? Center(
              child: Text(
                'No Complaints Found',
                style: TextStyle(
                  fontSize: 14.sp,
                  fontFamily: AppFonts.medium,
                  color: AppColors.textSecondary,
                ),
              ),
            )
                : ListView.builder(
              padding: EdgeInsets.only(
                top: 0.5.h,
                bottom: 3.h,
              ),
              itemCount: filteredComplaints.length,
              itemBuilder: (context, index) {
                final Map<String, dynamic> item =
                filteredComplaints[index];

                return ComplaintsCardWidget(
                  ticketNo: item['ticketNo'].toString(),
                  priority: item['priority'].toString(),
                  status: item['status'].toString(),
                  issueDescription:
                  item['issueDescription'].toString(),
                  organizationName:
                  item['organizationName'].toString(),
                  clientName: item['clientName'].toString(),
                  clientPhone: item['clientPhone'].toString(),
                  equipmentName:
                  item['equipmentName'].toString(),
                  brand: item['brand'].toString(),
                  modelAndSerial:
                  item['modelAndSerial'].toString(),
                  createdDate:
                  item['createdDate'].toString(),

                  onCallTap: () {
                    // Call Client Logic
                  },

                  onCompleteTap: () {
                    // Mark Ticket as Resolved
                  },

                  onViewTap: () {
                    // View Ticket Details
                  },

                  onEditTap: () {
                    Get.to(()=>CreateUpdateComplaint(isEdit: true,));
                  },

                  onDeleteTap: () {
                    // Delete Ticket Confirmation
                  },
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
    String tempPriority = selectedPriority;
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
                                selectedPriority = tempPriority;
                                selectedDateRange = tempDateRange;
                              });

                              _applyComplaintFilters();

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
