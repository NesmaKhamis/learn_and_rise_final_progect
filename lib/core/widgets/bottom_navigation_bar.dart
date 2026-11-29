import '../imports/common_imports.dart';
import '../../features/dashboard_screen/dashboard_screen.dart';

class BottomNavigationBarScreen extends StatefulWidget {
  const BottomNavigationBarScreen({super.key});

  @override
  State<BottomNavigationBarScreen> createState() => _BottomNavigationBarScreenState();
}

class _BottomNavigationBarScreenState extends State<BottomNavigationBarScreen> {
  // نبدأ بـ 3 عشان يفتح على الداشبورد فوراً
  int _currentIndex = 3;

  final List<Widget> _screens = [
    const ProfileScreen(),        // Index 0
    const ChallengesScreen(),     // Index 1
    const LevelSelectionScreen(),  // Index 2
    const DashboardScreen(),       // Index 3 (الداشبورد / هوم)
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true, // يخلي المحتوى يظهر خلف انحناءات الشريط
      backgroundColor: const Color(0xFFF8F9FE), // يمنع ظهور خلفية سوداء خلف الشريط
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: CustomBottomNavBar(
        selectedIndex: _currentIndex,
        onItemSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
      ),
    );
  }
}

// الكود الخاص بكِ مع تعديلات بسيطة للربط
class CustomBottomNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onItemSelected;

  const CustomBottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 85.h,
      margin: EdgeInsets.only(bottom: 15.h, left: 15.w, right: 15.w),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: AppColors.orange.withOpacity(0.2), width: 1.5),
        borderRadius: BorderRadius.circular(35.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          // تأكدي أن كل أيقونة مرتبطة بالـ Index الصحيح في قائمة _screens
          _NavBarItem(
            icon: Icons.home_rounded,
            isActive: selectedIndex == 3,
            onTap: () => onItemSelected(3),
          ),
          _NavBarItem(
            icon: Icons.trending_up_rounded,
            isActive: selectedIndex == 2,
            onTap: () => onItemSelected(2),
          ),
          _NavBarItem(
            icon: Icons.extension_outlined,
            isActive: selectedIndex == 1,
            onTap: () => onItemSelected(1),
          ),
          _NavBarItem(
            icon: Icons.person_outline_rounded,
            isActive: selectedIndex == 0,
            onTap: () => onItemSelected(0),
          ),
        ],
      ),
    );
  }
}

class _NavBarItem extends StatelessWidget {
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;

  const _NavBarItem({required this.icon, required this.isActive, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 30.sp,
            color: isActive ? AppColors.orange : Colors.black45,
          ),
          SizedBox(height: 5.h),
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: 3.5.h,
            width: isActive ? 20.w : 0,
            decoration: BoxDecoration(
              color: AppColors.orange,
              borderRadius: BorderRadius.circular(10.r),
            ),
          )
        ],
      ),
    );
  }
}