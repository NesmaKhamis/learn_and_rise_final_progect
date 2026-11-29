import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../home/view/home_screen.dart';
import 'package:learn_and_rise_final_progect/features/drawing_hub_screen/drawing_hub_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> with TickerProviderStateMixin {
  bool _isMainCardPressed = false;
  bool _isDrawingPressed = false;
  bool _isSurprisePressed = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF6FBFF),
      body: Stack(
        children: [

          /// خلفية الشاشة
          const Positioned.fill(
            child: _DashboardBackground(),
          ),

          SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: EdgeInsets.only(bottom: 40.h),
                child: Column(
                  children: [

                    const SizedBox(height: 10),

                    _buildHeader(),

                    SizedBox(height: 18.h),

                    _buildAdventurePathCard(),

                    SizedBox(height: 22.h),

                    _buildAnimatedMainCard(context),

                    SizedBox(height: 24.h),

                    _buildQuickActionsGrid(context),

                    SizedBox(height: 40.h),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final String userId = FirebaseAuth.instance.currentUser?.uid ?? '';
    if (userId.isEmpty) return _buildStaticHeader('assets/images/avatar.png', 'جوري');

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance.collection('users').doc(userId).snapshots(),
      builder: (context, snapshot) {
        String avatarAsset = 'assets/images/avatar.png';
        String displayName = 'جوري';
        if (snapshot.hasData && snapshot.data!.exists) {
          final data = snapshot.data!.data() as Map<String, dynamic>;
          if (data['avatarUrl'] != null && data['avatarUrl'].toString().isNotEmpty) {
            avatarAsset = data['avatarUrl'];
          }
          if (data['displayName'] != null && data['displayName'].toString().isNotEmpty) {
            displayName = data['displayName'];
          }
        }
        return _buildStaticHeader(avatarAsset, displayName);
      },
    );
  }

  Widget _buildStaticHeader(String avatarPath, String userName) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 15.h),
      child: Row(
        children: [
          Hero(
            tag: 'user_avatar',
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
              ),
              child: CircleAvatar(
                radius: 30.r,
                backgroundColor: Colors.white,
                backgroundImage: AssetImage(avatarPath),
              ),
            ),
          ),
          SizedBox(width: 15.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("مرحباً $userName! ✨",
                  style: TextStyle(fontSize: 22.sp, fontWeight: FontWeight.bold, fontFamily: 'Tajawal', color: Colors.black87)),
              Text("مستعدة لمغامرة اليوم؟",
                  style: TextStyle(color: Colors.grey[600], fontSize: 13.sp, fontFamily: 'Tajawal')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAdventurePathCard() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20.w),
      padding: EdgeInsets.all(20.r),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF8),
        borderRadius: BorderRadius.circular(35.r),
        border: Border.all(color: const Color(0xFFFFCC80).withOpacity(0.5), width: 2),
        boxShadow: [BoxShadow(color: Colors.orange.withOpacity(0.05), blurRadius: 15, offset: const Offset(0, 5))],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text("مغامرتك القادمة", style: TextStyle(fontFamily: 'Tajawal', fontSize: 18.sp, fontWeight: FontWeight.bold, color: Colors.orange[900])),
              SizedBox(width: 10.w),
              const Text("🚀", style: TextStyle(fontSize: 24)),
            ],
          ),
          SizedBox(height: 20.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildMapPoint("الأرقام", Icons.looks_one, true),
              _buildMapLine(),
              _buildMapPoint("الحروف", Icons.abc, false),
              _buildMapLine(),
              _buildMapPoint("الأشكال", Icons.category, false),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMapPoint(String label, IconData icon, bool isCompleted) {
    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          padding: EdgeInsets.all(8.r),
          decoration: BoxDecoration(
            color: isCompleted ? const Color(0xFF4CAF50) : Colors.white,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)],
          ),
          child: Icon(icon, color: isCompleted ? Colors.white : Colors.orange, size: 24.sp),
        ),
        SizedBox(height: 8.h),
        Text(label, style: TextStyle(fontSize: 12.sp, fontFamily: 'Tajawal', fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildMapLine() => Container(width: 25.w, height: 2.h, color: Colors.orange[200]);

  Widget _buildAnimatedMainCard(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isMainCardPressed = true),
      onTapUp: (_) => setState(() => _isMainCardPressed = false),
      onTapCancel: () => setState(() => _isMainCardPressed = false),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const HomeScreen())),
      child: AnimatedScale(
        scale: _isMainCardPressed ? 0.95 : 1.0,
        duration: const Duration(milliseconds: 100),
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 20.w),
          padding: EdgeInsets.symmetric(vertical: 25.h),
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color(0xFF75CEF3),
            borderRadius: BorderRadius.circular(45.r),
            border: Border.all(color: Colors.white, width: 4.w),
            boxShadow: [BoxShadow(color: const Color(0xFF75CEF3).withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))],
          ),
          child: Column(
            children: [
              Container(
                padding: EdgeInsets.all(15.r),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.3), shape: BoxShape.circle),
                child: Image.asset('assets/images/تنزيل.png', height: 80.h, errorBuilder: (context, error, stackTrace) => const Icon(Icons.star, size: 50, color: Colors.white)),
              ),
              SizedBox(height: 15.h),
              Text("ابدأ رحلتك التعليمية", style: TextStyle(color: const Color(0xFF0D47A1), fontSize: 24.sp, fontWeight: FontWeight.bold, fontFamily: 'Tajawal')),
              Text("استكشف عالماً من التحديات والمغامرات", style: TextStyle(color: Colors.white, fontSize: 13.sp, fontFamily: 'Tajawal')),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActionsGrid(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTapDown: (_) => setState(() => _isDrawingPressed = true),
              onTapUp: (_) => setState(() => _isDrawingPressed = false),
              onTapCancel: () => setState(() => _isDrawingPressed = false),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const DrawingHubScreen()),
                );
              },
              child: AnimatedScale(
                scale: _isDrawingPressed ? 0.92 : 1.0,
                duration: const Duration(milliseconds: 100),
                child: _buildCategoryCard("رسوماتي", "ارسم فكرتك", const Color(
                    0xFF34CC3A), 'assets/images/تنزيل (1).png'),
              ),
            ),
          ),
          SizedBox(width: 15.w),
          Expanded(
            child: GestureDetector(
              onTapDown: (_) => setState(() => _isSurprisePressed = true),
              onTapUp: (_) => setState(() => _isSurprisePressed = false),
              onTapCancel: () => setState(() => _isSurprisePressed = false),
              child: AnimatedScale(
                scale: _isSurprisePressed ? 0.92 : 1.0,
                duration: const Duration(milliseconds: 100),
                child: _buildCategoryCard("المفاجآت", "مكافأة جديدة", const Color(
                    0xE2FF9100), 'assets/images/hdia1.png'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(String title, String subtitle, Color color, String img) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 20.h, horizontal: 10.w),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(40.r),
        border: Border.all(color: Colors.white, width: 4.w),
        boxShadow: [BoxShadow(color: color.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 5))],
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(12.r),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.3), shape: BoxShape.circle),
            child: Image.asset(img, height: 50.h, errorBuilder: (context, error, stackTrace) => const Icon(Icons.category, color: Colors.white)),
          ),
          SizedBox(height: 12.h),
          Text(title, style: TextStyle(color: Colors.white, fontSize: 18.sp, fontWeight: FontWeight.bold, fontFamily: 'Tajawal')),
          SizedBox(height: 5.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.3), borderRadius: BorderRadius.circular(12.r)),
            child: Text(subtitle, style: TextStyle(color: Colors.white, fontSize: 11.sp, fontFamily: 'Tajawal')),
          ),
        ],
      ),
    );
  }
}

class _DashboardBackground extends StatelessWidget {
  const _DashboardBackground();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [

        Positioned(
          top: -40,
          right: -30,
          child: Container(
            width: 180,
            height: 180,
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(.08),
              shape: BoxShape.circle,
            ),
          ),
        ),

        Positioned(
          top: 170,
          left: -60,
          child: Container(
            width: 160,
            height: 160,
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(.07),
              shape: BoxShape.circle,
            ),
          ),
        ),

        Positioned(
          bottom: 100,
          right: -40,
          child: Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(.05),
              shape: BoxShape.circle,
            ),
          ),
        ),

        Positioned(
          top: 90,
          left: 30,
          child: Icon(
            Icons.auto_awesome,
            color: Colors.amber.withOpacity(.25),
            size: 22,
          ),
        ),

        Positioned(
          top: 250,
          right: 40,
          child: Icon(
            Icons.star_rounded,
            color: Colors.orange.withOpacity(.20),
            size: 18,
          ),
        ),

        Positioned(
          bottom: 180,
          left: 35,
          child: Icon(
            Icons.cloud,
            color: Colors.lightBlue.withOpacity(.20),
            size: 40,
          ),
        ),
      ],
    );
  }
}