import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_utils/get_utils.dart';
import 'package:raiser_amc/core/api_services/api_endpoint.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:raiser_amc/core/utils/custom_app_bar.dart';
import 'package:raiser_amc/core/utils/custom_bottom_bar.dart';
import 'package:raiser_amc/core/utils/custom_button.dart';
import 'package:raiser_amc/core/utils/custom_dropdown.dart';
import 'package:raiser_amc/core/utils/custom_pdf_downloader.dart';
import 'package:raiser_amc/core/utils/custom_side_drawer.dart';
import 'package:raiser_amc/core/utils/custom_snackbar.dart';
import 'package:raiser_amc/core/utils/custom_text_field.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:raiser_amc/ui/invoices/controller/invoice_controller.dart';
import 'package:raiser_amc/ui/invoices/modal/invoice_list_modal.dart';
import 'package:raiser_amc/ui/invoices/view/create_invoice.dart';
import 'package:raiser_amc/ui/invoices/view/record_client_payment_screen.dart';
import 'package:raiser_amc/ui/invoices/view/update_incvoice.dart';
import 'package:raiser_amc/ui/invoices/widget/invoice_card_widget.dart';
import 'package:sizer/sizer.dart';

class InvoiceList extends StatefulWidget {
  const InvoiceList({super.key});

  @override
  State<InvoiceList> createState() => _InvoiceListState();
}

