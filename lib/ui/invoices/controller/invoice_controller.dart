import 'dart:async';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:raiser_amc/core/api_services/api_endpoint.dart';
import 'package:raiser_amc/core/api_services/const.dart';
import 'package:raiser_amc/core/network/internet_controller.dart';
import 'package:raiser_amc/core/pagination/controller/pagination_controller.dart';
import 'package:raiser_amc/core/storage/store_user_data.dart';
import 'package:raiser_amc/core/utils/custom_error_dialog.dart';
import 'package:raiser_amc/core/utils/custom_loader.dart';
import 'package:raiser_amc/core/utils/custom_snackbar.dart';
import 'package:raiser_amc/ui/invoices/modal/create_invoice_modal.dart';
import 'package:raiser_amc/ui/invoices/modal/invoice_details_modal.dart'
    as details_modal;
import 'package:raiser_amc/ui/invoices/modal/invoice_list_modal.dart';
import 'package:raiser_amc/ui/invoices/modal/payment_record_modal.dart'
    as payment_modal;
import 'package:raiser_amc/ui/invoices/modal/update_invoice_modal.dart'
    as update_modal;

class InvoiceController extends PaginatedController<Invoices> {
  final GetConnect _api = GetConnect();

  final RxString searchQuery = ''.obs;
  final RxString selectedStatus = 'All'.obs;
  final Rxn<DateTimeRange> selectedDateRange = Rxn<DateTimeRange>();
  final RxString errorMessage = ''.obs;
  final RxBool isCreating = false.obs;
  final RxBool isUpdating = false.obs;
  final RxBool isLoadingDetails = false.obs;
  final RxBool isRecordingPayment = false.obs;
  final RxList<Invoices> unpaidInvoicesDropdownList = <Invoices>[].obs;
  final RxBool isUnpaidInvoicesLoading = false.obs;

  Timer? _searchDebounce;

  String get _statusFilter =>
      (selectedStatus.value == 'All' || selectedStatus.value == 'All Statuses')
          ? ''
          : selectedStatus.value;

