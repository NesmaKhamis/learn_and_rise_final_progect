import '../../../../core/imports/common_imports.dart';

class ActionLongButton extends StatelessWidget {
  final String label;
  final IconData icon;
  const ActionLongButton({super.key, required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50.h,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(35.r),
        border: Border.all(color: const Color(0xFF4D4D4D), width: 1.2.w),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 20.sp, fontWeight: FontWeight.w800, color: const Color(0xFF1A1A1A)),
          ),
          SizedBox(width: 10.w),
          Icon(icon, size: 26.sp, color: const Color(0xFF1A1A1A)),
        ],
      ),
    );
  }
}