class _InvoiceListState extends State<InvoiceList> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final TextEditingController searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final InvoiceController invoiceController =
      Get.isRegistered<InvoiceController>()
          ? Get.find<InvoiceController>()
          : Get.put(InvoiceController());

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      invoiceController.loadMore();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    searchController.dispose();
    super.dispose();
  }

  String _formatDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '-';
    final dt = DateTime.tryParse(raw.trim())?.toLocal();
    if (dt == null) return raw;
    return '${dt.month}/${dt.day}/${dt.year}';
  }

  String _formatAmount(String? raw, String symbol) {
    if (raw == null || raw.trim().isEmpty) return '';
    final double? val = double.tryParse(raw.trim());
    if (val == null) return '$symbol$raw';
    final bool isWhole = val == val.roundToDouble();
    final String numStr =
        isWhole ? val.round().toString() : val.toStringAsFixed(2);
    final parts = numStr.split('.');
    final String formattedInt = _formatIndianDigits(parts[0]);
    return parts.length > 1
        ? '$symbol$formattedInt.${parts[1]}'
        : '$symbol$formattedInt';
  }

  String _formatIndianDigits(String digits) {
    if (digits.length <= 3) return digits;
    final lastThree = digits.substring(digits.length - 3);
    var remaining = digits.substring(0, digits.length - 3);
    final List<String> groups = [];
    while (remaining.length > 2) {
      groups.add(remaining.substring(remaining.length - 2));
      remaining = remaining.substring(0, remaining.length - 2);
    }
    if (remaining.isNotEmpty) groups.add(remaining);
    return '${groups.reversed.join(',')},$lastThree';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,

      drawer: CustomSideDrawer(activeMenuId: 'invoices'),
      bottomNavigationBar: const CustomBottomBar(selected: -4),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,

      floatingActionButton: CustomButton(
        text: 'Add Invoices',
        icon: Icons.add_rounded,
        iconAtStart: true,
        width: 50.w,
        height: 5.6.h,
        fontSize: 14.5.sp,
        onPressed: () {
          Get.to(() => CreateInvoice());
        },
      ),

      body: Column(
        children: [
          SizedBox(height: 6.h),

          CustomAppBar(
            title: 'Invoices',
            isMenu: true,
            onMenuTap: () {
              _scaffoldKey.currentState?.openDrawer();
            },
          ),

          SizedBox(height: 2.h),

          Row(
            children: [
              Expanded(
                child: CustomTextField(
                  label: '',
                  hintText: 'Search Invoices....',
                  prefixIcon: Icons.search,
                  controller: searchController,
                  onChanged: (value) {
                    invoiceController.onSearchChanged(value);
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

          Expanded(
            child: Obx(() {
              if (invoiceController.isLoading.value &&
                  invoiceController.items.isEmpty) {
                return const SizedBox.shrink();
              }

              if (invoiceController.items.isEmpty) {
                return RefreshIndicator(
                  onRefresh: () => invoiceController.refreshList(),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      SizedBox(height: 22.h),
                      Center(
                        child: Text(
                          'No Invoices Found',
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
                onRefresh: () => invoiceController.refreshList(),
                child: ListView.builder(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.only(top: 0.5.h, bottom: 10.h),
                  itemCount:
                      invoiceController.items.length +
                      (invoiceController.isPaging.value ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index >= invoiceController.items.length) {
                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: 2.h),
                        child: const Center(
                          child: CircularProgressIndicator(),
                        ),
                      );
                    }

                    final Invoices item = invoiceController.items[index];
                    final String symbol =
                        item.currency?.symbolNative ?? '₹';

                    return InvoiceCardWidget(
                      invoiceNo: item.invoiceNumber ?? '-',
                      status: item.status ?? '-',
                      organizationName:
                          item.client?.name ?? item.company?.name ?? '-',
                      clientName:
                          item.client?.phone ?? item.client?.email ?? '-',
                      contractNo: item.amc?.contractNumber ?? '',
                      dueDate: _formatDate(item.dueDate),
                      totalAmount: _formatAmount(item.amount, symbol),
                      paidAmount: _formatAmount(item.paidAmount, symbol),
                      dueAmount: _formatAmount(item.dueAmount, symbol),

                      onPaymentTap: () {
                        Get.to(() => RecordClientPaymentScreen(invoiceId: item.id));
                      },

                      onPrintTap: () async {
                        final String printUrl = (item.printUrl ?? '').trim().isNotEmpty
                            ? item.printUrl!.trim()
                            : (item.id != null
                                ? '${ApiEndpoint.invoiceList}/${item.id}/print'
                                : '');
                        if (printUrl.isEmpty) {
                          AppSnackbar.show(
                            title: 'Print Error',
                            message: 'Print URL not available.',
                            isSuccess: false,
                          );
                          return;
                        }
                        final Uri? uri = Uri.tryParse(printUrl);
                        if (uri == null ||
                            !await launchUrl(
                              uri,
                              mode: LaunchMode.externalApplication,
                            )) {
                          AppSnackbar.show(
                            title: 'Print Error',
                            message: 'Unable to open print page.',
                            isSuccess: false,
                          );
                        }
                      },

                      onDownloadTap: () async {
                        final String rawUrl =
                            (item.downloadUrl ?? '').trim().isNotEmpty
                                ? item.downloadUrl!.trim()
                                : ((item.pdfUrl ?? '').trim().isNotEmpty
                                    ? item.pdfUrl!.trim()
                                    : (item.id != null
                                        ? '${ApiEndpoint.invoiceList}/${item.id}/download'
                                        : ''));
                        if (rawUrl.isEmpty) {
                          AppSnackbar.show(
                            title: 'Download Error',
                            message: 'PDF download URL not available.',
                            isSuccess: false,
                          );
                          return;
                        }
                        final String safeName =
                            (item.invoiceNumber ?? 'Invoice-${item.id ?? ''}')
                                .replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
                        await downloadFile(rawUrl, context, safeName, 'pdf');
                      },

                      onEditTap: () {
                        Get.to(() => UpdateInvoice(invoiceId: item.id));
                      },
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ).paddingSymmetric(horizontal: 4.w, vertical: 1.h),
    );
  }

  final List<String> statusList = [
    'All',
    'Paid',
    'Partially Paid',
    'Unpaid',
    'Overdue',
    'Cancelled',
  ];

  void _showFilterDialog() {
    String tempStatus = invoiceController.selectedStatus.value;
    DateTimeRange? tempDateRange = invoiceController.selectedDateRange.value;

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
                          'Filter Invoices',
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

                    // Status + Priority Dropdown
                    CustomDropdown<String>(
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
                              });
                              searchController.clear();
                              invoiceController.searchQuery.value = '';
                              invoiceController.resetFilters();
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
                              invoiceController.applyFilters(
                                status: tempStatus,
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
