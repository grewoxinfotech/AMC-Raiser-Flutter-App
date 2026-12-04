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
import 'package:raiser_amc/ui/invoices/controller/invoice_controller.dart';
import 'package:raiser_amc/ui/quotations/modal/converted_invoice_modal.dart'
    as converted_invoice;
import 'package:raiser_amc/ui/quotations/modal/create_quotation_modal.dart'
    as create_quotation;
import 'package:raiser_amc/ui/quotations/modal/delete_quotations_modal.dart';
import 'package:raiser_amc/ui/quotations/modal/quotation_details_modal.dart'
    as details_modal;
import 'package:raiser_amc/ui/quotations/modal/quotation_list_modal.dart';
import 'package:raiser_amc/ui/quotations/modal/unconverted_invoice_modal.dart'
    as unconverted_invoice;
import 'package:raiser_amc/ui/quotations/modal/update_quotation_modal.dart'
    as update_quotation;

class QuotationsController extends PaginatedController<Quotations> {
  final GetConnect _api = GetConnect();

  final RxString searchQuery = ''.obs;
  final RxString selectedStatus = 'All Status'.obs;
  final Rxn<DateTimeRange> selectedDateRange = Rxn<DateTimeRange>();
  final RxString errorMessage = ''.obs;
  final RxBool isCreating = false.obs;
  final RxBool isUpdating = false.obs;
  final RxBool isLoadingDetails = false.obs;
  final RxBool isConverting = false.obs;
  final RxBool isUnconverting = false.obs;
  final RxBool isDeleting = false.obs;

  Timer? _searchDebounce;

