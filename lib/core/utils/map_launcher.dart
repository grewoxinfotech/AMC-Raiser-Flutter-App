import 'package:raiser_amc/core/utils/custom_snackbar.dart';
import 'package:url_launcher/url_launcher.dart';

class MapLauncher {
  static String _cleanUrl(String? raw) {
    final trimmed = (raw ?? '').trim();
    if (trimmed.isEmpty || trimmed.toLowerCase() == 'null') return '';
    return trimmed;
  }

  static Future<void> open({
    String? mapUrl,
    List<String?> addressParts = const [],
  }) async {
    final String rawUrl = _cleanUrl(mapUrl);
    final String addressQuery = addressParts
        .map((e) => (e ?? '').trim())
        .where(
          (e) =>
              e.isNotEmpty &&
              e != '-' &&
              e.toLowerCase() != 'n/a' &&
              e.toLowerCase() != 'null',
        )
        .join(', ');

    Uri? uri;
    if (rawUrl.isNotEmpty) {
      final String normalized =
          (rawUrl.startsWith('http://') ||
              rawUrl.startsWith('https://') ||
              rawUrl.startsWith('geo:'))
          ? rawUrl
          : 'https://$rawUrl';
      uri = Uri.tryParse(normalized);
    } else if (addressQuery.isNotEmpty) {
      uri = Uri.https('www.google.com', '/maps/search/', {
        'api': '1',
        'query': addressQuery,
      });
    }

    if (uri == null) {
      AppSnackbar.show(
        title: 'Location Not Available',
        message: 'No address or map link available.',
        isSuccess: false,
      );
      return;
    }

    try {
      bool launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        launched = await launchUrl(uri, mode: LaunchMode.platformDefault);
      }
      if (!launched) {
        AppSnackbar.show(
          title: 'Map Error',
          message: 'Could not open Google Maps.',
          isSuccess: false,
        );
      }
    } catch (_) {
      final bool fallbackLaunched = await launchUrl(
        uri,
        mode: LaunchMode.platformDefault,
      );
      if (!fallbackLaunched) {
        AppSnackbar.show(
          title: 'Map Error',
          message: 'Could not open Google Maps.',
          isSuccess: false,
        );
      }
    }
  }
}
