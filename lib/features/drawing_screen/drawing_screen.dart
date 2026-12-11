import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:signature/signature.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:confetti/confetti.dart';

import '../../core/theme/app_spacing.dart';
import '../../data/services/app_progress_service.dart';

class DrawingScreen extends StatefulWidget {
  final String? initialImageData;
  final int? drawingIndex;
  final String? challengeImageUrl;

  const DrawingScreen({
    super.key,
    this.initialImageData,
    this.drawingIndex,
    this.challengeImageUrl,
  });

  @override
  State<DrawingScreen> createState() => _DrawingScreenState();
}

class _DrawingScreenState extends State<DrawingScreen> {
  final GlobalKey _drawingAreaKey = GlobalKey();
  final List<SignatureController> _controllers = [];
  Color _selectedColor = Colors.black;
  bool _isUploading = false;
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 2),
    );
    _addNewController(_selectedColor);
  }

  void _addNewController(Color color) {
    _controllers.add(
      SignatureController(
        penStrokeWidth: color == Colors.white ? 20 : 5,
        penColor: color,
        exportBackgroundColor: Colors.transparent,
      ),
    );
  }

  @override
  void dispose() {
    for (final SignatureController controller in _controllers) {
      controller.dispose();
    }
    _confettiController.dispose();
    super.dispose();
  }

  Future<void> _saveDrawingWithoutStorage() async {
    if (_controllers.every((c) => c.isEmpty) &&
        widget.initialImageData == null) {
      return;
    }

    setState(() => _isUploading = true);

    try {
      final RenderRepaintBoundary? boundary =
          _drawingAreaKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      ui.Image image = await boundary!.toImage(pixelRatio: 2.0);
      ByteData? byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );
      Uint8List pngBytes = byteData!.buffer.asUint8List();

      String base64Image = base64Encode(pngBytes);
      final String? userId = AppProgressService.instance.effectiveUserId;
      if (userId == null || userId.isEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('سجّل دخولك أولاً لحفظ رسوماتك.'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }

      if (widget.drawingIndex != null) {
        DocumentSnapshot userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(userId)
            .get();
        List<dynamic> drawings = List.from(userDoc['drawings']);
        drawings[widget.drawingIndex!] = base64Image;

        await FirebaseFirestore.instance.collection('users').doc(userId).update(
          {'drawings': drawings},
        );
      } else {
        await FirebaseFirestore.instance.collection('users').doc(userId).set({
          'drawings': FieldValue.arrayUnion([base64Image]),
        }, SetOptions(merge: true));
      }

      _confettiController.play();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم الحفظ ابداعك بنجاح ! ✨'),
            backgroundColor: Colors.green,
          ),
        );

        await Future.delayed(const Duration(seconds: 1));
        if (mounted) Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في الحفظ: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F7FF),
      appBar: AppBar(
        title: Text(
          widget.drawingIndex != null ? 'تعديل اللوحة ✍️' : 'مرسم الأبطال 🎨',
        ),
        centerTitle: true,
        actions: [
          _isUploading
              ? const Padding(
                  padding: EdgeInsets.all(10.0),
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : IconButton(
                  icon: const Icon(
                    Icons.check_circle,
                    color: Colors.green,
                    size: 26,
                  ),
                  onPressed: _saveDrawingWithoutStorage,
                ),
        ],
      ),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: RepaintBoundary(
                  key: _drawingAreaKey,
                  child: Container(
                    margin: const EdgeInsets.all(AppSpacing.screenPadding),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24.r),
                      boxShadow: const [
                        BoxShadow(color: Colors.black12, blurRadius: 8),
                      ],
                    ),
                    child: Stack(
                      children: [
                        Container(color: Colors.white),
                        if (widget.initialImageData != null)
                          Positioned.fill(
                            child: Image.memory(
                              base64Decode(widget.initialImageData!),
                              fit: BoxFit.contain,
                            ),
                          ),
                        ..._controllers.map(
                          (SignatureController controller) => Signature(
                            controller: controller,
                            backgroundColor: Colors.transparent,
                          ),
                        ),

                        if (widget.challengeImageUrl != null)
                          Positioned(
                            top: 15.h,
                            left: 15.w,
                            child: Container(
                              width: 64.w,
                              height: 64.h,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12.r),
                                border: Border.all(
                                  color: Colors.orange.shade200,
                                  width: 2.w,
                                ),
                                boxShadow: const [
                                  BoxShadow(
                                    color: Colors.black12,
                                    blurRadius: 5,
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(13.r),
                                child: Image.network(
                                  widget.challengeImageUrl!,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Icon(
                                        Icons.image_not_supported,
                                        size: 30.r,
                                        color: Colors.grey,
                                      ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(vertical: 12.h),
                child: Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    Colors.black,
                    Colors.red,
                    Colors.blue,
                    Colors.green,
                    Colors.orange,
                    Colors.white,
                  ].map((color) => _buildColorButton(color)).toList(),
                ),
              ),
              TextButton.icon(
                onPressed: () => setState(() {
                  for (final SignatureController controller in _controllers) {
                    controller.clear();
                  }
                }),
                icon: const Icon(Icons.auto_fix_high, color: Colors.red),
                label: const Text('مسح ', style: TextStyle(color: Colors.red)),
              ),
              SizedBox(height: 10.h),
            ],
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirectionality: BlastDirectionality.explosive,
              colors: const [
                Colors.green,
                Colors.blue,
                Colors.pink,
                Colors.orange,
                Colors.purple,
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildColorButton(Color color) {
    bool isEraser = color == Colors.white;
    bool isSelected = _selectedColor == color;
    return GestureDetector(
      onTap: () => setState(() {
        _selectedColor = color;
        _addNewController(color);
      }),
      child: Container(
        padding: EdgeInsets.all(isSelected ? 3.r : 0),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: isSelected ? Border.all(color: Colors.blue, width: 2) : null,
        ),
        child: CircleAvatar(
          backgroundColor: isEraser ? Colors.grey[200] : color,
          radius: 17.r,
          child: isEraser
              ? Icon(Icons.auto_fix_normal, size: 15.r, color: Colors.blueGrey)
              : null,
        ),
      ),
    );
  }
}
