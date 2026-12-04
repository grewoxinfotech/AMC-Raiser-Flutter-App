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
import 'package:raiser_amc/ui/clients/modal/clients_list_modal.dart'
    as client_modal;
import 'package:raiser_amc/ui/equipment/modal/create_equipment_modal.dart';
import 'package:raiser_amc/ui/equipment/modal/delete_equipment_modal.dart';
import 'package:raiser_amc/ui/equipment/modal/equipment_details_modal.dart';
import 'package:raiser_amc/ui/equipment/modal/equipment_list_modal.dart';
import 'package:raiser_amc/ui/equipment/modal/equipment_overview_modal.dart';
import 'package:raiser_amc/ui/equipment/modal/update_equipment_modal.dart';

class EquipmentController extends PaginatedController<Equipments> {
  final GetConnect _api = GetConnect();

  final RxString searchQuery = ''.obs;
  final RxString selectedType = 'All Types'.obs;
  final RxString selectedCategory = 'All Categories'.obs;
  final RxString errorMessage = ''.obs;
  final RxBool isCreating = false.obs;
  final RxBool isDeleting = false.obs;
  final RxBool isDetailsLoading = false.obs;
  final RxBool isUpdating = false.obs;
  final RxBool isOverviewLoading = false.obs;
  final Rxn<EquipmentDetailsModal> equipmentDetails =
      Rxn<EquipmentDetailsModal>();
  final Rxn<EquipmentOverviewModal> equipmentOverview =
      Rxn<EquipmentOverviewModal>();
  final RxList<client_modal.Users> clientDropdownList =
      <client_modal.Users>[].obs;
  final RxList<Equipments> equipmentDropdownList = <Equipments>[].obs;

  Timer? _searchDebounce;

  String get _itemTypeFilter =>
      selectedType.value == 'All Types' ? '' : selectedType.value;

  String get _categoryFilter =>
      selectedCategory.value == 'All Categories' ? '' : selectedCategory.value;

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

  void applyFilters({required String type, required String category}) {
    selectedType.value = type;
    selectedCategory.value = category;
    loadInitial();
  }

  void resetFilters() {
    selectedType.value = 'All Types';
    selectedCategory.value = 'All Categories';
    loadInitial();
  }

