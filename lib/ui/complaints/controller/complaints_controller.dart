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
import 'package:raiser_amc/ui/complaints/modal/complaints_list_modal.dart';
import 'package:raiser_amc/ui/complaints/modal/create_complaints_modal.dart';
import 'package:raiser_amc/ui/complaints/modal/delete_complaints_modal.dart';
import 'package:raiser_amc/ui/complaints/modal/details_complaints_modal.dart';
import 'package:raiser_amc/ui/complaints/modal/technician_assigned_modal.dart';
import 'package:raiser_amc/ui/complaints/modal/update_complaints_modal.dart';

class ComplaintsController extends PaginatedController<Complaints> {
  final GetConnect _api = GetConnect();

  final RxString searchQuery = ''.obs;
  final RxString selectedStatus = 'All'.obs;
  final RxString selectedPriority = 'All Priorities'.obs;
  final Rxn<DateTimeRange> selectedDateRange = Rxn<DateTimeRange>();
  final RxString errorMessage = ''.obs;
  final RxBool isCreating = false.obs;
  final RxBool isUpdating = false.obs;
  final RxBool isStatusUpdating = false.obs;
  final RxBool isAssigningTechnician = false.obs;
  final RxBool isDeleting = false.obs;
  final RxBool isDetailsLoading = false.obs;
  final Rxn<DetailsComplaintsModal> complaintDetails =
      Rxn<DetailsComplaintsModal>();

  Timer? _searchDebounce;

  String get _statusFilter =>
      (selectedStatus.value == 'All' || selectedStatus.value == 'All Statuses')
          ? ''
          : selectedStatus.value;

