import 'dart:developer';

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:raiser_amc/core/network/internet_controller.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:raiser_amc/ui/splash/view/splash_screen.dart';
import 'package:sizer/sizer.dart';

const String notificationChannelKey = 'raiser_amc_channel_v2';

// Initialize Awesome Notifications Channel (used in both main and background isolate)
Future<void> initAwesomeNotifications() async {
  await AwesomeNotifications().initialize(
    null,
    [
      NotificationChannel(
        channelKey: notificationChannelKey,
        channelName: 'Raiser AMC Notifications',
        channelDescription: 'Raiser AMC Service and AMC Updates',
        importance: NotificationImportance.Max,
        channelShowBadge: true,
        playSound: true,
        soundSource: 'resource://raw/notification_chime',
        defaultRingtoneType: DefaultRingtoneType.Notification,
        enableVibration: true,
        defaultPrivacy: NotificationPrivacy.Private,
      ),
    ],
    debug: true,
  );
}

// Background FCM Handler
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp();
  } catch (e) {
    log('Background Firebase Init Error: $e');
  }

  log('Background FCM Received');
  log('Message Data: ${message.data}');

  // When message.notification != null, Android FCM automatically displays it
  // using com.google.firebase.messaging.default_notification_channel_id
  // (raiser_amc_channel with custom sound). Showing another one here would
  // cause duplicate notifications. Only show manually for data-only messages.
  if (message.notification == null && message.data.isNotEmpty) {
    await initAwesomeNotifications();
    await showAwesomeNotification(message);
  }
}

// Common Awesome Notification
Future<void> showAwesomeNotification(RemoteMessage message) async {
  final String title =
      message.notification?.title ??
      message.data['title']?.toString() ??
      'Raiser AMC';

  final String body =
      message.notification?.body ??
      message.data['body']?.toString() ??
      'You have a new notification';

  await AwesomeNotifications().createNotification(
    content: NotificationContent(
      id: DateTime.now().millisecondsSinceEpoch.remainder(2147483647),
      channelKey: notificationChannelKey,
      title: title,
      body: body,
      notificationLayout: NotificationLayout.Default,
      wakeUpScreen: true,
      autoDismissible: true,
      locked: false,
      payload: message.data.map(
        (key, value) => MapEntry(key, value.toString()),
      ),
    ),
  );

  log('Awesome Notification Created');
}

// Foreground Notification
Future<void> showNotification(RemoteMessage message) async {
  log('Showing Foreground Notification');
  await showAwesomeNotification(message);
}

// Awesome Notification Click Listener
@pragma('vm:entry-point')
Future<void> onActionReceivedMethod(ReceivedAction receivedAction) async {
  log('Awesome Notification Clicked');
  log('Notification ID: ${receivedAction.id}');
  log('Notification Payload: ${receivedAction.payload}');
}

// FCM Setup
Future<void> initializeFCM() async {
  try {
    final FirebaseMessaging messaging = FirebaseMessaging.instance;

    // Request FCM Permission
    final NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    log('FCM Permission: ${settings.authorizationStatus}');

    // Foreground Notification Presentation
    await messaging.setForegroundNotificationPresentationOptions(
      alert: false,
      badge: false,
      sound: false,
    );

    // Get FCM Token
    final String? token = await messaging.getToken();

    log('=================================');
    log('RAISER AMC FCM TOKEN: $token');
    log('=================================');

    // Foreground Message
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      log('Foreground FCM Received');
      await showNotification(message);
    });

    // Notification Clicked from Background
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      log('FCM Notification Clicked');
      log('Message Data: ${message.data}');
    });

    // Notification Clicked from Terminated State
    final RemoteMessage? initialMessage = await messaging.getInitialMessage();

    if (initialMessage != null) {
      log('App Opened From Terminated Notification');
      log('Initial Message Data: ${initialMessage.data}');
    }

    // FCM Token Refresh
    messaging.onTokenRefresh.listen((newToken) {
      log('=================================');
      log('NEW FCM TOKEN: $newToken');
      log('=================================');
    });
  } catch (e, stackTrace) {
    log('FCM Initialization Error: $e', stackTrace: stackTrace);
  }
}

/// Main Function
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase Initialization
  try {
    await Firebase.initializeApp();
    log('Firebase Initialized Successfully');
  } catch (e) {
    log('Firebase Initialization Error: $e');
  }

  // Register Background Handler
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  // Awesome Notifications Initialization
  await initAwesomeNotifications();

  // Notification Permission
  final bool isAllowed = await AwesomeNotifications().isNotificationAllowed();
  if (!isAllowed) {
    await AwesomeNotifications().requestPermissionToSendNotifications();
  }

  // Notification Click Listener
  await AwesomeNotifications().setListeners(
    onActionReceivedMethod: onActionReceivedMethod,
  );

  // Internet Controller
  Get.put(InternetController(), permanent: true);

  runApp(const MyApp());
}

/// My App
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    initializeFCM();
  }

  @override
  Widget build(BuildContext context) {
    return Sizer(
      builder: (context, orientation, deviceType) {
        return GetMaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Raiser AMC',
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            primaryColor: AppColors.primary,
            colorScheme: ColorScheme.fromSeed(
              seedColor: AppColors.primary,
              primary: AppColors.primary,
              secondary: AppColors.secondary,
              surface: AppColors.surface,
              error: AppColors.error,
            ),
            scaffoldBackgroundColor: AppColors.background,
            fontFamily: AppFonts.regular,
            appBarTheme: const AppBarTheme(
              backgroundColor: AppColors.surface,
              foregroundColor: AppColors.textPrimary,
              elevation: 0,
              centerTitle: false,
            ),
            visualDensity: VisualDensity.adaptivePlatformDensity,
          ),
          home: const SplashScreen(),
        );
      },
    );
  }
}
