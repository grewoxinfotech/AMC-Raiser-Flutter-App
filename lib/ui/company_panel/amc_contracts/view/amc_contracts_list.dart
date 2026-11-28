import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:raiser_amc/core/utils/custom_app_bar.dart';
import 'package:raiser_amc/core/utils/custom_bottom_bar.dart';
import 'package:raiser_amc/core/utils/custom_button.dart';
import 'package:raiser_amc/core/utils/custom_dropdown.dart';
import 'package:raiser_amc/core/utils/custom_side_drawer.dart';
import 'package:raiser_amc/core/utils/custom_text_field.dart';
import 'package:raiser_amc/ui/company_panel/amc_contracts/view/amc_contracts_details.dart';
import 'package:raiser_amc/ui/company_panel/amc_contracts/view/create_update_amc_contracts.dart';
import 'package:raiser_amc/ui/company_panel/amc_contracts/widget/amc_contracts_card_widget.dart';
import 'package:raiser_amc/ui/company_panel/equipment/widgets/equipment_type_bottom_sheet.dart';
import 'package:sizer/sizer.dart';

class AmcContractsList extends StatefulWidget {
  const AmcContractsList({super.key});

  @override
  State<AmcContractsList> createState() => _AmcContractsListState();
}

class _AmcContractsListState extends State<AmcContractsList> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final TextEditingController searchController = TextEditingController();

  final List<Map<String, dynamic>> allContracts = [
    {
      'contractNo': 'AMC-GREW-1009',
      'contractType': 'Comprehensive',
      'status': 'Active',
      'title': 'OT & Stretcher Bed Elevator (16 Passenger)',
      'brand': 'Schindler',
      'location': 'Block A - Near Emergency Ward, Ground to 5th Floor',
      'clientName': 'Ramesh Patel',
      'clientPhone': '9825012345',
      'startDate': DateTime(2026, 9, 1),
      'endDate': DateTime(2027, 9, 1),
      'duration': 'Sep 1, 2026 - Sep 1, 2027',
      'frequency': 'Quarterly',
      'price': '₹12,000',
      'paymentStatus': 'Paid',
    },
    {
      'contractNo': 'AMC-GREW-1010',
      'contractType': 'Non-Comprehensive',
      'status': 'Inactive',
      'title': 'Central HVAC Chiller Unit 450 TR',
      'brand': 'Carrier',
      'location': 'Terrace Plant Room - Main Building',
      'clientName': 'Suresh Shah',
      'clientPhone': '9879054321',
      'startDate': DateTime(2026, 6, 15),
      'endDate': DateTime(2027, 6, 14),
      'duration': 'Jun 15, 2026 - Jun 14, 2027',
      'frequency': 'Monthly',
      'price': '₹25,000',
      'paymentStatus': 'Pending',
    },
  ];

  List<Map<String, dynamic>> get filteredContracts {
    return allContracts.where((contract) {

      final search = searchController.text.toLowerCase().trim();

      final matchesSearch = search.isEmpty ||
          contract['contractNo'].toString().toLowerCase().contains(search) ||
          contract['title'].toString().toLowerCase().contains(search) ||
          contract['brand'].toString().toLowerCase().contains(search) ||
          contract['clientName'].toString().toLowerCase().contains(search) ||
          contract['location'].toString().toLowerCase().contains(search);


      final matchesStatus = selectedStatus == 'All' ||
          contract['status'].toString().toLowerCase() ==
              selectedStatus.toLowerCase();


      final matchesFrequency = selectedFrequency == 'All Frequencies' ||
          contract['frequency'].toString().toLowerCase() ==
              selectedFrequency.toLowerCase();

      final startDate = contract['startDate'] as DateTime;
      final endDate = contract['endDate'] as DateTime;

      final matchesDate = selectedDateRange == null ||
          (!startDate.isAfter(selectedDateRange!.end) &&
              !endDate.isBefore(selectedDateRange!.start));

      return matchesSearch &&
          matchesStatus &&
          matchesFrequency &&
          matchesDate;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      key: _scaffoldKey,
      drawer: CustomSideDrawer(activeMenuId: 'amc_contracts'),
      bottomNavigationBar: const CustomBottomBar(
        selected: 3,
      ),
      floatingActionButton: CustomButton(
        text: 'Add AMC',
        icon: Icons.add_rounded,
        iconAtStart: true,
        width: 50.w,
        height: 5.6.h,
        fontSize: 14.5.sp,
        onPressed: () {
          Get.to(()=> CreateUpdateAmcContracts(isEdit: false,));
        },
      ),
      body: Stack(
        children: [
          Column(
            children: [
              SizedBox(height: 6.h),

              CustomAppBar(
                title: 'AMC Contracts',
                isMenu: true,
                onMenuTap: () {
                  _scaffoldKey.currentState?.openDrawer();
                },
              ),

              SizedBox(height: 2.h),

              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Search TextField
                  Expanded(
                    child: CustomTextField(
                      label: "",
                      hintText: "Search AMC Contracts....",
                      prefixIcon: Icons.search,
                      controller: searchController,
                      onChanged: (value) {
                        // Search Logic
                      },
                    ),
                  ),

                  SizedBox(width: 3.w),

                  // Filter Button
                  Container(
                    height: 5.5.h,
                    width: 5.5.h,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300, width: 1),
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
                        onTap: () {
                          _showFilterDialog();
                        },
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

              SizedBox(height: 2.h,),

              Expanded(
                child: filteredContracts.isEmpty
                    ? Center(
                  child: Text(
                    'No AMC Contracts Found',
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontFamily: AppFonts.medium,
                      color: AppColors.textSecondary,
                    ),
                  ),
                )
                    : ListView.builder(
                  padding: EdgeInsets.only(bottom: 2.h),
                  itemCount: filteredContracts.length,
                  itemBuilder: (context, index) {
                    final contract = filteredContracts[index];

                    return AmcContractCardWidget(
                      contractNo: contract['contractNo'],
                      contractType: contract['contractType'],
                      status: contract['status'],
                      title: contract['title'],
                      brand: contract['brand'],
                      location: contract['location'],
                      clientName: contract['clientName'],
                      clientPhone: contract['clientPhone'],
                      duration: contract['duration'],
                      frequency: contract['frequency'],
                      price: contract['price'],
                      paymentStatus: contract['paymentStatus'],
                      onCallTap: () {
                        // Call action
                      },
                      onViewTap: () {
                        Get.to(()=>AmcContractsDetails());
                      },
                      onEditTap: () {
                        Get.to(()=> CreateUpdateAmcContracts(isEdit: true,));
                      },
                      onDeleteTap: () {
                        // Delete action
                      },
                    );
                  },
                ),
              ),
            ],
          ).paddingSymmetric(horizontal: 4.w, vertical: 1.h),
        ],
      ),
    );
  }


  String selectedStatus = 'All';
  DateTimeRange? selectedDateRange;
  String selectedFrequency = 'All Frequencies';


  final List<String> statusList = [
    'All',
    'Active',
    'Inactive',
    'Blocked',
  ];

  final List<String> frequencyList = [
    'All Frequencies',
    'Monthly',
    'Quarterly',
    'Half-Yearly',
    'Yearly',
  ];
  void _showFilterDialog() {
    String tempStatus = selectedStatus;
    DateTimeRange? tempDateRange = selectedDateRange;
    String tempFrequency = selectedFrequency;

    String formatDate(DateTime date) {
      const months = [
        'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
        'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
      ];
      return '${months[date.month - 1]} ${date.day}, ${date.year}';
    }

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return Dialog(
              backgroundColor: AppColors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              insetPadding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Padding(
                padding: EdgeInsets.all(4.5.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Filter AMC Contracts',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontFamily: AppFonts.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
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
                                  color: AppColors.black.withOpacity(0.06),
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

                    // 1. Status & Frequency બંને CustomDropdown
                    Row(
                      children: [
                        Expanded(
                          child: CustomDropdown<String>(
                            label: 'Status',
                            hintText: 'All',
                            prefixIcon: Icons.toggle_on_outlined,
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
                            label: 'Frequency',
                            hintText: 'All Frequencies',
                            prefixIcon: Icons.repeat_rounded,
                            value: tempFrequency,
                            items: frequencyList,
                            itemLabel: (item) => item,
                            isSearch: false,
                            onChanged: (val) {
                              if (val != null) {
                                setDialogState(() {
                                  tempFrequency = val;
                                });
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 2.h),

                    // 2. Duration / Date Range Picker (Start — End)
                    Text(
                      'Duration',
                      style: TextStyle(
                        fontSize: 15.sp,
                        fontFamily: AppFonts.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 1.5.h),
                    GestureDetector(
                      onTap: () async {
                        final picked = await showDateRangePicker(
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
                          border: Border.all(color: AppColors.border, width: 1),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.calendar_today_outlined,
                              size: 19.sp,
                              color: AppColors.primary, // તમારા નવા dropdown મુજબ primary color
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

                    // Apply & Reset Buttons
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
                                tempFrequency = 'All Frequencies';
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
                                selectedDateRange = tempDateRange;
                                selectedFrequency = tempFrequency;
                              });
                            //  _applyContractFilters();
                              Navigator.pop(context);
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