  String get _priorityFilter =>
      selectedPriority.value == 'All Priorities' ? '' : selectedPriority.value;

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
    required String priority,
    DateTimeRange? dateRange,
  }) {
    selectedStatus.value = status;
    selectedPriority.value = priority;
    selectedDateRange.value = dateRange;
    loadInitial();
  }

  void resetFilters() {
    selectedStatus.value = 'All';
    selectedPriority.value = 'All Priorities';
    selectedDateRange.value = null;
    loadInitial();
  }

  @override
  Future<void> refreshList() async {
    if (isRefreshing.value) return;
    isRefreshing.value = true;
    try {
      final int pagesToReload = currentPage.value < 1 ? 1 : currentPage.value;
      final List<Complaints> reloaded = [];
      for (int p = 1; p <= pagesToReload; p++) {
        final pageItems = await fetchComplaints(p);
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
  Future<List<Complaints>> fetchItems(int page) => fetchComplaints(page);

  Future<List<Complaints>> fetchComplaints(int page) async {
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
        CustomLoader.show(icon: Icons.report_problem_outlined);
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

      final Uri uri = Uri.parse(ApiEndpoint.complaintsList).replace(
        queryParameters: {
          'page': page.toString(),
          'limit': '10',
          'search': searchQuery.value.trim(),
          'status': _statusFilter,
          'priority': _priorityFilter,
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

      log('COMPLAINTS LIST URL: $uri');
      log('COMPLAINTS LIST STATUS: ${response.statusCode}');
      log('COMPLAINTS LIST RESPONSE: ${response.body}');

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

      final result = ComplaintsListModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;

      final bool statusSuccess =
          result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        complaintsListModal = result;
        totalPages.value = result.data?.pagination?.totalPages ?? 1;
        totalItems.value = result.data?.pagination?.total ?? 0;
        return result.data?.complaints ?? [];
      } else {
        errorMessage.value =
            result.message ??
            responseData['message']?.toString() ??
            'Unable to fetch complaints.';
        AppSnackbar.show(
          title: 'Complaints Error',
          message: errorMessage.value,
          isSuccess: false,
        );
        return [];
      }
    } catch (e, stackTrace) {
      log('COMPLAINTS LIST ERROR: $e');
      log('COMPLAINTS LIST STACKTRACE: $stackTrace');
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

  Future<bool> createComplaint({
    required int clientId,
    required int amcId,
    required String priority,
    required String issueDescription,
    String status = 'Open',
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
          onTap: () => createComplaint(
            clientId: clientId,
            amcId: amcId,
            priority: priority,
            issueDescription: issueDescription,
            status: status,
          ),
        );
      }
      return false;
    }

    try {
      isCreating.value = true;
      CustomLoader.show(icon: Icons.report_problem_outlined);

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
        'priority': priority,
        'status': status,
        'clientId': clientId,
        'amcId': amcId,
        'issueDescription': issueDescription.trim(),
      };

      final response = await _api.post(
        ApiEndpoint.createComplaints,
        body,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('CREATE COMPLAINT URL: ${ApiEndpoint.createComplaints}');
      log('CREATE COMPLAINT BODY: $body');
      log('CREATE COMPLAINT STATUS: ${response.statusCode}');
      log('CREATE COMPLAINT RESPONSE: ${response.body}');

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'Create Failed',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return false;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );

      final result = CreateComplaintsModal.fromJson(responseData);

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
        createComplaintsModal = result;
        Get.back();
        AppSnackbar.show(
          title: 'Complaint Registered',
          message: result.message ?? 'Complaint created successfully.',
          isSuccess: true,
        );
        await loadInitial();
        return true;
      } else {
        AppSnackbar.show(
          title: 'Create Failed',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to create complaint. Please try again.',
          isSuccess: false,
        );
        return false;
      }
    } catch (e, stackTrace) {
      log('CREATE COMPLAINT ERROR: $e');
      log('CREATE COMPLAINT STACKTRACE: $stackTrace');
      CustomLoader.hide();
      AppSnackbar.show(
        title: 'Error',
        message: 'Something went wrong. Please try again.',
        isSuccess: false,
      );
      return false;
    } finally {
      CustomLoader.hide();
      isCreating.value = false;
    }
  }

  Future<DetailsComplaintsModal?> getComplaintDetails({required int id}) async {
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
          onTap: () => getComplaintDetails(id: id),
        );
      }
      return null;
    }

    try {
      isDetailsLoading.value = true;
      CustomLoader.show(icon: Icons.report_problem_outlined);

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

      final String url = '${ApiEndpoint.detailsComplaints}/$id';
      final response = await _api.get(
        url,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('COMPLAINT DETAILS URL: $url');
      log('COMPLAINT DETAILS STATUS: ${response.statusCode}');
      log('COMPLAINT DETAILS RESPONSE: ${response.body}');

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

      final result = DetailsComplaintsModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;

      final bool statusSuccess =
          result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        detailsComplaintsModal = result;
        complaintDetails.value = result;
        return result;
      } else {
        AppSnackbar.show(
          title: 'Details Error',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to fetch complaint details.',
          isSuccess: false,
        );
        return null;
      }
    } catch (e, stackTrace) {
      log('COMPLAINT DETAILS ERROR: $e');
      log('COMPLAINT DETAILS STACKTRACE: $stackTrace');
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

  Future<bool> updateComplaint({
    required int id,
    required String ticketNumber,
    required int clientId,
    required int amcId,
    required String priority,
    required String status,
    required String issueDescription,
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
          onTap: () => updateComplaint(
            id: id,
            ticketNumber: ticketNumber,
            clientId: clientId,
            amcId: amcId,
            priority: priority,
            status: status,
            issueDescription: issueDescription,
          ),
        );
      }
      return false;
    }

    try {
      isUpdating.value = true;
      CustomLoader.show(icon: Icons.report_problem_outlined);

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

      final String url = '${ApiEndpoint.updateComplaints}/$id';
      final Map<String, dynamic> body = {
        'ticketNumber': ticketNumber.trim(),
        'issueDescription': issueDescription.trim(),
        'priority': priority,
        'status': status,
        'clientId': clientId,
        'amcId': amcId,
      };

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

      log('UPDATE COMPLAINT URL: $url');
      log('UPDATE COMPLAINT BODY: $body');
      log('UPDATE COMPLAINT STATUS: ${response.statusCode}');
      log('UPDATE COMPLAINT RESPONSE: ${response.body}');

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'Update Failed',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return false;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );

      final result = UpdateComplaintsModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;

      final bool statusSuccess =
          result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        updateComplaintsModal = result;
        Get.back();
        AppSnackbar.show(
          title: 'Complaint Updated',
          message: result.message ?? 'Complaint updated successfully.',
          isSuccess: true,
        );
        await loadInitial();
        return true;
      } else {
        AppSnackbar.show(
          title: 'Update Failed',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to update complaint. Please try again.',
          isSuccess: false,
        );
        return false;
      }
    } catch (e, stackTrace) {
      log('UPDATE COMPLAINT ERROR: $e');
      log('UPDATE COMPLAINT STACKTRACE: $stackTrace');
      CustomLoader.hide();
      AppSnackbar.show(
        title: 'Error',
        message: 'Something went wrong. Please try again.',
        isSuccess: false,
      );
      return false;
    } finally {
      CustomLoader.hide();
      isUpdating.value = false;
    }
  }

  Future<void> deleteComplaint({required int id}) async {
    if (isDeleting.value) return;

    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();

    if (!hasInternet) {
      if (!(Get.isDialogOpen ?? false)) {
        showCustomErrorDialog(
          title: 'No Internet',
          message: 'Please check your internet connection.',
          isSuccess: false,
          buttonText: 'Retry',
          onTap: () => deleteComplaint(id: id),
        );
      }
      return;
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
        return;
      }

      final String url = '${ApiEndpoint.deleteComplaints}/$id';
      final response = await _api.delete(
        url,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('DELETE COMPLAINT URL: $url');
      log('DELETE COMPLAINT STATUS: ${response.statusCode}');
      log('DELETE COMPLAINT RESPONSE: ${response.body}');

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'Delete Failed',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );

      final result = DeleteComplaintsModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;

      final bool statusSuccess =
          result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        deleteComplaintsModal = result;
        items.removeWhere((e) => e.id == id);
        if (totalItems.value > 0) {
          totalItems.value -= 1;
        }

        AppSnackbar.show(
          title: 'Complaint Deleted',
          message: result.message ?? 'Complaint deleted successfully.',
          isSuccess: true,
        );
      } else {
        AppSnackbar.show(
          title: 'Delete Failed',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to delete complaint. Please try again.',
          isSuccess: false,
        );
      }
    } catch (e, stackTrace) {
      log('DELETE COMPLAINT ERROR: $e');
      log('DELETE COMPLAINT STACKTRACE: $stackTrace');
      CustomLoader.hide();
      AppSnackbar.show(
        title: 'Error',
        message: 'Something went wrong. Please try again.',
        isSuccess: false,
      );
    } finally {
      CustomLoader.hide();
      isDeleting.value = false;
    }
  }

  Future<bool> updateComplaintStatus({
    required int id,
    required String status,
    String? resolutionNotes,
    int? assignedTechnicianId,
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
          onTap: () => updateComplaintStatus(
            id: id,
            status: status,
            resolutionNotes: resolutionNotes,
            assignedTechnicianId: assignedTechnicianId,
          ),
        );
      }
      return false;
    }

    try {
      isStatusUpdating.value = true;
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

      final String url = '${ApiEndpoint.statusComplaints}/$id/status';
      final Map<String, dynamic> body = {
        'status': status,
        if (resolutionNotes != null)
          'resolutionNotes': resolutionNotes.trim(),
        if (assignedTechnicianId != null)
          'assignedTechnicianId': assignedTechnicianId,
      };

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

      log('STATUS COMPLAINT URL: $url');
      log('STATUS COMPLAINT BODY: $body');
      log('STATUS COMPLAINT STATUS: ${response.statusCode}');
      log('STATUS COMPLAINT RESPONSE: ${response.body}');

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'Update Failed',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return false;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );

      final result = UpdateComplaintsModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;

      final bool statusSuccess =
          result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        updateComplaintsModal = result;
        await refreshList();
        AppSnackbar.show(
          title: 'Complaint Updated',
          message:
              result.message ?? 'Complaint status updated successfully.',
          isSuccess: true,
        );
        return true;
      } else {
        AppSnackbar.show(
          title: 'Update Failed',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to update complaint status. Please try again.',
          isSuccess: false,
        );
        return false;
      }
    } catch (e, stackTrace) {
      log('STATUS COMPLAINT ERROR: $e');
      log('STATUS COMPLAINT STACKTRACE: $stackTrace');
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

  Future<bool> assignComplaintTechnician({
    required int id,
    required int technicianId,
  }) async {
    if (isAssigningTechnician.value) return false;

    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();

    if (!hasInternet) {
      if (!(Get.isDialogOpen ?? false)) {
        showCustomErrorDialog(
          title: 'No Internet',
          message: 'Please check your internet connection.',
          isSuccess: false,
          buttonText: 'Retry',
          onTap: () => assignComplaintTechnician(
            id: id,
            technicianId: technicianId,
          ),
        );
      }
      return false;
    }

    try {
      isAssigningTechnician.value = true;
      CustomLoader.show(icon: Icons.person_add_alt_1_outlined);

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

      final String url = '${ApiEndpoint.technicianAssigned}/$id/assign';
      final Map<String, dynamic> body = {
        'technicianId': technicianId,
      };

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

      log('ASSIGN TECHNICIAN URL: $url');
      log('ASSIGN TECHNICIAN BODY: $body');
      log('ASSIGN TECHNICIAN STATUS: ${response.statusCode}');
      log('ASSIGN TECHNICIAN RESPONSE: ${response.body}');

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'Assign Failed',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return false;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );

      final result = TechnicianAssignedModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;

      final bool statusSuccess =
          result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        technicianAssignedModal = result;
        await refreshList();
        await getComplaintDetails(id: id);
        AppSnackbar.show(
          title: 'Technician Assigned',
          message: result.message ?? 'Technician assigned successfully.',
          isSuccess: true,
        );
        return true;
      } else {
        AppSnackbar.show(
          title: 'Assign Failed',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to assign technician. Please try again.',
          isSuccess: false,
        );
        return false;
      }
    } catch (e, stackTrace) {
      log('ASSIGN TECHNICIAN ERROR: $e');
      log('ASSIGN TECHNICIAN STACKTRACE: $stackTrace');
      CustomLoader.hide();
      AppSnackbar.show(
        title: 'Error',
        message: 'Something went wrong. Please try again.',
        isSuccess: false,
      );
      return false;
    } finally {
      CustomLoader.hide();
      isAssigningTechnician.value = false;
    }
  }
}
