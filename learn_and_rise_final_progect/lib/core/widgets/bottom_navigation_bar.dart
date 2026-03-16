import '../imports/common_imports.dart';
class BottomNavigationBarScreen extends StatefulWidget {
  const BottomNavigationBarScreen({super.key});

  @override
  State<BottomNavigationBarScreen> createState() => _BottomNavigationBarScreenState();
}

class _BottomNavigationBarScreenState extends State<BottomNavigationBarScreen> {
  int _currentIndex = 3;

  final List<Widget> _screens = [
    ProfileScreen(),
    ChallengesScreen(),
    LevelSelectionScreen(),
    HomeScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
      height: 88.h,
      decoration: BoxDecoration(
        color: AppColors.white,
        border:  Border(
          top: BorderSide(color:AppColors.orange, width: 2.0.w),
        ),
        borderRadius:  BorderRadius.only(
          topLeft: Radius.circular(25.0.r),
          topRight: Radius.circular(25.0.r),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 15.r,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavBarItem(
            icon: Icons.home_rounded,
            isActive: selectedIndex == 3,
            activeColor: AppColors.orange,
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
  final Color? activeColor;
  final VoidCallback onTap;

  const _NavBarItem({
    required this.icon,
    required this.isActive,
    required this.onTap,
    this.activeColor,
  });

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
            color: isActive
                ? (activeColor ?? AppColors.orange)
                : Colors.black.withValues(alpha: 0.6),
          ),
          AppSizes.h5,
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 4.0.h,
            width: isActive ? 20.w : 0.w,
            decoration: BoxDecoration(
              color: isActive ? (activeColor ?? AppColors.orange) : Colors.transparent,
              borderRadius: BorderRadius.circular(10.r),
            ),
          ),
        ],
      ),
    );
  }
}