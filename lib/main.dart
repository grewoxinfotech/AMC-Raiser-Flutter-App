
import 'dart:developer';

import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:raiser_amc/ui/splash/view/splash_screen.dart';
import 'package:sizer/sizer.dart';

import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/network/internet_controller.dart';

const String notificationChannelKey = 'raiser_amc_channel';

/// Background FCM Handler
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(
    RemoteMessage message,
    ) async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();

  log('Background Message ID: ${message.messageId}');

  await AwesomeNotifications().createNotification(
    content: NotificationContent(
      id: DateTime.now().millisecondsSinceEpoch.remainder(2147483647),
      channelKey: notificationChannelKey,
      title: message.notification?.title ??
          message.data['title'] ??
          'Raiser AMC',
      body: message.notification?.body ??
          message.data['body'] ??
          'You have a new notification',
      notificationLayout: NotificationLayout.Default,
      wakeUpScreen: true,
      autoDismissible: false,
      locked: false,
    ),
  );
}

/// Foreground Notification
Future<void> showNotification(RemoteMessage message) async {
  log('Showing Foreground Notification');

  await AwesomeNotifications().createNotification(
    content: NotificationContent(
      id: DateTime.now().millisecondsSinceEpoch.remainder(2147483647),
      channelKey: notificationChannelKey,
      title: message.notification?.title ??
          message.data['title'] ??
          'Raiser AMC',
      body: message.notification?.body ??
          message.data['body'] ??
          'You have a new notification',
      notificationLayout: NotificationLayout.Default,
      wakeUpScreen: true,
      autoDismissible: true,
      locked: false,
    ),
  );
}

/// Awesome Notification Click Listener
@pragma('vm:entry-point')
Future<void> onActionReceivedMethod(
    ReceivedAction receivedAction,
    ) async {
  log('Awesome Notification Clicked');
  log('Notification ID: ${receivedAction.id}');
  log('Notification Payload: ${receivedAction.payload}');
}

/// FCM Permission and Token Setup
Future<void> initializeFCM() async {
  try {
    FirebaseMessaging messaging = FirebaseMessaging.instance;

    // FCM Permission
    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    log('FCM Permission: ${settings.authorizationStatus}');

    // FCM Token
    String? token = await messaging.getToken();

    log('=================================');
    log('RAISER AMC FCM TOKEN: $token');
    log('=================================');

    // Foreground Message
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      log('Foreground FCM Received');

      await showNotification(message);
    });

    // Notification Clicked (Background)
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      log('FCM Notification Clicked');

      log('Message Data: ${message.data}');
    });

    // Notification Clicked (Terminated)
    RemoteMessage? initialMessage =
    await messaging.getInitialMessage();

    if (initialMessage != null) {
      log('App Opened From Terminated Notification');

      log('Initial Message Data: ${initialMessage.data}');
    }

    // Token Refresh
    messaging.onTokenRefresh.listen((newToken) {
      log('=================================');
      log('NEW FCM TOKEN: $newToken');
      log('=================================');

      // TODO: Send new token to your backend API
    });
  } catch (e, stackTrace) {
    log(
      'FCM Initialization Error: $e',
      stackTrace: stackTrace,
    );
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

  // Background Handler Registration
  FirebaseMessaging.onBackgroundMessage(
    firebaseMessagingBackgroundHandler,
  );

  // Awesome Notifications Initialization
  await AwesomeNotifications().initialize(
    null,
    [
      NotificationChannel(
        channelKey: notificationChannelKey,
        channelName: 'Raiser AMC Notifications',
        channelDescription: 'Raiser AMC Service and AMC Updates',
        importance: NotificationImportance.High,
        channelShowBadge: true,
        playSound: true,
        soundSource: 'resource://raw/notification_sound',
        enableVibration: true,
        defaultPrivacy: NotificationPrivacy.Private,
      ),
    ],
    debug: true,
  );

  // Awesome Notification Permission
  bool isAllowed =
  await AwesomeNotifications().isNotificationAllowed();

  if (!isAllowed) {
    await AwesomeNotifications()
        .requestPermissionToSendNotifications();
  }

  // Notification Click Listener
  AwesomeNotifications().setListeners(
    onActionReceivedMethod: onActionReceivedMethod,
  );

  // Internet Controller
  Get.put(InternetController(), permanent: true);

  // Run App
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
