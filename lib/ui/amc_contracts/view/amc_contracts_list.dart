import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:raiser_amc/core/storage/store_user_data.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:raiser_amc/core/utils/currency_formatter.dart';
import 'package:raiser_amc/core/utils/custom_app_bar.dart';
import 'package:raiser_amc/core/utils/custom_bottom_bar.dart';
import 'package:raiser_amc/core/utils/custom_button.dart';
import 'package:raiser_amc/core/utils/custom_dialog.dart';
import 'package:raiser_amc/core/utils/custom_dropdown.dart';
import 'package:raiser_amc/core/utils/custom_side_drawer.dart';
import 'package:raiser_amc/core/utils/custom_text_field.dart';
import 'package:raiser_amc/ui//amc_contracts/view/amc_contracts_details.dart';
import 'package:raiser_amc/ui/amc_contracts/controller/amc_contracts_controller.dart';
import 'package:raiser_amc/ui/amc_contracts/view/create_update_amc_contracts.dart';
import 'package:raiser_amc/ui/amc_contracts/widget/amc_contracts_card_widget.dart';
import 'package:sizer/sizer.dart';

class AmcContractsList extends StatefulWidget {
  const AmcContractsList({super.key});

  @override
  State<AmcContractsList> createState() => _AmcContractsListState();
}

class _AmcContractsListState extends State<AmcContractsList> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final TextEditingController searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final AmcContractsController amcController =
      Get.isRegistered<AmcContractsController>()
          ? Get.find<AmcContractsController>()
          : Get.put(AmcContractsController());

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
      amcController.loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    searchController.dispose();
    super.dispose();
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
      drawer: CustomSideDrawer(activeMenuId: 'amc_contracts'),
      bottomNavigationBar: const CustomBottomBar(
        selected: 3,
      ),
      floatingActionButton: (_isTechnician || _isClient)
          ? null
          : CustomButton(
              text: 'Add AMC',
              icon: Icons.add_rounded,
              iconAtStart: true,
              width: 50.w,
              height: 5.6.h,
              fontSize: 14.5.sp,
              onPressed: () {
                Get.to(() => CreateUpdateAmcContracts(isEdit: false));
              },
            ),
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        child: Stack(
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
                      onChanged: amcController.onSearchChanged,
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
                          FocusManager.instance.primaryFocus?.unfocus();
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
                child: Obx(() {
                  if (!amcController.isLoading.value &&
                      amcController.items.isEmpty) {
                    return RefreshIndicator(
                      onRefresh: amcController.refreshList,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        children: [
                          SizedBox(height: 15.h),
                          Center(
                            child: Text(
                              amcController.errorMessage.value.isNotEmpty
                                  ? amcController.errorMessage.value
                                  : 'No AMC Contracts Found',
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

                  final contracts = amcController.items;
                  final bool isPaging = amcController.isPaging.value;

                  return RefreshIndicator(
                    onRefresh: amcController.refreshList,
                    child: ListView.builder(
                      key: const PageStorageKey('amc_contracts_list_view'),
                      controller: _scrollController,
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.only(bottom: 2.h),
                      itemCount: contracts.length + (isPaging ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index >= contracts.length) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }

                        final contract = contracts[index];

                        return AmcContractCardWidget(
                          key: ValueKey(contract.id ?? index),
                          contractNo: contract.contractNumber ?? '-',
                          contractType: contract.amcType ?? '-',
                          status: contract.status ?? '-',
                          title: contract.equipment?.name ?? '-',
                          brand: contract.equipment?.brand ?? '-',
                          location:
                              contract.equipment?.location?.toString().trim() ??
                              '-',
                          clientName: contract.client?.name ?? '-',
                          clientPhone: contract.client?.phone ?? '',
                          duration:
                              '${_formatDate(contract.startDate)} - ${_formatDate(contract.endDate)}',
                          frequency: contract.serviceFrequency ?? '-',
                          price: CurrencyFormatter.format(contract.totalAmount),
                          paymentStatus: contract.paymentStatus ?? '-',
                          onCallTap: () {
                            FocusManager.instance.primaryFocus?.unfocus();
                          },
                          onViewTap: () {
                            FocusManager.instance.primaryFocus?.unfocus();
                            Get.to(() => AmcContractsDetails(amcId: contract.id));
                          },
                          onEditTap: _isClient
                              ? null
                              : () {
                            FocusManager.instance.primaryFocus?.unfocus();
                            Get.to(
                              () => CreateUpdateAmcContracts(
                                isEdit: true,
                                amcId: contract.id,
                              ),
                            );
                          },
                          onDeleteTap: _isClient
                              ? null
                              : () {
                            FocusManager.instance.primaryFocus?.unfocus();
                            showCustomDialog(
                              title: "Delete AMC",
                              message:
                                  "Are you sure you want to delete this AMC contract?",
                              customIcon: Icons.delete_outline_rounded,
                              isSuccess: false,
                              yesButtonText: "Yes",
                              noButtonText: "No",
                              onYes: () {
                                if (contract.id != null) {
                                  amcController.deleteAmc(id: contract.id!);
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
          ).paddingSymmetric(horizontal: 4.w, vertical: 1.h),
        ],
      ),
      ),
    );
  }


  String selectedStatus = 'All';
  DateTimeRange? selectedDateRange;
  String selectedFrequency = 'All Frequencies';


  final List<String> statusList = [
    'All Statuses',
    'Active',
    'Expired',
    'Cancelled',
    'Pending',
  ];

  final List<String> frequencyList = [
    'All Frequencies',
    'Monthly',
    'Quarterly',
    'Half-Yearly',
    'Yearly',
  ];
  void _showFilterDialog() {
    String tempStatus = amcController.selectedStatus.value;
    DateTimeRange? tempDateRange = amcController.selectedDateRange.value;
    String tempFrequency = amcController.selectedFrequency.value;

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
                                tempStatus = 'All Statuses';
                                tempDateRange = null;
                                tempFrequency = 'All Frequencies';
                              });
                              amcController.resetFilters();
                              Navigator.pop(context);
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
                              amcController.applyFilters(
                                status: tempStatus,
                                frequency: tempFrequency,
                                dateRange: tempDateRange,
                              );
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