  String _formatIsoDateOnly(DateTime? dt) {
    if (dt == null) return '';
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      loadInitial();
    });
  }

  @override
  void onClose() {
    _searchDebounce?.cancel();
    super.onClose();
  }

  void onSearchChanged(String value) {
    searchQuery.value = value;
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 450), () {
      loadInitial();
    });
  }

  void applyFilters({
    required String status,
    DateTimeRange? dateRange,
  }) {
    selectedStatus.value = status;
    selectedDateRange.value = dateRange;
    loadInitial();
  }

  void resetFilters() {
    selectedStatus.value = 'All';
    selectedDateRange.value = null;
    loadInitial();
  }

  @override
  Future<void> refreshList() async {
    if (isRefreshing.value) return;
    isRefreshing.value = true;
    try {
      final int pagesToReload = currentPage.value < 1 ? 1 : currentPage.value;
      final List<Invoices> reloaded = [];
      for (int p = 1; p <= pagesToReload; p++) {
        final pageItems = await fetchInvoices(p);
        reloaded.addAll(pageItems);
      }
      if (reloaded.isNotEmpty || errorMessage.value.isEmpty) {
        items.assignAll(reloaded);
      }
    } finally {
      isRefreshing.value = false;
    }
  }

  @override
  Future<List<Invoices>> fetchItems(int page) => fetchInvoices(page);

  Future<List<Invoices>> fetchInvoices(int page) async {
    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();

    if (!hasInternet) {
      if (!(Get.isDialogOpen ?? false)) {
        showCustomErrorDialog(
          title: 'No Internet',
          message: 'Please check your internet connection.',
          isSuccess: false,
          buttonText: 'Retry',
          onTap: () => loadInitial(),
        );
      }
      return [];
    }

    final bool showBlockingLoader = page == 1 && !isRefreshing.value;

    try {
      errorMessage.value = '';
      if (showBlockingLoader) {
        CustomLoader.show(icon: Icons.receipt_long_outlined);
      }

      final String? token = await SaveDataLocal.getToken();
      if (token == null || token.isEmpty) {
        if (showBlockingLoader) CustomLoader.hide();
        errorMessage.value = 'Authentication token not found.';
        AppSnackbar.show(
          title: 'Session Error',
          message: errorMessage.value,
          isSuccess: false,
        );
        return [];
      }

      final String companyId = await SaveDataLocal.getCompanyId() ?? '';

      final Uri uri = Uri.parse(ApiEndpoint.invoiceList).replace(
        queryParameters: {
          'page': page.toString(),
          'limit': '10',
          'search': searchQuery.value.trim(),
          'status': _statusFilter,
          'companyId': companyId,
          'startDate': _formatIsoDateOnly(selectedDateRange.value?.start),
          'endDate': _formatIsoDateOnly(selectedDateRange.value?.end),
        },
      );

      final response = await _api.get(
        uri.toString(),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (showBlockingLoader) CustomLoader.hide();

      log('INVOICE LIST URL: $uri');
      log('INVOICE LIST STATUS: ${response.statusCode}');
      log('INVOICE LIST RESPONSE: ${response.body}');

      if (response.body is! Map) {
        errorMessage.value = 'Invalid server response. Please try again.';
        AppSnackbar.show(
          title: 'Error',
          message: errorMessage.value,
          isSuccess: false,
        );
        return [];
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );

      final result = InvoiceListModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;

      final bool statusSuccess =
          result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        invoiceListModal = result;
        totalPages.value = result.data?.pagination?.totalPages ?? 1;
        totalItems.value = result.data?.pagination?.total ?? 0;
        return result.data?.invoices ?? [];
      } else {
        errorMessage.value =
            result.message ??
            responseData['message']?.toString() ??
            'Unable to fetch invoices.';
        AppSnackbar.show(
          title: 'Invoices Error',
          message: errorMessage.value,
          isSuccess: false,
        );
        return [];
      }
    } catch (e, stackTrace) {
      log('INVOICE LIST ERROR: $e');
      log('INVOICE LIST STACKTRACE: $stackTrace');
      if (showBlockingLoader) CustomLoader.hide();
      errorMessage.value = 'Something went wrong. Please try again.';
      AppSnackbar.show(
        title: 'Error',
        message: errorMessage.value,
        isSuccess: false,
      );
      return [];
    } finally {
      if (showBlockingLoader) CustomLoader.hide();
    }
  }

  Future<bool> createInvoice({
    required String invoiceNumber,
    required String invoiceType,
    required String clientId,
    int? amcId,
    required String status,
    required DateTime issueDate,
    required DateTime dueDate,
    required List<Map<String, dynamic>> items,
    List<Map<String, dynamic>> paymentSchedule = const [],
    required num subtotal,
    required num discount,
    required num taxRate,
    required num taxAmount,
    required num amount,
    num paidAmount = 0,
    String? paymentMethod,
    DateTime? paymentDate,
    String notes = '',
    String terms = '',
  }) async {
    if (isCreating.value) return false;

    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();

    if (!hasInternet) {
      if (!(Get.isDialogOpen ?? false)) {
        showCustomErrorDialog(
          title: 'No Internet',
          message: 'Please check your internet connection.',
          isSuccess: false,
          buttonText: 'Retry',
          onTap: () => createInvoice(
            invoiceNumber: invoiceNumber,
            invoiceType: invoiceType,
            clientId: clientId,
            amcId: amcId,
            status: status,
            issueDate: issueDate,
            dueDate: dueDate,
            items: items,
            paymentSchedule: paymentSchedule,
            subtotal: subtotal,
            discount: discount,
            taxRate: taxRate,
            taxAmount: taxAmount,
            amount: amount,
            paidAmount: paidAmount,
            paymentMethod: paymentMethod,
            paymentDate: paymentDate,
            notes: notes,
            terms: terms,
          ),
        );
      }
      return false;
    }

    try {
      isCreating.value = true;
      CustomLoader.show(icon: Icons.receipt_long_outlined);

      final String? token = await SaveDataLocal.getToken();
      if (token == null || token.isEmpty) {
        CustomLoader.hide();
        AppSnackbar.show(
          title: 'Session Error',
          message: 'Authentication token not found.',
          isSuccess: false,
        );
        return false;
      }

      final Map<String, dynamic> body = {
        'invoiceNumber': invoiceNumber.trim(),
        'invoiceType': invoiceType,
        'clientId': clientId,
        if (amcId != null && amcId > 0) 'amcId': amcId,
        'status': status,
        'issueDate': issueDate.toUtc().toIso8601String(),
        'dueDate': dueDate.toUtc().toIso8601String(),
        'items': items,
        'paymentSchedule': paymentSchedule,
        'subtotal': subtotal,
        'discount': discount,
        'taxRate': taxRate,
        'taxAmount': taxAmount,
        'amount': amount,
        'totalAmount': amount,
        'paidAmount': paidAmount,
        if (paymentMethod != null && paymentMethod.trim().isNotEmpty)
          'paymentMethod': paymentMethod.trim(),
        if (paymentDate != null)
          'paymentDate': paymentDate.toUtc().toIso8601String(),
        'notes': notes.trim(),
        'terms': terms.trim(),
      };

      final response = await _api.post(
        ApiEndpoint.createInvoice,
        body,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('CREATE INVOICE URL: ${ApiEndpoint.createInvoice}');
      log('CREATE INVOICE REQUEST: $body');
      log('CREATE INVOICE STATUS: ${response.statusCode}');
      log('CREATE INVOICE RESPONSE: ${response.body}');

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'Create Invoice Failed',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return false;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );

      final result = CreateInvoiceModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          result.statusCode == null ||
          result.statusCode == 200 ||
          result.statusCode == 201;

      final bool statusSuccess =
          result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        createInvoiceModal = result;
        Get.back();
        AppSnackbar.show(
          title: 'Invoice Created',
          message: result.message ?? 'Invoice created successfully.',
          isSuccess: true,
        );
        await refreshList();
        return true;
      } else {
        AppSnackbar.show(
          title: 'Create Invoice Failed',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to create invoice. Please try again.',
          isSuccess: false,
        );
        return false;
      }
    } catch (e, stackTrace) {
      log('CREATE INVOICE ERROR: $e');
      log('CREATE INVOICE STACKTRACE: $stackTrace');
      CustomLoader.hide();
      AppSnackbar.show(
        title: 'Error',
        message: 'Something went wrong. Please try again.',
        isSuccess: false,
      );
      return false;
    } finally {
      isCreating.value = false;
      CustomLoader.hide();
    }
  }

  Future<details_modal.Data?> fetchInvoiceDetails(int invoiceId) async {
    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();

    if (!hasInternet) {
      if (!(Get.isDialogOpen ?? false)) {
        showCustomErrorDialog(
          title: 'No Internet',
          message: 'Please check your internet connection.',
          isSuccess: false,
          buttonText: 'Retry',
          onTap: () => fetchInvoiceDetails(invoiceId),
        );
      }
      return null;
    }

    try {
      isLoadingDetails.value = true;
      CustomLoader.show(icon: Icons.receipt_long_outlined);

      final String? token = await SaveDataLocal.getToken();
      if (token == null || token.isEmpty) {
        CustomLoader.hide();
        AppSnackbar.show(
          title: 'Session Error',
          message: 'Authentication token not found.',
          isSuccess: false,
        );
        return null;
      }

      final String url = '${ApiEndpoint.invoiceDetails}/$invoiceId';
      final response = await _api.get(
        url,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('INVOICE DETAILS URL: $url');
      log('INVOICE DETAILS STATUS: ${response.statusCode}');
      log('INVOICE DETAILS RESPONSE: ${response.body}');

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'Error',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return null;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );

      final result = details_modal.InvoiceDetailsModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;

      final bool statusSuccess =
          result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess && result.data != null) {
        invoiceDetailsModal = result;
        return result.data;
      } else {
        AppSnackbar.show(
          title: 'Invoice Details Error',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to fetch invoice details.',
          isSuccess: false,
        );
        return null;
      }
    } catch (e, stackTrace) {
      log('INVOICE DETAILS ERROR: $e');
      log('INVOICE DETAILS STACKTRACE: $stackTrace');
      CustomLoader.hide();
      AppSnackbar.show(
        title: 'Error',
        message: 'Something went wrong. Please try again.',
        isSuccess: false,
      );
      return null;
    } finally {
      isLoadingDetails.value = false;
      CustomLoader.hide();
    }
  }

  Future<bool> updateInvoice({
    required int invoiceId,
    required String invoiceNumber,
    required String invoiceType,
    required String clientId,
    int? amcId,
    required String status,
    required DateTime issueDate,
    required DateTime dueDate,
    required List<Map<String, dynamic>> items,
    List<Map<String, dynamic>> paymentSchedule = const [],
    required num subtotal,
    required num discount,
    required num taxRate,
    required num taxAmount,
    required num amount,
    num paidAmount = 0,
    String? paymentMethod,
    DateTime? paymentDate,
    String notes = '',
    String terms = '',
  }) async {
    if (isUpdating.value) return false;

    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();

    if (!hasInternet) {
      if (!(Get.isDialogOpen ?? false)) {
        showCustomErrorDialog(
          title: 'No Internet',
          message: 'Please check your internet connection.',
          isSuccess: false,
          buttonText: 'Retry',
          onTap: () => updateInvoice(
            invoiceId: invoiceId,
            invoiceNumber: invoiceNumber,
            invoiceType: invoiceType,
            clientId: clientId,
            amcId: amcId,
            status: status,
            issueDate: issueDate,
            dueDate: dueDate,
            items: items,
            paymentSchedule: paymentSchedule,
            subtotal: subtotal,
            discount: discount,
            taxRate: taxRate,
            taxAmount: taxAmount,
            amount: amount,
            paidAmount: paidAmount,
            paymentMethod: paymentMethod,
            paymentDate: paymentDate,
            notes: notes,
            terms: terms,
          ),
        );
      }
      return false;
    }

    try {
      isUpdating.value = true;
      CustomLoader.show(icon: Icons.receipt_long_outlined);

      final String? token = await SaveDataLocal.getToken();
      if (token == null || token.isEmpty) {
        CustomLoader.hide();
        AppSnackbar.show(
          title: 'Session Error',
          message: 'Authentication token not found.',
          isSuccess: false,
        );
        return false;
      }

      final Map<String, dynamic> body = {
        'invoiceNumber': invoiceNumber.trim(),
        'invoiceType': invoiceType,
        'clientId': clientId,
        'amcId': (amcId != null && amcId > 0) ? amcId : null,
        'status': status,
        'issueDate': issueDate.toUtc().toIso8601String(),
        'dueDate': dueDate.toUtc().toIso8601String(),
        'items': items,
        'paymentSchedule': paymentSchedule,
        'subtotal': subtotal,
        'discount': discount,
        'taxRate': taxRate,
        'taxAmount': taxAmount,
        'amount': amount,
        'totalAmount': amount,
        'paidAmount': paidAmount,
        if (paymentMethod != null && paymentMethod.trim().isNotEmpty)
          'paymentMethod': paymentMethod.trim(),
        if (paymentDate != null)
          'paymentDate': paymentDate.toUtc().toIso8601String(),
        'notes': notes.trim(),
        'terms': terms.trim(),
      };

      final String url = '${ApiEndpoint.updateInvoice}/$invoiceId';
      final response = await _api.put(
        url,
        body,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('UPDATE INVOICE URL: $url');
      log('UPDATE INVOICE REQUEST: $body');
      log('UPDATE INVOICE STATUS: ${response.statusCode}');
      log('UPDATE INVOICE RESPONSE: ${response.body}');

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'Update Invoice Failed',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return false;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );

      final result = update_modal.UpdateInvoiceModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          result.statusCode == null ||
          result.statusCode == 200 ||
          result.statusCode == 201;

      final bool statusSuccess =
          result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        updateInvoiceModal = result;
        Get.back();
        AppSnackbar.show(
          title: 'Invoice Updated',
          message: result.message ?? 'Invoice updated successfully.',
          isSuccess: true,
        );
        await refreshList();
        return true;
      } else {
        AppSnackbar.show(
          title: 'Update Invoice Failed',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to update invoice. Please try again.',
          isSuccess: false,
        );
        return false;
      }
    } catch (e, stackTrace) {
      log('UPDATE INVOICE ERROR: $e');
      log('UPDATE INVOICE STACKTRACE: $stackTrace');
      CustomLoader.hide();
      AppSnackbar.show(
        title: 'Error',
        message: 'Something went wrong. Please try again.',
        isSuccess: false,
      );
      return false;
    } finally {
      isUpdating.value = false;
      CustomLoader.hide();
    }
  }

  Future<bool> recordPayment({
    required int invoiceId,
    required String receiptNumber,
    required num amount,
    required String paymentDate,
    required String paymentMethod,
    String? transactionReference,
    String notes = '',
  }) async {
    if (isRecordingPayment.value) return false;

    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();

    if (!hasInternet) {
      if (!(Get.isDialogOpen ?? false)) {
        showCustomErrorDialog(
          title: 'No Internet',
          message: 'Please check your internet connection.',
          isSuccess: false,
          buttonText: 'Retry',
          onTap: () => recordPayment(
            invoiceId: invoiceId,
            receiptNumber: receiptNumber,
            amount: amount,
            paymentDate: paymentDate,
            paymentMethod: paymentMethod,
            transactionReference: transactionReference,
            notes: notes,
          ),
        );
      }
      return false;
    }

    try {
      isRecordingPayment.value = true;
      CustomLoader.show(icon: Icons.payments_outlined);

      final String? token = await SaveDataLocal.getToken();
      if (token == null || token.isEmpty) {
        CustomLoader.hide();
        AppSnackbar.show(
          title: 'Session Error',
          message: 'Authentication token not found.',
          isSuccess: false,
        );
        return false;
      }

      final String trimmedRef = (transactionReference ?? '').trim();
      final Map<String, dynamic> body = {
        if (receiptNumber.trim().isNotEmpty)
          'receiptNumber': receiptNumber.trim(),
        'invoiceId': invoiceId,
        'amount': amount,
        'paymentDate': paymentDate,
        'paymentMethod': paymentMethod,
        'transactionReference': trimmedRef.isEmpty ? null : trimmedRef,
        'notes': notes.trim(),
      };

      final response = await _api.post(
        ApiEndpoint.recordPayment,
        body,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('RECORD PAYMENT URL: ${ApiEndpoint.recordPayment}');
      log('RECORD PAYMENT REQUEST: $body');
      log('RECORD PAYMENT STATUS: ${response.statusCode}');
      log('RECORD PAYMENT RESPONSE: ${response.body}');

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'Payment Failed',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return false;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );

      final result = payment_modal.PaymentRecordModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          result.statusCode == null ||
          result.statusCode == 200 ||
          result.statusCode == 201;

      final bool statusSuccess =
          result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        paymentRecordModal = result;
        Get.back();
        AppSnackbar.show(
          title: 'Payment Recorded',
          message: result.message ?? 'Payment recorded successfully.',
          isSuccess: true,
        );
        await refreshList();
        return true;
      } else {
        AppSnackbar.show(
          title: 'Payment Failed',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to record payment. Please try again.',
          isSuccess: false,
        );
        return false;
      }
    } catch (e, stackTrace) {
      log('RECORD PAYMENT ERROR: $e');
      log('RECORD PAYMENT STACKTRACE: $stackTrace');
      CustomLoader.hide();
      AppSnackbar.show(
        title: 'Error',
        message: 'Something went wrong. Please try again.',
        isSuccess: false,
      );
      return false;
    } finally {
      isRecordingPayment.value = false;
      CustomLoader.hide();
    }
  }

  Future<void> fetchUnpaidInvoicesForDropdown() async {
    if (isUnpaidInvoicesLoading.value) return;
    try {
      isUnpaidInvoicesLoading.value = true;
      final String? token = await SaveDataLocal.getToken();
      if (token == null || token.isEmpty) return;

      final String companyId = await SaveDataLocal.getCompanyId() ?? '';
      final Uri uri = Uri.parse(ApiEndpoint.invoiceList).replace(
        queryParameters: {
          'page': '1',
          'limit': '100',
          'search': '',
          'status': '',
          'companyId': companyId,
          'startDate': '',
          'endDate': '',
        },
      );

      final response = await _api.get(
        uri.toString(),
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.body is Map) {
        final Map<String, dynamic> responseData = Map<String, dynamic>.from(
          response.body,
        );
        final result = InvoiceListModal.fromJson(responseData);
        final bool httpSuccess =
            response.statusCode != null &&
            response.statusCode! >= 200 &&
            response.statusCode! < 300;
        if (httpSuccess && result.status?.toLowerCase() == 'success') {
          final allInvoices = result.data?.invoices ?? <Invoices>[];
          final filtered = allInvoices.where((inv) {
            final st = (inv.status ?? '').trim().toLowerCase();
            return st != 'paid' && st != 'cancelled';
          }).toList();
          unpaidInvoicesDropdownList.assignAll(filtered);
        }
      }
    } catch (e) {
      log('UNPAID INVOICES DROPDOWN ERROR: $e');
    } finally {
      isUnpaidInvoicesLoading.value = false;
    }
  }
}
