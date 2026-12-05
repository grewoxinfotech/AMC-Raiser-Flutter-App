import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:raiser_amc/core/api_services/api_endpoint.dart';
import 'package:raiser_amc/core/api_services/const.dart';
import 'package:raiser_amc/core/network/internet_controller.dart';
import 'package:raiser_amc/core/storage/store_user_data.dart';
import 'package:raiser_amc/core/utils/custom_error_dialog.dart';
import 'package:raiser_amc/core/utils/custom_loader.dart';
import 'package:raiser_amc/core/utils/custom_snackbar.dart';
import 'package:raiser_amc/ui/settings/modal/currencies_modal.dart';
import 'package:raiser_amc/ui/settings/modal/setting_modal.dart';
import 'package:raiser_amc/ui/settings/modal/update_settings_modal.dart'
    as update_modal;

class SettingsController extends GetxController {
  final GetConnect _api = GetConnect();

  final RxBool isLoading = false.obs;
  final RxBool isCurrenciesLoading = false.obs;
  final RxBool isUpdating = false.obs;
  final RxList<Map<String, dynamic>> taxRates = <Map<String, dynamic>>[].obs;
  final RxList<Map<String, String>> currencies = <Map<String, String>>[].obs;
  final Rxn<Map<String, String>> selectedCurrency =
      Rxn<Map<String, String>>();
  String? _savedCurrencyCode;

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getCurrencies();
      getSettings();
    });
  }

  void setSelectedCurrency(Map<String, String>? value) {
    if (value != null) {
      selectedCurrency.value = value;
    }
  }

  Future<void> getCurrencies() async {
    if (isCurrenciesLoading.value) return;

    final internetController = Get.find<InternetController>();
    final bool hasInternet = await internetController.hasInternet();
    if (!hasInternet) {
      if (!(Get.isDialogOpen ?? false)) {
        showCustomErrorDialog(
          title: 'No Internet',
          message: 'Please check your internet connection.',
          isSuccess: false,
          buttonText: 'Retry',
          onTap: () => getCurrencies(),
        );
      }
      return;
    }

    try {
      isCurrenciesLoading.value = true;
      CustomLoader.show(icon: Icons.currency_exchange_outlined);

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

      final response = await _api.get(
        ApiEndpoint.currencies,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('CURRENCIES URL: ${ApiEndpoint.currencies}');
      log('CURRENCIES STATUS: ${response.statusCode}');
      log('CURRENCIES RESPONSE: ${response.body}');

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'Error',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );
      final result = CurrenciesModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;
      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;
      final bool statusSuccess =
          result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        currenciesModal = result;
        final dynamic rawCurrencies = responseData['data'] is Map
            ? responseData['data']['currencies']
            : null;

        final List<Map<String, String>> parsed = [];
        if (rawCurrencies is Map) {
          rawCurrencies.forEach((key, value) {
            if (value is Map) {
              final item = AED.fromJson(Map<String, dynamic>.from(value));
              final String code = (item.code ?? key.toString()).trim();
              final String name = (item.name ?? code).trim();
              final String symbol =
                  (item.symbolNative ?? item.symbol ?? '').trim();
              final String label = symbol.isNotEmpty
                  ? '$code — $symbol $name'
                  : '$code — $name';
              parsed.add({
                'code': code,
                'symbol': symbol.isNotEmpty ? symbol : code,
                'name': name,
                'label': label,
                'isDefault': (item.isDefault == true).toString(),
              });
            }
          });
        }

        currencies.assignAll(parsed);
        if (parsed.isNotEmpty) {
          final String? currentCode =
              selectedCurrency.value?['code'] ?? _savedCurrencyCode;
          Map<String, String>? matched;
          if (currentCode != null && currentCode.isNotEmpty) {
            for (final c in currencies) {
              if (c['code'] == currentCode) {
                matched = c;
                break;
              }
            }
          }
          matched ??= currencies.firstWhereOrNull(
            (c) => c['isDefault'] == 'true',
          );
          matched ??= currencies.firstWhereOrNull((c) => c['code'] == 'INR');
          selectedCurrency.value = matched ?? currencies.first;
        }
      } else {
        AppSnackbar.show(
          title: 'Currencies Error',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to fetch currencies.',
          isSuccess: false,
        );
      }
    } catch (e, stackTrace) {
      log('CURRENCIES ERROR: $e');
      log('CURRENCIES STACKTRACE: $stackTrace');
      CustomLoader.hide();
      AppSnackbar.show(
        title: 'Error',
        message: 'Something went wrong while loading currencies.',
        isSuccess: false,
      );
    } finally {
      isCurrenciesLoading.value = false;
    }
  }

  Future<void> getSettings({String group = ''}) async {
    if (isLoading.value) return;

    try {
      isLoading.value = true;

      final String? token = await SaveDataLocal.getToken();
      if (token == null || token.isEmpty) return;

      final String companyId = await SaveDataLocal.getCompanyId() ?? '';

      final Uri uri = Uri.parse(ApiEndpoint.settings).replace(
        queryParameters: {
          if (group.isNotEmpty) 'group': group,
          if (companyId.isNotEmpty) 'companyId': companyId,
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

      log('SETTINGS URL: $uri');
      log('SETTINGS STATUS: ${response.statusCode}');
      log('SETTINGS RESPONSE: ${response.body}');

      if (response.body is! Map) return;

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );

      final result = SettingModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;

      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;

      final bool statusSuccess =
          result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        settingModal = result;
        final List<Settings> list = result.data?.settings ?? [];
        for (final item in list) {
          if (item.key == 'currency' && item.value is Map) {
            final curMap = Map<String, dynamic>.from(item.value as Map);
            final code = curMap['code']?.toString().trim();
            if (code != null && code.isNotEmpty) {
              _savedCurrencyCode = code;
              final matched = currencies.firstWhereOrNull(
                (c) => c['code'] == code,
              );
              if (matched != null) {
                selectedCurrency.value = matched;
              }
            }
          } else if (item.key == 'taxRates') {
            dynamic rawVal = item.value;
            if (rawVal is String && rawVal.trim().isNotEmpty) {
              rawVal = jsonDecode(rawVal);
            }
            if (rawVal is List) {
              final parsed = rawVal
                  .whereType<Map>()
                  .map((e) => Map<String, dynamic>.from(e))
                  .toList();
              taxRates.assignAll(parsed);
            }
          }
        }
      }
    } catch (e, stackTrace) {
      log('SETTINGS ERROR: $e');
      log('SETTINGS STACKTRACE: $stackTrace');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateSettings(
    List<Map<String, TextEditingController>> taxRows, {
    bool skipEmptyTaxRows = false,
  }) async {
    if (isUpdating.value) return;

    final List<Map<String, dynamic>> taxRatesPayload = [];
    for (final row in taxRows) {
      final String title = row['name']?.text.trim() ?? '';
      final String rateText = row['rate']?.text.trim() ?? '';
      if (skipEmptyTaxRows && title.isEmpty && rateText.isEmpty) {
        continue;
      }
      final num? parsedNum = num.tryParse(rateText);
      if (title.isEmpty || parsedNum == null) {
        AppSnackbar.show(
          title: 'Validation Error',
          message: 'Please enter a valid tax name and rate for all rows.',
          isSuccess: false,
        );
        return;
      }
      final num cleanVal = parsedNum == parsedNum.toInt()
          ? parsedNum.toInt()
          : parsedNum;
      taxRatesPayload.add({'title': title, 'val': cleanVal});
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
          onTap: () => updateSettings(
            taxRows,
            skipEmptyTaxRows: skipEmptyTaxRows,
          ),
        );
      }
      return;
    }

    try {
      isUpdating.value = true;
      CustomLoader.show(icon: Icons.save_outlined);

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

      final String companyId = await SaveDataLocal.getCompanyId() ?? '';
      final Uri uri = Uri.parse(ApiEndpoint.updateSettings).replace(
        queryParameters: {if (companyId.isNotEmpty) 'companyId': companyId},
      );

      final cur = selectedCurrency.value;
      final Map<String, dynamic> body = {
        'settings': [
          {
            'group': 'general',
            'key': 'currency',
            'value': {
              'code': cur?['code'] ?? 'INR',
              'name': cur?['name'] ?? 'Indian Rupee',
              'symbolNative': cur?['symbol'] ?? '₹',
            },
            'type': 'json',
          },
          {
            'group': 'invoice',
            'key': 'taxRates',
            'value': taxRatesPayload,
            'type': 'json',
          },
        ],
      };

      final response = await _api.put(
        uri.toString(),
        body,
        headers: {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      CustomLoader.hide();

      log('UPDATE SETTINGS URL: $uri');
      log('UPDATE SETTINGS BODY: $body');
      log('UPDATE SETTINGS STATUS: ${response.statusCode}');
      log('UPDATE SETTINGS RESPONSE: ${response.body}');

      if (response.body is! Map) {
        AppSnackbar.show(
          title: 'Error',
          message: 'Invalid server response. Please try again.',
          isSuccess: false,
        );
        return;
      }

      final Map<String, dynamic> responseData = Map<String, dynamic>.from(
        response.body,
      );
      final result = update_modal.UpdateSettingsModal.fromJson(responseData);

      final bool httpSuccess =
          response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;
      final bool apiSuccess =
          result.statusCode == null || result.statusCode == 200;
      final bool statusSuccess = result.status?.toLowerCase() == 'success';

      if (httpSuccess && apiSuccess && statusSuccess) {
        updateSettingsModal = result;
        _savedCurrencyCode = cur?['code'] ?? 'INR';
        taxRates.assignAll(taxRatesPayload);
        AppSnackbar.show(
          title: 'Success',
          message: result.message ?? 'Settings updated successfully.',
          isSuccess: true,
        );
      } else {
        AppSnackbar.show(
          title: 'Update Error',
          message:
              result.message ??
              responseData['message']?.toString() ??
              'Unable to update settings.',
          isSuccess: false,
        );
      }
    } catch (e, stackTrace) {
      log('UPDATE SETTINGS ERROR: $e');
      log('UPDATE SETTINGS STACKTRACE: $stackTrace');
      CustomLoader.hide();
      AppSnackbar.show(
        title: 'Error',
        message: 'Something went wrong while updating settings.',
        isSuccess: false,
      );
    } finally {
      isUpdating.value = false;
    }
  }
}
