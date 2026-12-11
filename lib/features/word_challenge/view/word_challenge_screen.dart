import 'package:learn_and_rise_final_progect/core/imports/common_imports.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/routing/route_arguments.dart';
import '../../../core/widgets/student_avatar.dart';
import '../../../data/models/solve_activity.dart';
import '../../../data/models/subject.dart';
import '../../../data/services/app_progress_service.dart';

class WordChallengeScreen extends StatefulWidget {
  const WordChallengeScreen({super.key});

  @override
  State<WordChallengeScreen> createState() => _WordChallengeScreenState();
}

class _WordChallengeScreenState extends State<WordChallengeScreen> {
  List<String> formedWords = ["", "", "", "", "", ""];

  final List<Map<String, dynamic>> cloudLetters = [
    {'char': 'س', 'color': const Color(0xFFB39DDB)},
    {'char': 'ا', 'color': const Color(0xFFF8D5AC)},
    {'char': 'ت', 'color': const Color(0xFFF48FB1)},
    {'char': 'خ', 'color': const Color(0xFFFFEB3B)},
    {'char': 'د', 'color': const Color(0xFF81D4FA)},
    {'char': 'م', 'color': const Color(0xFF9C27B0)},
    {'char': 'ر', 'color': const Color(0xFF81C784)},
    {'char': 'ن', 'color': const Color(0xFFFFD54F)},
  ];

  @override
  Widget build(BuildContext context) {
    bool canFinish = formedWords.where((w) => w.length >= 2).length >= 2;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Stack(
          children: [
            const BackgroundDecorations(),
            SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.screenPadding,
                vertical: 10.h,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppSizes.h10,
                  buildTopProfileBar(
                    leading: IconButton(
                      icon: const AppArrowIcon(
                        direction: AppArrowDirection.back,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                  AppSizes.h20,
                  _buildHeaderInfo(),
                  _buildLettersCloud(),
                  AppSizes.h20,
                  _buildTrainWagons(),
                  AppSizes.h20,
                  _buildProgressBar(),
                  AppSizes.h20,
                  _buildFinishButton(canFinish),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderInfo() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Expanded(
          child: Text(
            'كوّن أكبر عدد من الكلمات',
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.w900,
              color: AppColors.black,
            ),
          ),
        ),
        SizedBox(width: 8.w),
        // The student's selected character (reactive session avatar).
        StudentAvatar(size: 56.r),
      ],
    );
  }

  Widget _buildLettersCloud() {
    return Wrap(
      spacing: 15.w,
      runSpacing: 15.h,
      alignment: WrapAlignment.center,
      children: cloudLetters.map((letter) {
        return Draggable<String>(
          data: letter['char'],
          feedback: _buildLetterTile(
            letter['char'],
            letter['color'],
            isFeedback: true,
          ),
          childWhenDragging: _buildLetterTile(letter['char'], letter['color']),
          child: _buildLetterTile(letter['char'], letter['color']),
        );
      }).toList(),
    );
  }

  Widget _buildLetterTile(String char, Color color, {bool isFeedback = false}) {
    return Material(
      color: Colors.transparent,
      child: Container(
        width: 55.r,
        height: 55.r,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [
            if (isFeedback)
              const BoxShadow(color: Colors.black26, blurRadius: 10),
          ],
        ),
        child: Center(
          child: Text(
            char,
            style: TextStyle(
              fontSize: 26.sp,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTrainWagons() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 2.4,
        crossAxisSpacing: 15.w,
        mainAxisSpacing: 15.h,
      ),
      itemCount: 6,
      itemBuilder: (context, index) {
        final String word = formedWords[index];
        final bool isComplete = word.length >= 2;
        final bool hasPartialWord = word.isNotEmpty && !isComplete;

        return DragTarget<String>(
          onAcceptWithDetails: (DragTargetDetails<String> details) {
            setState(() => formedWords[index] += details.data);
          },
          builder: (context, candidateData, rejectedData) {
            // إضافة ميزة النقر للمسح هنا
            return GestureDetector(
              onTap: () {
                if (formedWords[index].isNotEmpty) {
                  setState(
                    () => formedWords[index] = "",
                  ); // مسح الكلمة ليعيد الكتابة
                }
              },
              child: Container(
                decoration: BoxDecoration(
                  color: isComplete
                      ? AppColors.green.withValues(alpha: 0.12)
                      : hasPartialWord
                      ? AppColors.orange.withValues(alpha: 0.12)
                      : AppColors.ghostWhite2,
                  borderRadius: BorderRadius.circular(15.r),
                  border: Border.all(
                    color: isComplete
                        ? AppColors.green
                        : hasPartialWord
                        ? AppColors.orange
                        : AppColors.gray2,
                    width: 1.5,
                  ),
                ),
                child: Center(
                  child: FittedBox(
                    child: Padding(
                      padding: EdgeInsets.all(8.r),
                      child: Text(
                        word.isEmpty ? "اسحب هنا" : word,
                        style: TextStyle(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.bold,
                          color: isComplete
                              ? AppColors.green2
                              : word.isEmpty
                              ? Colors.grey
                              : AppColors.black,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildProgressBar() {
    final int completed = formedWords
        .where((String word) => word.length >= 2)
        .length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
          child: LinearProgressIndicator(
            value: completed / formedWords.length,
            minHeight: 10.h,
            backgroundColor: AppColors.ghostWhite4,
            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.orange10),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Align(
          alignment: Alignment.centerRight,
          child: Text(
            'كوّنت ${toArabic('$completed')} من ${toArabic('${formedWords.length}')} كلمات',
            style: TextStyle(
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.gray3,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFinishButton(bool active) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: active ? AppColors.orange : Colors.grey,
        minimumSize: Size(double.infinity, 55.h),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15.r),
        ),
      ),
      onPressed: active
          ? () async {
              final int count = formedWords
                  .where((String word) => word.length >= 2)
                  .length;

              // Award real points/stars (best-score rule prevents doubles).
              await AppProgressService.instance.saveHomeworkProgress(
                homeworkId: "word_challenge_1",
                isCompleted: true,
                points: count * 10,
                stars: count >= 4 ? 3 : 2,
                subjectId: 'arabic',
              );

              if (!mounted) return;

              Navigator.pushReplacementNamed(
                context,
                AppRoutes.completion,
                arguments: SolveResultArgs(
                  subject: Subject(
                    id: 'arabic',
                    title: 'اللغة العربية',
                    imageUrl: '',
                    description: '',
                    grade: '',
                    order: 1,
                    isActive: true,
                  ),
                  result: SolveResult(
                    activity: SolveActivity(
                      id: "word_challenge_1",
                      title: "تحدي الكلمات",
                      description: "تكوين الكلمات من الحروف المبعثرة",
                      type: SolveActivityType.homework,
                      questions: const [],
                      pointsReward: 50,
                      starsReward: 3,
                    ),
                    correctAnswers: count,
                    totalQuestions: 6,
                    earnedPoints: count * 10,
                    earnedStars: count >= 4 ? 3 : 2,
                  ),
                ),
              );
            }
          : null,
      child: const Text(
        'إنهاء الواجب',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
    );
  }
}
