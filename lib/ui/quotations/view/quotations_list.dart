import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:raiser_amc/core/api_services/api_endpoint.dart';
import 'package:raiser_amc/core/storage/store_user_data.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:raiser_amc/core/utils/currency_formatter.dart';
import 'package:raiser_amc/core/utils/custom_app_bar.dart';
import 'package:raiser_amc/core/utils/custom_bottom_bar.dart';
import 'package:raiser_amc/core/utils/custom_button.dart';
import 'package:raiser_amc/core/utils/custom_dropdown.dart';
import 'package:raiser_amc/core/utils/custom_error_dialog.dart';
import 'package:raiser_amc/core/utils/custom_pdf_downloader.dart';
import 'package:raiser_amc/core/utils/custom_side_drawer.dart';
import 'package:raiser_amc/core/utils/custom_snackbar.dart';
import 'package:raiser_amc/core/utils/custom_text_field.dart';
import 'package:raiser_amc/ui/quotations/controller/quotations_controller.dart';
import 'package:raiser_amc/ui/quotations/view/create_quotations.dart';
import 'package:raiser_amc/ui/quotations/view/update_quotations.dart';
import 'package:raiser_amc/ui/quotations/widget/quotations_card_widget.dart';
import 'package:sizer/sizer.dart';
import 'package:url_launcher/url_launcher.dart';

class QuotationsList extends StatefulWidget {
  const QuotationsList({super.key});

  @override
  State<QuotationsList> createState() => _QuotationsListState();
}

