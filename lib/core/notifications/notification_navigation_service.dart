import 'dart:convert';
import 'dart:developer';

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:dio/dio.dart' as dio;
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';
import 'package:raiser_amc/core/api_services/api_client.dart';
import 'package:raiser_amc/core/storage/store_user_data.dart';
import 'package:raiser_amc/ui/amc_contracts/view/amc_contracts_details.dart';
import 'package:raiser_amc/ui/amc_contracts/view/amc_contracts_list.dart';
import 'package:raiser_amc/ui/complaints/view/complaints_details.dart';
import 'package:raiser_amc/ui/complaints/view/complaints_list.dart';
import 'package:raiser_amc/ui/home_screen/view/client_home_screen.dart';
import 'package:raiser_amc/ui/home_screen/view/company_home_screen.dart';
import 'package:raiser_amc/ui/home_screen/view/technician_home_screen.dart';
import 'package:raiser_amc/ui/invoices/view/invoice_list.dart';
import 'package:raiser_amc/ui/notification/view/notification_screen.dart';
import 'package:raiser_amc/ui/payment/view/payment_list.dart';
import 'package:raiser_amc/ui/service_visits/view/service_visits_details.dart';
import 'package:raiser_amc/ui/service_visits/view/service_visits_list.dart';
import 'package:raiser_amc/ui/subscriptions/view/subscriptions.dart';

class NotificationNavigationService {
  NotificationNavigationService._();

  static bool _listenersInitialized = false;
  static bool _initialHandled = false;
  static String? _lastHandledKey;
  static DateTime? _lastHandledAt;

  static void _logFcmMessage(String source, RemoteMessage message) {
    final Map<String, dynamic> fullPayload = {
      'source': source,
      'rawMessage': message.toMap(),
    };
    log('🔔 FULL NOTIFICATION RESPONSE [$source]: ${jsonEncode(fullPayload)}');
  }

  @pragma('vm:entry-point')
  static Future<void> onAwesomeActionReceived(
    ReceivedAction receivedAction,
  ) async {
    log(
      '🔔 FULL NOTIFICATION RESPONSE [Awesome Tap]: ${jsonEncode(receivedAction.toMap())}',
    );
    if (receivedAction.payload != null && receivedAction.payload!.isNotEmpty) {
      await handleNotificationTap(receivedAction.payload!);
    }
  }

  @pragma('vm:entry-point')
  static Future<void> onAwesomeNotificationDisplayed(
    ReceivedNotification receivedNotification,
  ) async {
    log(
      '🔔 FULL NOTIFICATION DISPLAYED [Awesome]: ${jsonEncode(receivedNotification.toMap())}',
    );
  }

