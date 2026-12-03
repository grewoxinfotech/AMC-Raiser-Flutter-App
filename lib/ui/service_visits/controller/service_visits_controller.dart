import 'dart:async';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:raiser_amc/core/api_services/api_endpoint.dart';
import 'package:raiser_amc/core/api_services/const.dart';
import 'package:raiser_amc/core/network/internet_controller.dart';
import 'package:raiser_amc/core/pagination/controller/pagination_controller.dart';
import 'package:raiser_amc/core/storage/store_user_data.dart';
import 'package:raiser_amc/core/utils/custom_error_dialog.dart';
import 'package:raiser_amc/core/utils/custom_loader.dart';
import 'package:raiser_amc/core/utils/custom_snackbar.dart';
import 'package:raiser_amc/ui/service_visits/modal/create_service_visits_modal.dart';
import 'package:raiser_amc/ui/service_visits/modal/details_service_visits_modal.dart';
import 'package:raiser_amc/ui/service_visits/modal/service_visits_list_modal.dart';
import 'package:raiser_amc/ui/service_visits/modal/update_service_visits_modal.dart';

class ServiceVisitsController extends PaginatedController<ServiceVisits> {
  final GetConnect _api = GetConnect();

  final RxString searchQuery = ''.obs;
  final RxString selectedStatus = 'All'.obs;
  final RxString selectedType = 'All Types'.obs;
  final Rxn<DateTimeRange> selectedDateRange = Rxn<DateTimeRange>();
  final RxString errorMessage = ''.obs;
  final RxBool isCreating = false.obs;
  final RxBool isUpdating = false.obs;
  final RxBool isCompleting = false.obs;
  final RxBool isStatusUpdating = false.obs;
  final RxBool isDetailsLoading = false.obs;
  final Rxn<DetailsServiceVisitsModal> serviceVisitDetails =
      Rxn<DetailsServiceVisitsModal>();

  Timer? _searchDebounce;

  String get _statusFilter =>
      (selectedStatus.value == 'All' || selectedStatus.value == 'All Statuses')
          ? ''
          : selectedStatus.value;