  String get _statusFilter =>
      (selectedStatus.value == 'All' || selectedStatus.value == 'All Status')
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
    selectedStatus.value = 'All Status';
    selectedDateRange.value = null;
    searchQuery.value = '';
    loadInitial();
  }

  @override
  Future<void> refreshList() async {
    if (isRefreshing.value) return;
    isRefreshing.value = true;
    try {
      final int pagesToReload = currentPage.value < 1 ? 1 : currentPage.value;
      final List<Quotations> reloaded = [];
      for (int p = 1; p <= pagesToReload; p++) {
        final pageItems = await fetchQuotations(p);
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
  Future<List<Quotations>> fetchItems(int page) => fetchQuotations(page);

  Future<List<Quotations>> fetchQuotations(int page) async {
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
        CustomLoader.show(icon: Icons.request_quote_outlined);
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

      final Uri uri = Uri.parse(ApiEndpoint.quotationsList).replace(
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

      log('QUOTATIONS LIST URL: $uri');
      log('QUOTATIONS LIST STATUS: ${response.statusCode}');
      log('QUOTATIONS LIST RESPONSE: ${response.body}');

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

      final result = QuotationListModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;

      final bool statusSuccess =
          result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        quotationListModal = result;
        totalPages.value = result.data?.pagination?.totalPages ?? 1;
        totalItems.value = result.data?.pagination?.total ?? 0;
        return result.data?.quotations ?? [];
      } else {
        errorMessage.value =
            result.message ??
            responseData['message']?.toString() ??
            'Unable to fetch quotations.';
        AppSnackbar.show(
          title: 'Quotations Error',
          message: errorMessage.value,
          isSuccess: false,
        );
        return [];
      }
    } catch (e, stackTrace) {
      log('QUOTATIONS LIST ERROR: $e');
      log('QUOTATIONS LIST STACKTRACE: $stackTrace');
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

  Future<bool> createQuotation({
    required String quotationType,
    required String quotationNumber,
    int? clientId,
    required String customerName,
    String customerPhone = '',
    String customerEmail = '',
    String customerAddress = '',
    String customerState = '',
    String customerGstNumber = '',
    required List<Map<String, dynamic>> items,
    required num subtotal,
    required num discount,
    required num taxRate,
    required num taxAmount,
    required num amount,
    required String issueDate,
    required String validUntil,
    required String status,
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
          onTap: () => createQuotation(
            quotationType: quotationType,
            quotationNumber: quotationNumber,
            clientId: clientId,
            customerName: customerName,
            customerPhone: customerPhone,
            customerEmail: customerEmail,
            customerAddress: customerAddress,
            customerState: customerState,
            customerGstNumber: customerGstNumber,
            items: items,
            subtotal: subtotal,
            discount: discount,
            taxRate: taxRate,
            taxAmount: taxAmount,
            amount: amount,
            issueDate: issueDate,
            validUntil: validUntil,
            status: status,
            notes: notes,
            terms: terms,
          ),
        );
      }
      return false;
    }

    try {
      isCreating.value = true;
      CustomLoader.show(icon: Icons.request_quote_outlined);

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
        'quotationType': quotationType,
        'quotationNumber': quotationNumber.trim(),
        'clientId': clientId,
        'customerName': customerName.trim(),
        'customerPhone': customerPhone.trim(),
        'customerEmail': customerEmail.trim(),
        'customerAddress': customerAddress.trim(),
        'customerState': customerState.trim(),
        'customerGstNumber': customerGstNumber.trim(),
        'items': items,
        'subtotal': subtotal,
        'discount': discount,
        'taxRate': taxRate,
        'taxAmount': taxAmount,
        'amount': amount,
        'totalAmount': amount,
        'issueDate': issueDate,
        'validUntil': validUntil,
        'status': status,
        'notes': notes.trim(),
        'terms': terms.trim(),
      };

      final response = await _api.post(
        ApiEndpoint.createQuotations,
        body,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('CREATE QUOTATION URL: ${ApiEndpoint.createQuotations}');
      log('CREATE QUOTATION REQUEST: $body');
      log('CREATE QUOTATION STATUS: ${response.statusCode}');
      log('CREATE QUOTATION RESPONSE: ${response.body}');

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'Create Quotation Failed',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return false;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );

      final result =
          create_quotation.CreateQuotationModal.fromJson(responseData);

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
        createQuotationModal = result;
        Get.back();
        AppSnackbar.show(
          title: 'Quotation Created',
          message: result.message ?? 'Quotation created successfully.',
          isSuccess: true,
        );
        await refreshList();
        return true;
      } else {
        AppSnackbar.show(
          title: 'Create Quotation Failed',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to create quotation. Please try again.',
          isSuccess: false,
        );
        return false;
      }
    } catch (e, stackTrace) {
      log('CREATE QUOTATION ERROR: $e');
      log('CREATE QUOTATION STACKTRACE: $stackTrace');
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

  Future<details_modal.Data?> fetchQuotationDetails(int quotationId) async {
    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();

    if (!hasInternet) {
      if (!(Get.isDialogOpen ?? false)) {
        showCustomErrorDialog(
          title: 'No Internet',
          message: 'Please check your internet connection.',
          isSuccess: false,
          buttonText: 'Retry',
          onTap: () => fetchQuotationDetails(quotationId),
        );
      }
      return null;
    }

    try {
      isLoadingDetails.value = true;
      CustomLoader.show(icon: Icons.request_quote_outlined);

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

      final String url = '${ApiEndpoint.quotationsDetails}/$quotationId';
      final response = await _api.get(
        url,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('QUOTATION DETAILS URL: $url');
      log('QUOTATION DETAILS STATUS: ${response.statusCode}');
      log('QUOTATION DETAILS RESPONSE: ${response.body}');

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

      final result = details_modal.QuotationDetailsModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;

      final bool statusSuccess =
          result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess && result.data != null) {
        quotationDetailsModal = result;
        return result.data;
      } else {
        AppSnackbar.show(
          title: 'Quotation Details Error',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to fetch quotation details.',
          isSuccess: false,
        );
        return null;
      }
    } catch (e, stackTrace) {
      log('QUOTATION DETAILS ERROR: $e');
      log('QUOTATION DETAILS STACKTRACE: $stackTrace');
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

  Future<bool> updateQuotation({
    required int quotationId,
    required String quotationType,
    required String quotationNumber,
    int? clientId,
    required String customerName,
    String customerPhone = '',
    String customerEmail = '',
    String customerAddress = '',
    String customerState = '',
    String customerGstNumber = '',
    required List<Map<String, dynamic>> items,
    required num subtotal,
    required num discount,
    required num taxRate,
    required num taxAmount,
    required num amount,
    required String issueDate,
    required String validUntil,
    required String status,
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
          onTap: () => updateQuotation(
            quotationId: quotationId,
            quotationType: quotationType,
            quotationNumber: quotationNumber,
            clientId: clientId,
            customerName: customerName,
            customerPhone: customerPhone,
            customerEmail: customerEmail,
            customerAddress: customerAddress,
            customerState: customerState,
            customerGstNumber: customerGstNumber,
            items: items,
            subtotal: subtotal,
            discount: discount,
            taxRate: taxRate,
            taxAmount: taxAmount,
            amount: amount,
            issueDate: issueDate,
            validUntil: validUntil,
            status: status,
            notes: notes,
            terms: terms,
          ),
        );
      }
      return false;
    }

    try {
      isUpdating.value = true;
      CustomLoader.show(icon: Icons.request_quote_outlined);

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
        'quotationType': quotationType,
        'quotationNumber': quotationNumber.trim(),
        'clientId': clientId,
        'customerName': customerName.trim(),
        'customerPhone': customerPhone.trim(),
        'customerEmail': customerEmail.trim(),
        'customerAddress': customerAddress.trim(),
        'customerState': customerState.trim(),
        'customerGstNumber': customerGstNumber.trim(),
        'items': items,
        'subtotal': subtotal,
        'discount': discount,
        'taxRate': taxRate,
        'taxAmount': taxAmount,
        'amount': amount,
        'totalAmount': amount,
        'issueDate': issueDate,
        'validUntil': validUntil,
        'status': status,
        'notes': notes.trim(),
        'terms': terms.trim(),
      };

      final String url = '${ApiEndpoint.UpdateQuotations}/$quotationId';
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

      log('UPDATE QUOTATION URL: $url');
      log('UPDATE QUOTATION REQUEST: $body');
      log('UPDATE QUOTATION STATUS: ${response.statusCode}');
      log('UPDATE QUOTATION RESPONSE: ${response.body}');

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'Update Quotation Failed',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return false;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );

      final result =
          update_quotation.UpdateQuotationModal.fromJson(responseData);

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
        updateQuotationModal = result;
        Get.back();
        AppSnackbar.show(
          title: 'Quotation Updated',
          message: result.message ?? 'Quotation updated successfully.',
          isSuccess: true,
        );
        await refreshList();
        return true;
      } else {
        AppSnackbar.show(
          title: 'Update Quotation Failed',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to update quotation. Please try again.',
          isSuccess: false,
        );
        return false;
      }
    } catch (e, stackTrace) {
      log('UPDATE QUOTATION ERROR: $e');
      log('UPDATE QUOTATION STACKTRACE: $stackTrace');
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

  Future<bool> convertQuotationToInvoice(int quotationId) async {
    if (isConverting.value) return false;

    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();

    if (!hasInternet) {
      if (!(Get.isDialogOpen ?? false)) {
        showCustomErrorDialog(
          title: 'No Internet',
          message: 'Please check your internet connection.',
          isSuccess: false,
          buttonText: 'Retry',
          onTap: () => convertQuotationToInvoice(quotationId),
        );
      }
      return false;
    }

    try {
      isConverting.value = true;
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

      final String url = '${ApiEndpoint.convertedInvoice}/$quotationId/convert';
      final response = await _api.post(
        url,
        {},
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('CONVERT QUOTATION URL: $url');
      log('CONVERT QUOTATION STATUS: ${response.statusCode}');
      log('CONVERT QUOTATION RESPONSE: ${response.body}');

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'Conversion Failed',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return false;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );

      final result =
          converted_invoice.ConvertedInvoiceModal.fromJson(responseData);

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
        convertedInvoiceModal = result;
        AppSnackbar.show(
          title: 'Converted to Invoice',
          message:
              result.message ?? 'Quotation converted to invoice successfully.',
          isSuccess: true,
        );
        await refreshList();
        if (Get.isRegistered<InvoiceController>()) {
          Get.find<InvoiceController>().refreshList();
        }
        return true;
      } else {
        AppSnackbar.show(
          title: 'Conversion Failed',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to convert quotation to invoice.',
          isSuccess: false,
        );
        return false;
      }
    } catch (e, stackTrace) {
      log('CONVERT QUOTATION ERROR: $e');
      log('CONVERT QUOTATION STACKTRACE: $stackTrace');
      CustomLoader.hide();
      AppSnackbar.show(
        title: 'Error',
        message: 'Something went wrong. Please try again.',
        isSuccess: false,
      );
      return false;
    } finally {
      isConverting.value = false;
      CustomLoader.hide();
    }
  }

  Future<bool> unconvertQuotation(int quotationId) async {
    if (isUnconverting.value) return false;

    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();

    if (!hasInternet) {
      if (!(Get.isDialogOpen ?? false)) {
        showCustomErrorDialog(
          title: 'No Internet',
          message: 'Please check your internet connection.',
          isSuccess: false,
          buttonText: 'Retry',
          onTap: () => unconvertQuotation(quotationId),
        );
      }
      return false;
    }

    try {
      isUnconverting.value = true;
      CustomLoader.show(icon: Icons.history_rounded);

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

      final String url =
          '${ApiEndpoint.unConvertedInvoice}/$quotationId/unconvert';
      final response = await _api.post(
        url,
        {},
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('UNCONVERT QUOTATION URL: $url');
      log('UNCONVERT QUOTATION STATUS: ${response.statusCode}');
      log('UNCONVERT QUOTATION RESPONSE: ${response.body}');

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'Unconvert Failed',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return false;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );

      final result =
          unconverted_invoice.UnConvertedInvoiceModal.fromJson(responseData);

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
        unConvertedInvoiceModal = result;
        AppSnackbar.show(
          title: 'Quotation Reverted',
          message: result.message ?? 'Quotation reverted successfully.',
          isSuccess: true,
        );
        await refreshList();
        if (Get.isRegistered<InvoiceController>()) {
          Get.find<InvoiceController>().refreshList();
        }
        return true;
      } else {
        AppSnackbar.show(
          title: 'Unconvert Failed',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to revert quotation.',
          isSuccess: false,
        );
        return false;
      }
    } catch (e, stackTrace) {
      log('UNCONVERT QUOTATION ERROR: $e');
      log('UNCONVERT QUOTATION STACKTRACE: $stackTrace');
      CustomLoader.hide();
      AppSnackbar.show(
        title: 'Error',
        message: 'Something went wrong. Please try again.',
        isSuccess: false,
      );
      return false;
    } finally {
      isUnconverting.value = false;
      CustomLoader.hide();
    }
  }

  Future<bool> deleteQuotation(int quotationId) async {
    if (isDeleting.value) return false;

    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();

    if (!hasInternet) {
      if (!(Get.isDialogOpen ?? false)) {
        showCustomErrorDialog(
          title: 'No Internet',
          message: 'Please check your internet connection.',
          isSuccess: false,
          buttonText: 'Retry',
          onTap: () => deleteQuotation(quotationId),
        );
      }
      return false;
    }

    try {
      isDeleting.value = true;
      CustomLoader.show(icon: Icons.delete_outline_rounded);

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

      final String url = '${ApiEndpoint.deleteQuotations}/$quotationId';
      final response = await _api.delete(
        url,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('DELETE QUOTATION URL: $url');
      log('DELETE QUOTATION STATUS: ${response.statusCode}');
      log('DELETE QUOTATION RESPONSE: ${response.body}');

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'Delete Failed',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return false;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );

      final result = DeleteQuotationsModal.fromJson(responseData);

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
        deleteQuotationsModal = result;
        AppSnackbar.show(
          title: 'Quotation Deleted',
          message: result.message ?? 'Quotation deleted successfully.',
          isSuccess: true,
        );
        await refreshList();
        return true;
      } else {
        AppSnackbar.show(
          title: 'Delete Failed',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to delete quotation.',
          isSuccess: false,
        );
        return false;
      }
    } catch (e, stackTrace) {
      log('DELETE QUOTATION ERROR: $e');
      log('DELETE QUOTATION STACKTRACE: $stackTrace');
      CustomLoader.hide();
      AppSnackbar.show(
        title: 'Error',
        message: 'Something went wrong. Please try again.',
        isSuccess: false,
      );
      return false;
    } finally {
      isDeleting.value = false;
      CustomLoader.hide();
    }
  }
}
