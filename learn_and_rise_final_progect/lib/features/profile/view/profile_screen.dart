
import '../../../core/imports/common_imports.dart';
import '../../my_profile/view/my_profile_screen.dart';


class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.white,
        body: Stack(
          children: [
            const Positioned.fill(
              child: StarBackground(),
            ),
            SafeArea(
              child: Column(
                children: [
                  AppSizes.h20,
                  Center(
                    child: Image.asset(
                      AppImagesConstants.childrenReading,
                      height: 110.h,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) =>
                      const SizedBox(height: 110, child: Icon(Icons.school, size: 80, color: AppColors.orange)),
                    ),
                  ),
                  AppSizes.h15,
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(0xFFD1D1D1),
                            width: 1.2,
                          ),
                        ),
                        child: Column(
                          children:  [
                            AppSizes.h10,
                            MenuTile(
                              title: 'ملفي الشخصي',
                              icon: Icons.person_outline_rounded, onTap: () {

                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (context) => MyProfileScreen()),
                              );
                            },

                            ),
                            MenuTile(
                              title: 'اعدادات التطبيق',
                              icon: Icons.settings_outlined, onTap: () {  },
                            ),
                            MenuTile(
                              title: 'شارك التطبيق',
                              icon: Icons.share_outlined, onTap: () {  },
                            ),
                            MenuTile(
                              title: 'التقييم للتطبيق',
                              icon: Icons.star_border_rounded, onTap: () {  },
                            ),
                            MenuTile(
                              title: 'تسجيل الخروج',
                              icon: Icons.logout_outlined, onTap: () {  },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  AppSizes.h20,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}