  static Future<void> initListeners() async {
    if (_listenersInitialized) return;
    _listenersInitialized = true;

    try {
      await AwesomeNotifications().setListeners(
        onActionReceivedMethod: onAwesomeActionReceived,
        onNotificationDisplayedMethod: onAwesomeNotificationDisplayed,
      );
    } catch (e) {
      log('Awesome setListeners error: $e');
    }

    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _logFcmMessage('FCM Foreground Received', message);
    });

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _logFcmMessage('FCM Background Tap', message);
      handleNotificationTap(message.data);
    });

    FirebaseMessaging.instance.onTokenRefresh.listen((String newToken) {
      if (newToken.trim().isNotEmpty) {
        registerFcmToken(newToken.trim());
      }
    });
  }

  static Future<void> handleInitialMessageIfAny() async {
    if (_initialHandled) return;
    _initialHandled = true;
    try {
      final RemoteMessage? initial =
          await FirebaseMessaging.instance.getInitialMessage();
      if (initial != null && initial.data.isNotEmpty) {
        _logFcmMessage('FCM Terminated Tap', initial);
        await handleNotificationTap(initial.data);
        return;
      }

      final ReceivedAction? awesomeInitial =
          await AwesomeNotifications().getInitialNotificationAction(
        removeFromActionEvents: true,
      );
      if (awesomeInitial?.payload != null &&
          awesomeInitial!.payload!.isNotEmpty) {
        log(
          '🔔 FULL NOTIFICATION RESPONSE [Awesome Terminated Tap]: ${jsonEncode(awesomeInitial.toMap())}',
        );
        await handleNotificationTap(awesomeInitial.payload!);
      }
    } catch (e) {
      log('FCM getInitialMessage error: $e');
    }
  }

  static Future<void> openOverviewScreen() async {
    final String role = (await SaveDataLocal.getRole())
        .toString()
        .trim()
        .toLowerCase();
    if (role == 'technician') {
      Get.offAll(() => const TechnicianHomeScreen());
    } else if (role == 'client') {
      Get.offAll(() => const ClientHomeScreen());
    } else {
      Get.offAll(() => const CompanyHomeScreen());
    }
  }

  static Future<void> registerFcmToken(String fcmToken) async {
    try {
      final String? accessToken = await SaveDataLocal.getToken();
      if (accessToken == null || accessToken.isEmpty) return;

      final String deviceType = GetPlatform.isIOS ? 'ios' : 'android';
      await ApiClient.dio.post(
        '/notifications/register-token',
        data: {'token': fcmToken, 'deviceType': deviceType},
        options: dio.Options(
          headers: {'Authorization': 'Bearer $accessToken'},
          validateStatus: (status) => status != null && status < 500,
        ),
      );
      log('FCM TOKEN REGISTERED WITH BACKEND');
    } catch (e) {
      log('REGISTER FCM TOKEN ERROR: $e');
    }
  }

  static Future<void> markNotificationReadById(String? notificationId) async {
    final String id = (notificationId ?? '').trim();
    if (id.isEmpty) return;

    try {
      final String? accessToken = await SaveDataLocal.getToken();
      if (accessToken == null || accessToken.isEmpty) return;

      await ApiClient.dio.patch(
        '/notifications/$id/read',
        data: {},
        options: dio.Options(
          headers: {'Authorization': 'Bearer $accessToken'},
          validateStatus: (status) => status != null && status < 500,
        ),
      );
    } catch (e) {
      log('MARK NOTIFICATION READ ERROR: $e');
    }
  }

  static int? _extractIntId(dynamic explicitId, String link) {
    if (explicitId != null) {
      final parsed = int.tryParse(explicitId.toString().trim());
      if (parsed != null) return parsed;
    }
    final parts = link.split('/').where((e) => e.trim().isNotEmpty).toList();
    if (parts.length >= 2) {
      return int.tryParse(parts.last.trim());
    }
    return null;
  }

  static Future<void> handleNotificationTap(Map<String, dynamic> data) async {
    if (data.isEmpty) return;

    final String dedupeKey =
        '${data['notificationId'] ?? ''}|${data['type'] ?? ''}|${data['link'] ?? ''}';
    final DateTime now = DateTime.now();
    if (_lastHandledKey == dedupeKey &&
        _lastHandledAt != null &&
        now.difference(_lastHandledAt!).inSeconds < 2) {
      return;
    }
    _lastHandledKey = dedupeKey;
    _lastHandledAt = now;

    final String? notificationId = data['notificationId']?.toString();
    markNotificationReadById(notificationId);

    final String type = (data['type'] ?? '').toString().trim().toLowerCase();
    final String link = (data['link'] ?? '').toString().trim().toLowerCase();

    if (type == 'complaint' || link.startsWith('/complaints')) {
      final int? id = _extractIntId(data['complaintId'], link);
      if (id != null) {
        Get.to(() => ComplaintsDetails(complaintId: id));
      } else {
        Get.to(() => const ComplaintsList());
      }
      return;
    }

    if (type == 'service_visit' ||
        type == 'service-visit' ||
        link.startsWith('/service-visits')) {
      final int? id = _extractIntId(data['visitId'], link);
      if (id != null) {
        Get.to(() => ServiceVisitsDetails(visitId: id));
      } else {
        Get.to(() => const ServiceVisitsList());
      }
      return;
    }

    if (type == 'amc' || link.startsWith('/amcs')) {
      final int? id = _extractIntId(data['amcId'], link);
      if (id != null) {
        Get.to(() => AmcContractsDetails(amcId: id));
      } else {
        Get.to(() => AmcContractsList());
      }
      return;
    }

    if (type == 'invoice' || link.startsWith('/invoices')) {
      Get.to(() => const InvoiceList());
      return;
    }

    if (type == 'payment' || link.startsWith('/payments')) {
      Get.to(() => const PaymentList());
      return;
    }

    if (type == 'subscription' || link.startsWith('/subscriptions')) {
      if (!SaveDataLocal.isTechnicianCached && !SaveDataLocal.isClientCached) {
        Get.to(() => const Subscriptions());
      }
      return;
    }

    if (type == 'system' ||
        type == 'dashboard' ||
        type == 'overview' ||
        link == '/dashboard' ||
        link == '/overview' ||
        link == '/') {
      await openOverviewScreen();
      return;
    }

    if (link.isEmpty || link == '/notifications') {
      Get.to(() => const NotificationScreen());
    }
  }
}
