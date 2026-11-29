import '../../../core/imports/common_imports.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/routing/route_arguments.dart';
import '../../../data/models/models.dart';
import '../../../data/services/app_progress_service.dart';
import '../../../data/services/content_service.dart';
import 'widget/path_node.dart';
import '../../word_challenge/view/word_challenge_screen.dart';


class ListOfHomeworksScreen extends StatelessWidget {
  const ListOfHomeworksScreen({super.key, required this.subject});
  final Subject subject;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.ghostWhite,
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: SafeArea(
          child: Column(
            children: [
              AppSizes.h16,
              CustomAppBar(title: 'قائمة الواجبات', onBackPressed: () => Navigator.pop(context)),
              Expanded(
                child: FutureBuilder<List<Homework>>(
                  future: ContentService().getHomeworks(subject.id),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState != ConnectionState.done) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final homeworks = snapshot.data ?? [];
                    homeworks.sort((a, b) {
                      int numA = int.tryParse(a.title.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
                      int numB = int.tryParse(b.title.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
                      return numA.compareTo(numB);
                    });

                    return ValueListenableBuilder<AppProgressSnapshot>(
                      valueListenable: AppProgressService.instance.progress,
                      builder: (context, progress, _) {
                        return SingleChildScrollView(
                          physics: const BouncingScrollPhysics(),
                          padding: EdgeInsets.only(bottom: 100.h),
                          child: _buildNodes(context, homeworks),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNodes(BuildContext context, List<Homework> homeworks) {
    return LayoutBuilder(builder: (context, constraints) {
      final double w = constraints.maxWidth;
      const double verticalSpacing = 180.0;
      return SizedBox(
        height: homeworks.length * verticalSpacing + 150,
        child: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: PathPainter())),
            ...List.generate(homeworks.length, (i) {
              final homework = homeworks[i];
              int currentNum = int.tryParse(homework.title.replaceAll(RegExp(r'[^0-9]'), '')) ?? (i + 1);
              final bool isCompleted = AppProgressService.instance.isHomeworkCompleted(homework.id);

              bool isLocked = false;
              if (currentNum > 1) {
                try {
                  final prev = homeworks.firstWhere((h) => (int.tryParse(h.title.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0) == currentNum - 1);
                  isLocked = !AppProgressService.instance.isHomeworkCompleted(prev.id);
                } catch (e) { isLocked = i > 0 && !AppProgressService.instance.isHomeworkCompleted(homeworks[i-1].id); }
              }

              return Positioned(
                bottom: i * verticalSpacing + 60,
                left: (i % 2 == 0) ? w * 0.62 : w * 0.18,
                child: GestureDetector(
                  onTap: isLocked ? null : () async {
                    if (currentNum == 2) {
                      await Navigator.push(context, MaterialPageRoute(builder: (c) => const WordChallengeScreen()));
                      await AppProgressService.instance.saveHomeworkProgress(homeworkId: homework.id, isCompleted: true);
                    } else {
                      final activity = await ContentService().getHomeworkActivity(homework);
                      final route = subject.id == 'math' ? AppRoutes.mathHomework : AppRoutes.arabicHomework;
                      Navigator.pushNamed(context, route, arguments: SolveFlowArgs(subject: subject, activity: activity));
                    }
                  },
                  child: PathNode(
                    label: '$currentNum',
                    isLocked: isLocked,
                    color: isLocked ? AppColors.gray7 : (isCompleted ? AppColors.green5 : AppColors.orange5),
                    ringColor: isLocked ? AppColors.gray6 : AppColors.green6,
                    isActive: !isLocked && !isCompleted,
                  ),
                ),
              );
            }),
          ],
        ),
      );
    });
  }
}