  @override
  Future<void> refreshList() async {
    if (isRefreshing.value) return;
    isRefreshing.value = true;
    try {
      final int pagesToReload = currentPage.value < 1 ? 1 : currentPage.value;
      final List<Equipments> reloaded = [];
      for (int p = 1; p <= pagesToReload; p++) {
        final pageItems = await fetchItems(p);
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
  Future<List<Equipments>> fetchItems(int page) async {
    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();

    if (!hasInternet) {
      CustomLoader.hide();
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
        CustomLoader.show(icon: Icons.view_in_ar_outlined);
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

      final Uri uri = Uri.parse(ApiEndpoint.equipmentList).replace(
        queryParameters: {
          'page': page.toString(),
          'limit': '10',
          'search': searchQuery.value.trim(),
          'category': _categoryFilter,
          'itemType': _itemTypeFilter,
          'companyId': '',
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

      log('EQUIPMENT LIST URL: $uri');
      log('EQUIPMENT LIST STATUS: ${response.statusCode}');
      log('EQUIPMENT LIST RESPONSE: ${response.body}');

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

      final result = EquipmentListModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;

      final bool statusSuccess =
          result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        equipmentListModal = result;
        totalPages.value = result.data?.pagination?.totalPages ?? 1;
        totalItems.value = result.data?.pagination?.total ?? 0;
        return result.data?.equipments ?? [];
      } else {
        errorMessage.value =
            result.message ??
            responseData['message']?.toString() ??
            'Unable to fetch equipment list.';
        AppSnackbar.show(
          title: 'Equipment Error',
          message: errorMessage.value,
          isSuccess: false,
        );
        return [];
      }
    } catch (e, stackTrace) {
      log('EQUIPMENT LIST ERROR: $e');
      log('EQUIPMENT LIST STACKTRACE: $stackTrace');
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

  Future<void> fetchClientsForDropdown() async {
    try {
      final String? token = await SaveDataLocal.getToken();
      if (token == null || token.isEmpty) return;

      final String companyId = await SaveDataLocal.getCompanyId() ?? '';

      final Uri uri = Uri.parse('${ApiEndpoint.clients}/list').replace(
        queryParameters: {
          'page': '1',
          'limit': '100',
          'search': '',
          'role': 'Client',
          'status': '',
          'companyId': companyId,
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
        final result = client_modal.ClientsListModal.fromJson(
          Map<String, dynamic>.from(response.body),
        );
        if (result.status?.toLowerCase() == 'success') {
          clientDropdownList.assignAll(result.data?.users ?? []);
        }
      }
    } catch (e) {
      log('EQUIPMENT CLIENT DROPDOWN ERROR: $e');
    }
  }

  Future<void> fetchEquipmentsForDropdown() async {
    try {
      final String? token = await SaveDataLocal.getToken();
      if (token == null || token.isEmpty) return;

      final String companyId = await SaveDataLocal.getCompanyId() ?? '';

      final Uri uri = Uri.parse(ApiEndpoint.equipmentList).replace(
        queryParameters: {
          'page': '1',
          'limit': '100',
          'search': '',
          'category': '',
          'itemType': '',
          'companyId': companyId,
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
        final result = EquipmentListModal.fromJson(
          Map<String, dynamic>.from(response.body),
        );
        if (result.status?.toLowerCase() == 'success') {
          equipmentDropdownList.assignAll(result.data?.equipments ?? []);
        }
      }
    } catch (e) {
      log('EQUIPMENT DROPDOWN ERROR: $e');
    }
  }

  Future<void> createEquipment({
    required String name,
    String itemType = 'Asset / Machine',
    required String category,
    required String brand,
    required String modelNumber,
    required String serialNumber,
    required String capacity,
    required String location,
    String? mapUrl,
    String? description,
    String? installationDate,
    String? warrantyExpiry,
    required String price,
    String hsnCode = '',
    String taxRate = '18',
    int? clientId,
  }) async {
    if (isCreating.value) return;

    if (name.trim().isEmpty) {
      AppSnackbar.show(
        title: 'Validation Error',
        message: 'Please enter equipment name.',
        isSuccess: false,
      );
      return;
    }

    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();

    if (!hasInternet) {
      CustomLoader.hide();
      if (!(Get.isDialogOpen ?? false)) {
        showCustomErrorDialog(
          title: 'No Internet',
          message: 'Please check your internet connection.',
          isSuccess: false,
          buttonText: 'Retry',
          onTap: () => createEquipment(
            name: name,
            itemType: itemType,
            category: category,
            brand: brand,
            modelNumber: modelNumber,
            serialNumber: serialNumber,
            capacity: capacity,
            location: location,
            mapUrl: mapUrl,
            description: description,
            installationDate: installationDate,
            warrantyExpiry: warrantyExpiry,
            price: price,
            hsnCode: hsnCode,
            taxRate: taxRate,
            clientId: clientId,
          ),
        );
      }
      return;
    }

    try {
      isCreating.value = true;
      CustomLoader.show(icon: Icons.view_in_ar_outlined);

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

      String? nullableText(String? v) =>
          (v == null || v.trim().isEmpty) ? null : v.trim();

      final Map<String, dynamic> body = {
        'name': name.trim(),
        'itemType': itemType,
        'category': category,
        'brand': brand.trim(),
        'modelNumber': modelNumber.trim(),
        'serialNumber': serialNumber.trim(),
        'capacity': capacity.trim(),
        'location': location.trim(),
        'mapUrl': nullableText(mapUrl),
        'description': nullableText(description),
        'installationDate': nullableText(installationDate),
        'warrantyExpiry': nullableText(warrantyExpiry),
        'price': num.tryParse(price.trim()) ?? 0,
        'hsnCode': hsnCode.trim(),
        'taxRate': num.tryParse(taxRate.trim()) ?? 0,
        'clientId': clientId,
      };

      final response = await _api.post(
        ApiEndpoint.createEquipment,
        body,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('CREATE EQUIPMENT URL: ${ApiEndpoint.createEquipment}');
      log('CREATE EQUIPMENT REQUEST: $body');
      log('CREATE EQUIPMENT STATUS: ${response.statusCode}');
      log('CREATE EQUIPMENT RESPONSE: ${response.body}');

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'Create Equipment Failed',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );

      final result = CreateEquipmentModal.fromJson(responseData);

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
        createEquipmentModal = result;
        Get.back();
        AppSnackbar.show(
          title: 'Equipment Created',
          message: result.message ?? 'Equipment created successfully.',
          isSuccess: true,
        );
        await refreshList();
      } else {
        AppSnackbar.show(
          title: 'Create Equipment Failed',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to create equipment. Please try again.',
          isSuccess: false,
        );
      }
    } catch (e, stackTrace) {
      log('CREATE EQUIPMENT ERROR: $e');
      log('CREATE EQUIPMENT STACKTRACE: $stackTrace');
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

  Future<void> deleteEquipment({required int id}) async {
    if (isDeleting.value) return;

    if (id <= 0) {
      AppSnackbar.show(
        title: 'Delete Failed',
        message: 'Equipment ID is missing.',
        isSuccess: false,
      );
      return;
    }

    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();

    if (!hasInternet) {
      CustomLoader.hide();
      if (!(Get.isDialogOpen ?? false)) {
        showCustomErrorDialog(
          title: 'No Internet',
          message: 'Please check your internet connection.',
          isSuccess: false,
          buttonText: 'Retry',
          onTap: () => deleteEquipment(id: id),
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

      final String url = '${ApiEndpoint.deleteEquipment}/$id';
      final response = await _api.delete(
        url,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('DELETE EQUIPMENT URL: $url');
      log('DELETE EQUIPMENT STATUS: ${response.statusCode}');
      log('DELETE EQUIPMENT RESPONSE: ${response.body}');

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

      final result = DeleteEquipmentModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;

      final bool statusSuccess =
          result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        deleteEquipmentModal = result;
        items.removeWhere((e) => e.id == id);
        if (totalItems.value > 0) {
          totalItems.value -= 1;
        }

        AppSnackbar.show(
          title: 'Equipment Deleted',
          message: result.message ?? 'Equipment deleted successfully.',
          isSuccess: true,
        );
      } else {
        AppSnackbar.show(
          title: 'Delete Failed',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to delete equipment. Please try again.',
          isSuccess: false,
        );
      }
    } catch (e, stackTrace) {
      log('DELETE EQUIPMENT ERROR: $e');
      log('DELETE EQUIPMENT STACKTRACE: $stackTrace');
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

  Future<EquipmentDetailsModal?> getEquipmentDetails({required int id}) async {
    if (isDetailsLoading.value) return null;

    if (id <= 0) {
      AppSnackbar.show(
        title: 'Details Error',
        message: 'Equipment ID is missing.',
        isSuccess: false,
      );
      return null;
    }

    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();

    if (!hasInternet) {
      CustomLoader.hide();
      if (!(Get.isDialogOpen ?? false)) {
        showCustomErrorDialog(
          title: 'No Internet',
          message: 'Please check your internet connection.',
          isSuccess: false,
          buttonText: 'Retry',
          onTap: () => getEquipmentDetails(id: id),
        );
      }
      return null;
    }

    try {
      isDetailsLoading.value = true;
      CustomLoader.show(icon: Icons.view_in_ar_outlined);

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

      final String url = '${ApiEndpoint.equipmentDetails}/$id';
      final response = await _api.get(
        url,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('EQUIPMENT DETAILS URL: $url');
      log('EQUIPMENT DETAILS STATUS: ${response.statusCode}');
      log('EQUIPMENT DETAILS RESPONSE: ${response.body}');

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

      final result = EquipmentDetailsModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;

      final bool statusSuccess =
          result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        equipmentDetailsModal = result;
        equipmentDetails.value = result;
        return result;
      } else {
        AppSnackbar.show(
          title: 'Details Error',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to fetch equipment details.',
          isSuccess: false,
        );
        return null;
      }
    } catch (e, stackTrace) {
      log('EQUIPMENT DETAILS ERROR: $e');
      log('EQUIPMENT DETAILS STACKTRACE: $stackTrace');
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

  Future<void> updateEquipment({
    required int id,
    required String name,
    String itemType = 'Asset / Machine',
    required String category,
    required String brand,
    required String modelNumber,
    required String serialNumber,
    required String capacity,
    required String location,
    String? mapUrl,
    String? description,
    String? installationDate,
    String? warrantyExpiry,
    required String price,
    String hsnCode = '',
    String taxRate = '18',
    int? clientId,
  }) async {
    if (isUpdating.value) return;

    if (id <= 0) {
      AppSnackbar.show(
        title: 'Update Failed',
        message: 'Equipment ID is missing.',
        isSuccess: false,
      );
      return;
    }

    if (name.trim().isEmpty) {
      AppSnackbar.show(
        title: 'Validation Error',
        message: 'Please enter equipment name.',
        isSuccess: false,
      );
      return;
    }

    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();

    if (!hasInternet) {
      if (!(Get.isDialogOpen ?? false)) {
        showCustomErrorDialog(
          title: 'No Internet',
          message: 'Please check your internet connection.',
          isSuccess: false,
          buttonText: 'Retry',
          onTap: () => updateEquipment(
            id: id,
            name: name,
            itemType: itemType,
            category: category,
            brand: brand,
            modelNumber: modelNumber,
            serialNumber: serialNumber,
            capacity: capacity,
            location: location,
            mapUrl: mapUrl,
            description: description,
            installationDate: installationDate,
            warrantyExpiry: warrantyExpiry,
            price: price,
            hsnCode: hsnCode,
            taxRate: taxRate,
            clientId: clientId,
          ),
        );
      }
      return;
    }

    try {
      isUpdating.value = true;
      CustomLoader.show(icon: Icons.edit_rounded);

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

      String? nullableText(String? v) =>
          (v == null || v.trim().isEmpty) ? null : v.trim();

      final Map<String, dynamic> body = {
        'name': name.trim(),
        'itemType': itemType,
        'category': category,
        'brand': brand.trim(),
        'modelNumber': modelNumber.trim(),
        'serialNumber': serialNumber.trim(),
        'capacity': capacity.trim(),
        'location': location.trim(),
        'mapUrl': nullableText(mapUrl),
        'description': nullableText(description),
        'installationDate': nullableText(installationDate),
        'warrantyExpiry': nullableText(warrantyExpiry),
        'price': num.tryParse(price.trim()) ?? 0,
        'hsnCode': hsnCode.trim(),
        'taxRate': num.tryParse(taxRate.trim()) ?? 0,
        'clientId': clientId,
      };

      final String url = '${ApiEndpoint.updateEquipment}/$id';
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

      log('UPDATE EQUIPMENT URL: $url');
      log('UPDATE EQUIPMENT REQUEST: $body');
      log('UPDATE EQUIPMENT STATUS: ${response.statusCode}');
      log('UPDATE EQUIPMENT RESPONSE: ${response.body}');

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'Update Equipment Failed',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );

      final result = UpdateEquipmentModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;

      final bool statusSuccess =
          result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        updateEquipmentModal = result;
        Get.back();
        AppSnackbar.show(
          title: 'Equipment Updated',
          message: result.message ?? 'Equipment updated successfully.',
          isSuccess: true,
        );
        await refreshList();
      } else {
        AppSnackbar.show(
          title: 'Update Equipment Failed',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to update equipment. Please try again.',
          isSuccess: false,
        );
      }
    } catch (e, stackTrace) {
      log('UPDATE EQUIPMENT ERROR: $e');
      log('UPDATE EQUIPMENT STACKTRACE: $stackTrace');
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

  Future<EquipmentOverviewModal?> getEquipmentOverview({
    required int id,
  }) async {
    if (isOverviewLoading.value) return null;

    if (id <= 0) {
      CustomLoader.hide();
      AppSnackbar.show(
        title: 'Overview Error',
        message: 'Equipment ID is missing.',
        isSuccess: false,
      );
      return null;
    }

    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();

    if (!hasInternet) {
      CustomLoader.hide();
      if (!(Get.isDialogOpen ?? false)) {
        showCustomErrorDialog(
          title: 'No Internet',
          message: 'Please check your internet connection.',
          isSuccess: false,
          buttonText: 'Retry',
          onTap: () => getEquipmentOverview(id: id),
        );
      }
      return null;
    }

    try {
      isOverviewLoading.value = true;
      CustomLoader.show(icon: Icons.view_in_ar_outlined);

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

      final String url = '${ApiEndpoint.overviewEquipment}/$id';
      final response = await _api.get(
        url,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('EQUIPMENT OVERVIEW URL: $url');
      log('EQUIPMENT OVERVIEW STATUS: ${response.statusCode}');
      log('EQUIPMENT OVERVIEW RESPONSE: ${response.body}');

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'Overview Error',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return null;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );

      final result = EquipmentOverviewModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;

      final bool statusSuccess =
          result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        equipmentOverviewModal = result;
        equipmentOverview.value = result;
        return result;
      } else {
        AppSnackbar.show(
          title: 'Overview Error',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to fetch equipment overview.',
          isSuccess: false,
        );
        return null;
      }
    } catch (e, stackTrace) {
      log('EQUIPMENT OVERVIEW ERROR: $e');
      log('EQUIPMENT OVERVIEW STACKTRACE: $stackTrace');
      CustomLoader.hide();
      AppSnackbar.show(
        title: 'Error',
        message: 'Something went wrong. Please try again.',
        isSuccess: false,
      );
      return null;
    } finally {
      CustomLoader.hide();
      isOverviewLoading.value = false;
    }
  }
}
