import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:learn_and_rise_final_progect/features/drawing_screen/drawing_screen.dart'; // تأكدي أن الملف في نفس المجلد أو عدلي المسار

class MyDrawingsScreen extends StatelessWidget {
  const MyDrawingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final String userId = FirebaseAuth.instance.currentUser?.uid ?? '';

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FE),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
          title: const Text(
            'معرض إبداعاتي 🎨',
            style: TextStyle(
              fontFamily: 'Tajawal',
              fontWeight: FontWeight.bold,
              color: Colors.black,
            ),
          ),
          centerTitle: true,
        ),
        body: userId.isEmpty
            ? const Center(child: Text("يرجى تسجيل الدخول أولاً"))
            : StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(userId)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }

            if (!snapshot.hasData || !snapshot.data!.exists) {
              return const Center(child: Text("ابدأ برسم أول لوحة لك! ✨"));
            }

            var userData = snapshot.data!.data() as Map<String, dynamic>;
            List<dynamic> drawings = userData['drawings'] ?? [];

            if (drawings.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.palette_outlined, size: 80.r, color: Colors.grey[300]),
                    SizedBox(height: 10.h),
                    const Text("لا توجد رسومات محفوظة حالياً"),
                  ],
                ),
              );
            }

            return GridView.builder(
              padding: EdgeInsets.all(20.r),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 15.w,
                mainAxisSpacing: 15.h,
                childAspectRatio: 0.8,
              ),
              itemCount: drawings.length,
              itemBuilder: (context, index) {
                String drawingData = drawings[index];

                return Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(25.r),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.vertical(top: Radius.circular(21.r)),
                          child: _buildDrawingImage(drawingData),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blueAccent),
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => DrawingScreen(
                                    initialImageData: drawingData,
                                    drawingIndex: index,
                                  ),
                                ),
                              );
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_forever, color: Colors.redAccent),
                            onPressed: () => _confirmDelete(context, userId, drawingData),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, String userId, String drawingData) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('حذف الرسمة'),
        content: const Text('هل أنت متأكد أنك تريد حذف هذه الرسمة؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _deleteDrawing(userId, drawingData);
            },
            child: const Text('حذف', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteDrawing(String userId, String drawingData) async {
    try {
      await FirebaseFirestore.instance.collection('users').doc(userId).update({
        'drawings': FieldValue.arrayRemove([drawingData])
      });
    } catch (e) {
      debugPrint("خطأ في الحذف: $e");
    }
  }

  Widget _buildDrawingImage(String data) {
    try {
      return Image.memory(base64Decode(data), fit: BoxFit.cover,
          errorBuilder: (c, e, s) => const Icon(Icons.broken_image));
    } catch (e) {
      return const Icon(Icons.error);
    }
  }
}