import 'dart:developer';

import 'package:get/get.dart';
import 'package:raiser_amc/core/api_services/api_endpoint.dart';
import 'package:raiser_amc/core/api_services/const.dart';
import 'package:raiser_amc/core/storage/store_user_data.dart';
import 'package:raiser_amc/ui/settings/modal/setting_modal.dart';

class SettingsController extends GetxController {
  final GetConnect _api = GetConnect();

  final RxBool isLoading = false.obs;
  final RxList<Map<String, dynamic>> taxRates = <Map<String, dynamic>>[].obs;

  Future<void> getSettings({String group = 'invoice'}) async {
    if (isLoading.value) return;

    try {
      isLoading.value = true;

      final String? token = await SaveDataLocal.getToken();
      if (token == null || token.isEmpty) return;

      final String companyId = await SaveDataLocal.getCompanyId() ?? '';

      final Uri uri = Uri.parse(ApiEndpoint.settings).replace(
        queryParameters: {
          'group': group,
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
          if (item.key == 'taxRates' && item.value is List) {
            final parsed = (item.value as List)
                .whereType<Map>()
                .map((e) => Map<String, dynamic>.from(e))
                .toList();
            taxRates.assignAll(parsed);
            break;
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
}
