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
import 'package:raiser_amc/core/utils/custom_pdf_downloader.dart';
import 'package:raiser_amc/core/utils/custom_side_drawer.dart';
import 'package:raiser_amc/core/utils/custom_snackbar.dart';
import 'package:raiser_amc/core/utils/custom_text_field.dart';
import 'package:raiser_amc/ui/payment/controller/payments_controller.dart';
import 'package:raiser_amc/ui/payment/view/create_record_client_payment.dart';
import 'package:raiser_amc/ui/payment/view/update_record_client_payment.dart';
import 'package:raiser_amc/ui/payment/widget/payment_card_widget.dart';
import 'package:sizer/sizer.dart';
import 'package:url_launcher/url_launcher.dart';

class PaymentList extends StatefulWidget {
  const PaymentList({super.key});

  @override
  State<PaymentList> createState() => _PaymentListState();
}

class _PaymentListState extends State<PaymentList> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final TextEditingController searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final PaymentsController paymentsController =
      Get.isRegistered<PaymentsController>()
          ? Get.find<PaymentsController>()
          : Get.put(PaymentsController());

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
      paymentsController.loadMore();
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
    try {
      final dt = DateTime.parse(raw.trim()).toLocal();
      return DateFormat('dd MMM yyyy').format(dt);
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
      drawer: CustomSideDrawer(activeMenuId: 'payments'),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: const CustomBottomBar(selected: -5),
      floatingActionButton: _isClient
          ? null
          : CustomButton(
              text: 'Record Payments',
              icon: Icons.add_rounded,
              iconAtStart: true,
              width: 50.w,
              height: 5.6.h,
              fontSize: 14.5.sp,
              onPressed: () {
                Get.to(() => CreateRecordClientPayment());
              },
            ),
      body: Column(
        children: [
          SizedBox(height: 6.h),

          CustomAppBar(
            title: 'Payments',
            isMenu: true,
            onMenuTap: () {
              _scaffoldKey.currentState?.openDrawer();
            },
          ),

          SizedBox(height: 2.h),

          CustomTextField(
            label: '',
            hintText: 'Search Payments.....',
            prefixIcon: Icons.search,
            controller: searchController,
            onChanged: paymentsController.onSearchChanged,
          ),

          SizedBox(height: 2.h),

          Expanded(
            child: Obx(() {
              final list = paymentsController.items;

              if (paymentsController.isLoading.value && list.isEmpty) {
                return const SizedBox.shrink();
              }

              if (list.isEmpty) {
                return RefreshIndicator(
                  onRefresh: () => paymentsController.refreshList(),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      SizedBox(height: 25.h),
                      Center(
                        child: Text(
                          'No Payments Found',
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
                onRefresh: () => paymentsController.refreshList(),
                child: ListView.builder(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.only(top: 0.5.h, bottom: 8.h),
                  itemCount:
                      list.length +
                      (paymentsController.isPaging.value ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index >= list.length) {
                      return Padding(
                        padding: EdgeInsets.symmetric(vertical: 2.h),
                        child: const Center(child: CircularProgressIndicator()),
                      );
                    }

                    final item = list[index];
                    final String symbol =
                        item.invoice?.currency?.symbolNative ?? '₹';

                    return PaymentCardWidget(
                      receiptNo: item.receiptNumber ?? '-',
                      status: item.status ?? '-',
                      clientName:
                          item.client?.name ?? item.company?.name ?? '-',
                      clientPhone:
                          item.client?.phone ?? item.client?.email ?? '-',
                      invoiceNo: item.invoice?.invoiceNumber ?? '-',
                      contractNo: item.invoice?.amc?.contractNumber ?? '',
                      paymentDate: _formatDate(item.paymentDate),
                      paymentMethod: item.paymentMethod ?? '-',
                      amount: _formatAmount(item.amount, symbol),

                      onCallTap: () async {
                        final String phone = (item.client?.phone ?? '').trim();
                        if (phone.isEmpty) return;
                        final Uri telUri = Uri(scheme: 'tel', path: phone);
                        if (await canLaunchUrl(telUri)) {
                          await launchUrl(telUri);
                        }
                      },

                      onInvoiceTap: () {},

                      onPrintTap: () async {
                        final String printUrl =
                            (item.printUrl ?? '').trim().isNotEmpty
                                ? item.printUrl!.trim()
                                : (item.id != null
                                    ? '${ApiEndpoint.paymentList}/${item.id}/print'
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
                                        ? '${ApiEndpoint.paymentList}/${item.id}/download'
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
                            (item.receiptNumber ?? 'Receipt-${item.id ?? ''}')
                                .replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
                        await downloadFile(rawUrl, context, safeName, 'pdf');
                      },

                      onEditTap: _isClient
                          ? null
                          : () {
                        Get.to(() => UpdateRecordClientPayment(payment: item));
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
}
