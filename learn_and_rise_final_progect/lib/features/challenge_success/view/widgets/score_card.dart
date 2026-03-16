import '../../../../core/imports/common_imports.dart';

class ScoreCard extends StatelessWidget {
  const ScoreCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      decoration: BoxDecoration(
        color: const Color(0xFFFBFAFF),
        borderRadius: BorderRadius.circular(40.r),
        border: Border.all(color: const Color(0xFFF58220), width: 1.5.w),
      ),
      child: Row(
        children: [
          Expanded(child: _buildScoreItem('المرتبة', '1#')),
          Container(height: 50.h, width: 1.5.w, color: const Color(0xFFEEEEEE)),
          Expanded(child: _buildScoreItem('النقاط', '1,250')),
        ],
      ),
    );
  }

  Widget _buildScoreItem(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 18.sp, color: const Color(0xFF9E9E9E), fontWeight: FontWeight.bold),
        ),
        Text(
          value,
          style: TextStyle(fontSize: 32.sp, color: const Color(0xFF1A1A1A), fontWeight: FontWeight.w900),
        ),
      ],
    );
  }
}