class _QuotationsListState extends State<QuotationsList> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final QuotationsController quotationsController =
      Get.isRegistered<QuotationsController>()
      ? Get.find<QuotationsController>()
      : Get.put(QuotationsController());

  final List<String> statusList = [
    'All Status',
    'Draft',
    'Sent',
    'Approved',
    'Rejected',
    'Expired',
    'Converted',
  ];

  bool _isClient = SaveDataLocal.isClientCached;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    SaveDataLocal.isClient().then((val) {
      if (mounted && val != _isClient) {
        setState(() => _isClient = val);
      }
    });
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    if (currentScroll >= maxScroll - 160) {
      quotationsController.loadMore();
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
    if (raw == null || raw.trim().isEmpty) return 'N/A';
    try {
      final dt = DateTime.parse(raw.trim()).toLocal();
      return DateFormat('dd/MM/yy').format(dt);
    } catch (_) {
      return raw.trim();
    }
  }

  String _formatAmount(String? raw, String symbol) {
    return CurrencyFormatter.format(raw, symbol: symbol);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,
      drawer: CustomSideDrawer(activeMenuId: 'quotations'),
      bottomNavigationBar: const CustomBottomBar(selected: -1),
      floatingActionButton: _isClient
          ? null
          : CustomButton(
              text: 'Create Quotation',
              icon: Icons.add_rounded,
              iconAtStart: true,
              width: 48.w,
              height: 5.6.h,
              fontSize: 14.5.sp,
              onPressed: () {
                Get.to(() => const CreateQuotations());
              },
            ),
      body: Column(
        children: [
          SizedBox(height: 6.h),

          CustomAppBar(
            title: 'Quotations',
            isMenu: true,
            onMenuTap: () {
              _scaffoldKey.currentState?.openDrawer();
            },
          ),
          SizedBox(height: 2.h),

          // Search Bar + Filter Button
          Row(
            children: [
              Expanded(
                child: CustomTextField(
                  label: "",
                  hintText: 'Search Quotations....',
                  prefixIcon: Icons.search,
                  controller: searchController,
                  onChanged: quotationsController.onSearchChanged,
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
                      color: AppColors.black.withValues(alpha: 0.10),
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

          // Quotations List
          Expanded(
            child: Obx(() {
              final list = quotationsController.items;

              if (quotationsController.isLoading.value && list.isEmpty) {
                return const SizedBox.shrink();
              }

              if (list.isEmpty) {
                return RefreshIndicator(
                  onRefresh: () => quotationsController.refreshList(),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      SizedBox(height: 25.h),
                      Center(
                        child: Text(
                          'No quotations found',
                          style: TextStyle(
                            fontSize: 15.sp,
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
                onRefresh: () => quotationsController.refreshList(),
                child: ListView.separated(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.only(bottom: 8.h),
                  itemCount:
                      list.length +
                      (quotationsController.isPaging.value ? 1 : 0),
                  separatorBuilder: (_, __) => SizedBox(height: 1.8.h),
                  itemBuilder: (context, index) {
                    if (index >= list.length) {
                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: 2.h),
                        child: const Center(child: CircularProgressIndicator()),
                      );
                    }

                    final item = list[index];
                    final String symbol = item.currency?.symbolNative ?? '₹';

                    return QuotationsCardWidget(
                      quotationCode: item.quotationNumber ?? 'N/A',
                      subtitle: item.quotationType ?? 'N/A',
                      clientName:
                          item.customerName ?? item.client?.name ?? 'N/A',
                      validUntil: _formatDate(item.validUntil),
                      amount: _formatAmount(item.amount, symbol),
                      status: item.status ?? 'N/A',
                      onConvertOrHistoryTap: () async {
                        if (item.id == null) return;
                        final bool isConverted =
                            (item.status ?? '').trim().toLowerCase() ==
                            'converted';
                        if (isConverted) {
                          final String invLabel =
                              item.convertedInvoice?.invoiceNumber ??
                              (item.convertedInvoiceId != null
                                  ? '#${item.convertedInvoiceId}'
                                  : '');
                          showCustomErrorDialog(
                            title: 'Unconvert Quotation?',
                            message: invLabel.isNotEmpty
                                ? 'Are you sure you want to revert ${item.quotationNumber ?? 'this quotation'} and remove Invoice $invLabel?'
                                : 'Are you sure you want to revert ${item.quotationNumber ?? 'this quotation'} and remove its linked invoice?',
                            isSuccess: false,
                            buttonText: 'Okay',
                            cancelButtonText: 'Cancel',
                            onTap: () {
                              quotationsController.unconvertQuotation(item.id!);
                            },
                          );
                          return;
                        }
                        await quotationsController.convertQuotationToInvoice(
                          item.id!,
                        );
                      },
                      onPrintTap: () async {
                        final String printUrl =
                            (item.printUrl ?? '').trim().isNotEmpty
                            ? item.printUrl!.trim()
                            : (item.id != null
                                  ? '${ApiEndpoint.quotationsList}/${item.id}/print'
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
                                        ? '${ApiEndpoint.quotationsList}/${item.id}/download'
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
                            (item.quotationNumber ??
                                    'Quotation-${item.id ?? ''}')
                                .replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
                        await downloadFile(rawUrl, context, safeName, 'pdf');
                      },
                      onEditTap: _isClient
                          ? null
                          : () {
                        Get.to(() => UpdateQuotations(quotationId: item.id));
                      },
                      onDeleteTap: _isClient
                          ? null
                          : () {
                        if (item.id == null) return;
                        showCustomErrorDialog(
                          title: 'Delete Quotation?',
                          message:
                              'Are you sure you want to delete ${item.quotationNumber ?? 'this quotation'}?',
                          isSuccess: false,
                          buttonText: 'Delete',
                          cancelButtonText: 'Cancel',
                          onTap: () {
                            quotationsController.deleteQuotation(item.id!);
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
    );
  }

  void _showFilterDialog() {
    String tempStatus = quotationsController.selectedStatus.value;
    DateTimeRange? tempDateRange = quotationsController.selectedDateRange.value;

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
                          'Filter Quotations',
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
                                  color: AppColors.black.withValues(
                                    alpha: 0.06,
                                  ),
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

                    // Status Dropdown
                    CustomDropdown<String>(
                      label: 'Status',
                      hintText: 'All Status',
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
                              searchController.clear();
                              quotationsController.resetFilters();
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
                              quotationsController.applyFilters(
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