  String get _typeFilter =>
      selectedType.value == 'All Types' ? '' : selectedType.value;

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
    required String type,
    DateTimeRange? dateRange,
  }) {
    selectedStatus.value = status;
    selectedType.value = type;
    selectedDateRange.value = dateRange;
    loadInitial();
  }

  void resetFilters() {
    selectedStatus.value = 'All';
    selectedType.value = 'All Types';
    selectedDateRange.value = null;
    loadInitial();
  }

  @override
  Future<void> refreshList() async {
    if (isRefreshing.value) return;
    isRefreshing.value = true;
    try {
      final int pagesToReload = currentPage.value < 1 ? 1 : currentPage.value;
      final List<ServiceVisits> reloaded = [];
      for (int p = 1; p <= pagesToReload; p++) {
        final pageItems = await fetchServiceVisits(p);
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
  Future<List<ServiceVisits>> fetchItems(int page) => fetchServiceVisits(page);

  Future<List<ServiceVisits>> fetchServiceVisits(int page) async {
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
        CustomLoader.show(icon: Icons.home_repair_service_outlined);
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

      final Uri uri = Uri.parse(ApiEndpoint.serviceVisitsList).replace(
        queryParameters: {
          'page': page.toString(),
          'limit': '10',
          'search': searchQuery.value.trim(),
          'status': _statusFilter,
          'type': _typeFilter,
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

      log('SERVICE VISITS LIST URL: $uri');
      log('SERVICE VISITS LIST STATUS: ${response.statusCode}');
      log('SERVICE VISITS LIST RESPONSE: ${response.body}');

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

      final result = ServiceVisitsListModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;

      final bool statusSuccess =
          result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        serviceVisitsListModal = result;
        totalPages.value = result.data?.pagination?.totalPages ?? 1;
        totalItems.value = result.data?.pagination?.total ?? 0;
        return result.data?.serviceVisits ?? [];
      } else {
        errorMessage.value =
            result.message ??
            responseData['message']?.toString() ??
            'Unable to fetch service visits.';
        AppSnackbar.show(
          title: 'Service Visits Error',
          message: errorMessage.value,
          isSuccess: false,
        );
        return [];
      }
    } catch (e, stackTrace) {
      log('SERVICE VISITS LIST ERROR: $e');
      log('SERVICE VISITS LIST STACKTRACE: $stackTrace');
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

  Future<void> createServiceVisit({
    required String amcId,
    String? technicianId,
    required DateTime scheduledDate,
    String visitType = 'Routine',
    String priority = 'Medium',
    String status = 'Scheduled',
    String serviceNotes = '',
  }) async {
    if (isCreating.value) return;

    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();

    if (!hasInternet) {
      if (!(Get.isDialogOpen ?? false)) {
        showCustomErrorDialog(
          title: 'No Internet',
          message: 'Please check your internet connection.',
          isSuccess: false,
          buttonText: 'Retry',
          onTap: () => createServiceVisit(
            amcId: amcId,
            technicianId: technicianId,
            scheduledDate: scheduledDate,
            visitType: visitType,
            priority: priority,
            status: status,
            serviceNotes: serviceNotes,
          ),
        );
      }
      return;
    }

    try {
      isCreating.value = true;
      CustomLoader.show(icon: Icons.home_repair_service_outlined);

      final String? token = await SaveDataLocal.getToken();
      if (token == null || token.isEmpty) {
        CustomLoader.hide();
        AppSnackbar.show(
          title: 'Session Error',
          message: 'Authentication token not found.',
          isSuccess: false,
        );
        return;
      }

      final Map<String, dynamic> body = {
        'amcId': amcId,
        if (technicianId != null && technicianId.trim().isNotEmpty)
          'technicianId': technicianId.trim(),
        'scheduledDate': scheduledDate.toUtc().toIso8601String(),
        'visitType': visitType,
        'priority': priority,
        'status': status,
        'serviceNotes': serviceNotes,
      };

      final response = await _api.post(
        ApiEndpoint.createServiceVisits,
        body,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('CREATE SERVICE VISIT URL: ${ApiEndpoint.createServiceVisits}');
      log('CREATE SERVICE VISIT REQUEST: $body');
      log('CREATE SERVICE VISIT STATUS: ${response.statusCode}');
      log('CREATE SERVICE VISIT RESPONSE: ${response.body}');

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'Create Service Visit Failed',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );

      final result = CreateServiceVisitsModal.fromJson(responseData);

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
        createServiceVisitsModal = result;
        Get.back();
        AppSnackbar.show(
          title: 'Service Visit Created',
          message: result.message ?? 'Service visit created successfully.',
          isSuccess: true,
        );
        await refreshList();
      } else {
        AppSnackbar.show(
          title: 'Create Service Visit Failed',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to create service visit. Please try again.',
          isSuccess: false,
        );
      }
    } catch (e, stackTrace) {
      log('CREATE SERVICE VISIT ERROR: $e');
      log('CREATE SERVICE VISIT STACKTRACE: $stackTrace');
      CustomLoader.hide();
      AppSnackbar.show(
        title: 'Error',
        message: 'Something went wrong. Please try again.',
        isSuccess: false,
      );
    } finally {
      CustomLoader.hide();
      isCreating.value = false;
    }
  }

  Future<DetailsServiceVisitsModal?> getServiceVisitDetails({
    required int id,
  }) async {
    if (isDetailsLoading.value) return null;

    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();

    if (!hasInternet) {
      if (!(Get.isDialogOpen ?? false)) {
        showCustomErrorDialog(
          title: 'No Internet',
          message: 'Please check your internet connection.',
          isSuccess: false,
          buttonText: 'Retry',
          onTap: () => getServiceVisitDetails(id: id),
        );
      }
      return null;
    }

    try {
      isDetailsLoading.value = true;
      CustomLoader.show(icon: Icons.home_repair_service_outlined);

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

      final String url = '${ApiEndpoint.detailsServiceVisits}/$id';
      final response = await _api.get(
        url,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('SERVICE VISIT DETAILS URL: $url');
      log('SERVICE VISIT DETAILS STATUS: ${response.statusCode}');
      log('SERVICE VISIT DETAILS RESPONSE: ${response.body}');

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'Details Error',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return null;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );

      final result = DetailsServiceVisitsModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;

      final bool statusSuccess =
          result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        detailsServiceVisitsModal = result;
        serviceVisitDetails.value = result;
        return result;
      } else {
        AppSnackbar.show(
          title: 'Details Error',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to fetch service visit details.',
          isSuccess: false,
        );
        return null;
      }
    } catch (e, stackTrace) {
      log('SERVICE VISIT DETAILS ERROR: $e');
      log('SERVICE VISIT DETAILS STACKTRACE: $stackTrace');
      CustomLoader.hide();
      AppSnackbar.show(
        title: 'Error',
        message: 'Something went wrong. Please try again.',
        isSuccess: false,
      );
      return null;
    } finally {
      CustomLoader.hide();
      isDetailsLoading.value = false;
    }
  }

  String _getImageMimeType(String fileName) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.png')) return 'image/png';
    if (lower.endsWith('.webp')) return 'image/webp';
    if (lower.endsWith('.gif')) return 'image/gif';
    return 'image/jpeg';
  }

  Future<void> _attachMediaToFormData(
    FormData formData,
    List<XFile> photos,
    XFile? signature,
  ) async {
    for (final photo in photos) {
      final bytes = await photo.readAsBytes();
      final fileName = photo.name.isNotEmpty
          ? photo.name
          : photo.path.split(Platform.pathSeparator).last;
      formData.files.add(
        MapEntry(
          'photos',
          MultipartFile(
            bytes,
            filename: fileName,
            contentType: _getImageMimeType(fileName),
          ),
        ),
      );
    }

    if (signature != null) {
      final sigBytes = await signature.readAsBytes();
      final sigName = signature.name.isNotEmpty
          ? signature.name
          : signature.path.split(Platform.pathSeparator).last;
      formData.files.add(
        MapEntry(
          'signature',
          MultipartFile(
            sigBytes,
            filename: sigName,
            contentType: _getImageMimeType(sigName),
          ),
        ),
      );
    }
  }

  Future<void> updateServiceVisit({
    required int id,
    required String amcId,
    String? technicianId,
    required DateTime scheduledDate,
    DateTime? completedDate,
    String visitType = 'Routine',
    String status = 'Scheduled',
    String serviceNotes = '',
    List<XFile> photos = const [],
    XFile? signature,
  }) async {
    if (isUpdating.value) return;

    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();

    if (!hasInternet) {
      if (!(Get.isDialogOpen ?? false)) {
        showCustomErrorDialog(
          title: 'No Internet',
          message: 'Please check your internet connection.',
          isSuccess: false,
          buttonText: 'Retry',
          onTap: () => updateServiceVisit(
            id: id,
            amcId: amcId,
            technicianId: technicianId,
            scheduledDate: scheduledDate,
            completedDate: completedDate,
            visitType: visitType,
            status: status,
            serviceNotes: serviceNotes,
            photos: photos,
            signature: signature,
          ),
        );
      }
      return;
    }

    try {
      isUpdating.value = true;
      CustomLoader.show(icon: Icons.home_repair_service_outlined);

      final String? token = await SaveDataLocal.getToken();
      if (token == null || token.isEmpty) {
        CustomLoader.hide();
        AppSnackbar.show(
          title: 'Session Error',
          message: 'Authentication token not found.',
          isSuccess: false,
        );
        return;
      }

      final FormData formData = FormData({
        'amcId': amcId,
        if (technicianId != null && technicianId.trim().isNotEmpty)
          'technicianId': technicianId.trim(),
        'scheduledDate': scheduledDate.toUtc().toIso8601String(),
        if (completedDate != null)
          'completedDate': completedDate.toUtc().toIso8601String(),
        'visitType': visitType,
        'status': status,
        'serviceNotes': serviceNotes,
      });

      await _attachMediaToFormData(formData, photos, signature);

      final String url = '${ApiEndpoint.updateServiceVisits}/$id';
      log('UPDATE SERVICE VISIT URL: $url');
      log('UPDATE SERVICE VISIT FIELDS: ${formData.fields}');
      log(
        'UPDATE SERVICE VISIT FILES: ${formData.files.map((e) => '${e.key}:${e.value.filename}:${e.value.contentType}').toList()}',
      );
      final response = await _api.put(
        url,
        formData,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('UPDATE SERVICE VISIT STATUS: ${response.statusCode}');
      log('UPDATE SERVICE VISIT RESPONSE: ${response.body}');

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'Update Service Visit Failed',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );

      final result = UpdateServiceVisitsModal.fromJson(responseData);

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
        updateServiceVisitsModal = result;
        Get.back();
        AppSnackbar.show(
          title: 'Service Visit Updated',
          message: result.message ?? 'Service visit updated successfully.',
          isSuccess: true,
        );
        await refreshList();
      } else {
        AppSnackbar.show(
          title: 'Update Service Visit Failed',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to update service visit. Please try again.',
          isSuccess: false,
        );
      }
    } catch (e, stackTrace) {
      log('UPDATE SERVICE VISIT ERROR: $e');
      log('UPDATE SERVICE VISIT STACKTRACE: $stackTrace');
      CustomLoader.hide();
      AppSnackbar.show(
        title: 'Error',
        message: 'Something went wrong. Please try again.',
        isSuccess: false,
      );
    } finally {
      CustomLoader.hide();
      isUpdating.value = false;
    }
  }

  Future<bool> completeServiceVisit({
    required int id,
    required String serviceNotes,
    String status = 'Completed',
    List<XFile> photos = const [],
    XFile? signature,
    bool closeScreenOnSuccess = false,
  }) async {
    if (isCompleting.value) return false;

    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();

    if (!hasInternet) {
      if (!(Get.isDialogOpen ?? false)) {
        showCustomErrorDialog(
          title: 'No Internet',
          message: 'Please check your internet connection.',
          isSuccess: false,
          buttonText: 'Retry',
          onTap: () => completeServiceVisit(
            id: id,
            serviceNotes: serviceNotes,
            status: status,
            photos: photos,
            signature: signature,
            closeScreenOnSuccess: closeScreenOnSuccess,
          ),
        );
      }
      return false;
    }

    try {
      isCompleting.value = true;
      CustomLoader.show(icon: Icons.check_circle_outline_rounded);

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

      final FormData formData = FormData({
        'serviceNotes': serviceNotes.trim(),
        'status': status,
      });

      await _attachMediaToFormData(formData, photos, signature);

      final String url = '${ApiEndpoint.completeServiceVisits}/$id/report';
      log('COMPLETE SERVICE VISIT URL: $url');
      log('COMPLETE SERVICE VISIT FIELDS: ${formData.fields}');
      log(
        'COMPLETE SERVICE VISIT FILES: ${formData.files.map((e) => '${e.key}:${e.value.filename}:${e.value.contentType}').toList()}',
      );

      final response = await _api.post(
        url,
        formData,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('COMPLETE SERVICE VISIT STATUS: ${response.statusCode}');
      log('COMPLETE SERVICE VISIT RESPONSE: ${response.body}');

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'Complete Visit Failed',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return false;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );

      final result = UpdateServiceVisitsModal.fromJson(responseData);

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
        updateServiceVisitsModal = result;
        if (closeScreenOnSuccess) {
          Get.back();
        }
        AppSnackbar.show(
          title: 'Visit Completed',
          message: result.message ?? 'Service report uploaded successfully.',
          isSuccess: true,
        );
        await refreshList();
        return true;
      } else {
        AppSnackbar.show(
          title: 'Complete Visit Failed',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to complete service visit. Please try again.',
          isSuccess: false,
        );
        return false;
      }
    } catch (e, stackTrace) {
      log('COMPLETE SERVICE VISIT ERROR: $e');
      log('COMPLETE SERVICE VISIT STACKTRACE: $stackTrace');
      CustomLoader.hide();
      AppSnackbar.show(
        title: 'Error',
        message: 'Something went wrong. Please try again.',
        isSuccess: false,
      );
      return false;
    } finally {
      CustomLoader.hide();
      isCompleting.value = false;
    }
  }

  Future<bool> updateServiceVisitStatus({
    required int id,
    String status = 'In Progress',
  }) async {
    if (isStatusUpdating.value) return false;

    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();

    if (!hasInternet) {
      if (!(Get.isDialogOpen ?? false)) {
        showCustomErrorDialog(
          title: 'No Internet',
          message: 'Please check your internet connection.',
          isSuccess: false,
          buttonText: 'Retry',
          onTap: () => updateServiceVisitStatus(id: id, status: status),
        );
      }
      return false;
    }

    try {
      isStatusUpdating.value = true;
      CustomLoader.show(icon: Icons.play_circle_outline_rounded);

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

      final Map<String, dynamic> body = {'status': status};
      final String url = '${ApiEndpoint.statusServiceVisits}/$id/status';
      final response = await _api.patch(
        url,
        body,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('STATUS SERVICE VISIT URL: $url');
      log('STATUS SERVICE VISIT REQUEST: $body');
      log('STATUS SERVICE VISIT STATUS: ${response.statusCode}');
      log('STATUS SERVICE VISIT RESPONSE: ${response.body}');

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'Status Update Failed',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return false;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );

      final result = UpdateServiceVisitsModal.fromJson(responseData);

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
        updateServiceVisitsModal = result;
        if (serviceVisitDetails.value?.data != null) {
          serviceVisitDetails.value!.data!.status =
              result.data?.status ?? status;
          serviceVisitDetails.refresh();
        }
        AppSnackbar.show(
          title: 'Status Updated',
          message:
              result.message ?? 'Service visit status updated successfully.',
          isSuccess: true,
        );
        await refreshList();
        return true;
      } else {
        AppSnackbar.show(
          title: 'Status Update Failed',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to update service visit status.',
          isSuccess: false,
        );
        return false;
      }
    } catch (e, stackTrace) {
      log('STATUS SERVICE VISIT ERROR: $e');
      log('STATUS SERVICE VISIT STACKTRACE: $stackTrace');
      CustomLoader.hide();
      AppSnackbar.show(
        title: 'Error',
        message: 'Something went wrong. Please try again.',
        isSuccess: false,
      );
      return false;
    } finally {
      CustomLoader.hide();
      isStatusUpdating.value = false;
    }
  }
}
