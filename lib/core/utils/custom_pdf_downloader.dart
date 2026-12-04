
import 'dart:async';
import 'dart:developer';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';

/// No storage permission required for app-specific directory.
Future<bool> requestStoragePermission() async {
  return Platform.isAndroid || Platform.isIOS;
}

/// Get download directory.
Future<Directory?> getDownloadDirectory() async {
  if (Platform.isAndroid) {
    return Directory(
      '/storage/emulated/0/Download',
    ); // Android Downloads folder
  } else if (Platform.isIOS) {
    return await getApplicationDocumentsDirectory(); // iOS Documents directory
  }
  return null;
}

/// Download file with progress dialog.
Future<void> downloadFile(
    String url,
    BuildContext context,
    String filename,
    String extension,
    ) async {
  bool dialogShown = false;
  ValueNotifier<double> downloadProgress = ValueNotifier(0.0);

  try {
    log('Download URL: $url');
    log('File Name: $filename.$extension');

    bool permissionGranted = await requestStoragePermission();

    if (!permissionGranted) {
      Fluttertoast.showToast(
        msg: 'Download is not supported on this device',
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      return;
    }

    Directory? downloadDir = await getDownloadDirectory();

    if (downloadDir == null) {
      throw Exception('Download directory not found');
    }

    // Create Raiser AMC folder.
    Directory appDir = Directory(
      '${downloadDir.path}/Raiser AMC',
    );

    if (!await appDir.exists()) {
      await appDir.create(recursive: true);
    }

    // Generate unique filename.
    String formattedTime = DateFormat(
      'yyyy-MM-dd-hh-mm-ss-a',
    ).format(DateTime.now());

    String cleanExtension = extension.replaceAll('.', '');

    String filePath =
        '${appDir.path}/$filename-$formattedTime.$cleanExtension';

    log('Save Path: $filePath');

    // Show progress dialog.
    if (!context.mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) {
        return ValueListenableBuilder<double>(
          valueListenable: downloadProgress,
          builder: (context, value, child) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              backgroundColor: const Color(0xff232323),
              child: Container(
                width: 300,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xff232323),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Downloading File',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.white,
                        fontFamily: AppFonts.regular,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 60,
                          height: 60,
                          child: CircularProgressIndicator(
                            value: 1.0,
                            color: Colors.grey.shade200,
                            strokeWidth: 6.0,
                          ),
                        ),
                        SizedBox(
                          width: 60,
                          height: 60,
                          child: CircularProgressIndicator(
                            value: value,
                            color: Colors.green,
                            strokeWidth: 6.0,
                          ),
                        ),
                        Text(
                          '${(value * 100).toStringAsFixed(0)}%',
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    dialogShown = true;

    // Download using Dio.
    Dio dio = Dio();

    Response response = await dio.download(
      url,
      filePath,
      options: Options(
        responseType: ResponseType.bytes,
        followRedirects: true,
        receiveTimeout: const Duration(minutes: 5),
      ),
      onReceiveProgress: (received, total) {
        if (total > 0) {
          downloadProgress.value = received / total;
        }
      },
    );

    // Verify downloaded file.
    File downloadedFile = File(filePath);

    if (!await downloadedFile.exists() ||
        await downloadedFile.length() == 0) {
      throw Exception('Downloaded file is empty');
    }

    // Close dialog safely.
    if (context.mounted && dialogShown) {
      Navigator.of(context, rootNavigator: true).pop();
      dialogShown = false;
    }

    log('Download response: ${response.statusCode}');
    log('File downloaded at: $filePath');

    Fluttertoast.showToast(
      msg: 'File downloaded successfully',
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: Colors.green,
      textColor: Colors.white,
      fontSize: 16.0,
    );
  } catch (e, stackTrace) {
    log(
      'Download Error: $e',
      error: e,
      stackTrace: stackTrace,
    );

    // Close dialog safely.
    if (context.mounted && dialogShown) {
      Navigator.of(context, rootNavigator: true).pop();
      dialogShown = false;
    }

    Fluttertoast.showToast(
      msg: 'Download failed: $e',
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: Colors.red,
      textColor: Colors.white,
      fontSize: 16.0,
    );
  } finally {
    downloadProgress.dispose();
  }
}
