import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../imports/common_imports.dart';

class HeaderSection extends StatelessWidget {
  const HeaderSection({super.key});

  @override
  Widget build(BuildContext context) {
    // الحصول على الـ ID الخاص بالمستخدم الحالي
    final String userId = FirebaseAuth.instance.currentUser?.uid ?? '';

    return StreamBuilder<DocumentSnapshot>(
      // مراقبة مستند المستخدم في Firestore بشكل لحظي
      stream: FirebaseFirestore.instance.collection('users').doc(userId).snapshots(),
      builder: (context, snapshot) {

        // قيم افتراضية تظهر في حال لم تكتمل البيانات بعد أو حدث خطأ
        String avatarAsset = AppImagesConstants.avatar;
        String displayName = 'جوري محمد';

        if (snapshot.hasData && snapshot.data!.exists) {
          final data = snapshot.data!.data() as Map<String, dynamic>;

          // التأكد من جلب رابط الصورة (avatarUrl) والاسم (displayName)
          if (data['avatarUrl'] != null && data['avatarUrl'].toString().isNotEmpty) {
            avatarAsset = data['avatarUrl'];
          }
          if (data['displayName'] != null && data['displayName'].toString().isNotEmpty) {
            displayName = data['displayName'];
          }
        }

        return Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFF8BC34A).withOpacity(0.5), // لون أخضر خفيف ليناسب التصميم
                  width: 2,
                ),
              ),
              child: CircleAvatar(
                radius: 30.r,
                backgroundColor: Colors.white,
                // عرض صورة البطل التي اختارها الطالب
                backgroundImage: AssetImage(avatarAsset),
              ),
            ),
            AppSizes.w10,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                PrimaryText(
                  'أهلاً بك $displayName!', // عرض اسم الطالب المعدل
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.black,
                  heightText: 1.2.h,
                ),
                Text(
                  'المستوى 1',
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.black,
                    fontFamily: 'Cairo', // لضمان ظهور النص العربي بشكل جميل
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}