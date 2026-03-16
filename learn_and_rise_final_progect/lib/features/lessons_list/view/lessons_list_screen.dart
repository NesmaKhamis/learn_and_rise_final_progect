import '../../../core/imports/common_imports.dart';
class LessonsListScreen extends StatelessWidget {
  const LessonsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:  AppColors.ghostWhite,
      body: SafeArea(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            children: [
              AppSizes.h16,
              CustomAppBar(
                title: 'قائمة الدروس',
                onBackPressed: () {
                },
                actions: [],
              ),
              AppSizes.h20,
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18.0),
                child: buildSearchBar(),
              ),
              AppSizes.h10,
              Expanded(
                child: ListView(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  physics: const BouncingScrollPhysics(),
                  children: [
                    AppSizes.h20,
                    const ProgressCard(),
                    AppSizes.h20,
                    buildSectionHeader(),
                    AppSizes.h16,
                    const LessonCard(
                      title: 'درس الجمع خطوة بخطوة',
                      description: 'نتعلم كيف نجمع الأعداد معاً بطريقة ممتعة وبسيطة باستخدام الصور والأمثلة السهلة.',
                      imagePath: AppImagesConstants.addMath,
                    ),
                    const LessonCard(
                      title: 'درس الطرح خطوة بخطوة',
                      description: 'نتعلم كيف نطرح الأعداد معاً بطريقة ممتعة وبسيطة باستخدام الصور والأمثلة السهلة.',
                      imagePath: AppImagesConstants.subMath,
                    ),
                    const LessonCard(
                      title: 'درس الضرب خطوة بخطوة',
                      description: 'نتعلم كيف نضرب الأعداد معاً بطريقة ممتعة وبسيطة باستخدام الصور والأمثلة السهلة.',
                      imagePath: AppImagesConstants.mulMath,
                    ),
                    const LessonCard(
                      title: 'درس القسمة خطوة بخطوة',
                      description: 'نتعلم كيف نقسم الأعداد معاً بطريقة ممتعة وبسيطة باستخدام الصور والأمثلة السهلة.',
                      imagePath: AppImagesConstants.divMath,
                    ),
                    AppSizes.h20,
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