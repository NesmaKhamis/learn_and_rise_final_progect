import '../../../core/imports/common_imports.dart';

class ListOfHomeworksScreen extends StatelessWidget {
  const ListOfHomeworksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:  AppColors.ghostWhite,
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: SafeArea(
          child: Column(
            children: [
              AppSizes.h16,
              CustomAppBar(
                title: 'قائمة الواجبات',
                onBackPressed: () {
                },
                actions: [],
              ),
              Expanded(
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: PathPainter(),
                      ),
                    ),
                    buildDecorations(),
                    buildNodes(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}



