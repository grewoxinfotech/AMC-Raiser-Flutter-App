import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:raiser_amc/core/theme/app_colors.dart';
import 'package:raiser_amc/core/theme/app_fonts.dart';
import 'package:sizer/sizer.dart';

class SignatureCanvasController extends ChangeNotifier {
  final GlobalKey boundaryKey = GlobalKey();
  final List<List<Offset>> strokes = [];

  bool get hasSignature => strokes.any((s) => s.isNotEmpty);

  void startStroke(Offset point) {
    strokes.add([point]);
    notifyListeners();
  }

  void addPoint(Offset point) {
    if (strokes.isEmpty) {
      strokes.add([point]);
    } else {
      strokes.last.add(point);
    }
    notifyListeners();
  }

  void clear() {
    strokes.clear();
    notifyListeners();
  }

  Future<XFile?> exportToPngFile() async {
    if (!hasSignature) return null;
    try {
      final RenderObject? renderObj =
          boundaryKey.currentContext?.findRenderObject();
      if (renderObj is! RenderRepaintBoundary) return null;

      final ui.Image image = await renderObj.toImage(pixelRatio: 2.5);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return null;

      final Directory tempDir = await getTemporaryDirectory();
      final File file = File(
        '${tempDir.path}/client_signature_${DateTime.now().millisecondsSinceEpoch}.png',
      );
      await file.writeAsBytes(byteData.buffer.asUint8List());
      return XFile(file.path);
    } catch (e) {
      debugPrint('Signature export error: $e');
      return null;
    }
  }
}

class SignatureCanvasPad extends StatefulWidget {
  final SignatureCanvasController controller;
  final double? height;

  const SignatureCanvasPad({
    super.key,
    required this.controller,
    this.height,
  });

  @override
  State<SignatureCanvasPad> createState() => _SignatureCanvasPadState();
}

class _SignatureCanvasPadState extends State<SignatureCanvasPad> {
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final bool hasSig = widget.controller.hasSignature;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: double.infinity,
          height: widget.height ?? 11.h,
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: hasSig ? AppColors.primary : AppColors.border,
              width: 1.2,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanStart: (details) {
                widget.controller.startStroke(details.localPosition);
              },
              onPanUpdate: (details) {
                widget.controller.addPoint(details.localPosition);
              },
              child: RepaintBoundary(
                key: widget.controller.boundaryKey,
                child: Container(
                  color: AppColors.white,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (!hasSig)
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.draw_outlined,
                              size: 19.sp,
                              color: AppColors.iconMuted,
                            ),
                            SizedBox(height: 0.4.h),
                            Text(
                              'SIGN HERE',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 10.sp,
                                fontFamily: AppFonts.bold,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            Text(
                              '(Optional)',
                              style: TextStyle(
                                fontSize: 9.sp,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      CustomPaint(
                        painter: _SignaturePainter(
                          strokes: widget.controller.strokes,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (hasSig) ...[
          SizedBox(height: 0.5.h),
          GestureDetector(
            onTap: widget.controller.clear,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.delete_outline,
                  size: 16.sp,
                  color: AppColors.error,
                ),
                SizedBox(width: 1.w),
                Text(
                  'Clear',
                  style: TextStyle(
                    fontSize: 13.sp,
                    color: AppColors.error,
                    fontFamily: AppFonts.semiBold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _SignaturePainter extends CustomPainter {
  final List<List<Offset>> strokes;

  _SignaturePainter({required this.strokes});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF0F172A)
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (final stroke in strokes) {
      if (stroke.isEmpty) continue;
      if (stroke.length == 1) {
        canvas.drawCircle(stroke.first, 1.3, paint..style = PaintingStyle.fill);
        paint.style = PaintingStyle.stroke;
      } else {
        final path = Path()..moveTo(stroke.first.dx, stroke.first.dy);
        for (int i = 1; i < stroke.length; i++) {
          path.lineTo(stroke[i].dx, stroke[i].dy);
        }
        canvas.drawPath(path, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SignaturePainter oldDelegate) => true;
}
