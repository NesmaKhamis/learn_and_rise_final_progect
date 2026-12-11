import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:learn_and_rise_final_progect/core/imports/common_imports.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/routing/route_arguments.dart';
import '../../../core/widgets/student_avatar.dart';
import '../../../data/models/quiz_question.dart';
import '../../../data/models/solve_activity.dart';
import '../../../data/services/app_progress_service.dart'; // مهم جداً

class ArabicHomeWorkScreen extends StatefulWidget {
  const ArabicHomeWorkScreen({super.key, required this.args});
  final SolveFlowArgs args;

  @override
  State<ArabicHomeWorkScreen> createState() => _ArabicHomeWorkScreenState();
}

class _ArabicHomeWorkScreenState extends State<ArabicHomeWorkScreen> {
  int _answeredCount = 0;
  int _totalCount = 0;
  List<String> _shuffledLetters = [];

  @override
  void initState() {
    super.initState();
    _prepareData();
  }

  void _prepareData() {
    final questions = widget.args.activity.questions;

    // The four exercises below are built around these exact letters; if
    // the activity questions are missing/blank (offline seed data), fall
    // back to them instead of an unusable/empty letter bank.
    const List<String> expectedLetters = <String>['ق', 'ق', 'ل', 'د'];
    final List<String> fromQuestions = questions
        .map((QuizQuestion question) => question.correctAnswer.trim())
        .where((String answer) => answer.isNotEmpty)
        .toList();
    final List<String> sortedFromQuestions = List<String>.from(fromQuestions)
      ..sort();
    final List<String> sortedExpected = List<String>.from(expectedLetters)
      ..sort();

    // Always copy: shuffling a const list throws UnsupportedError.
    final List<String> letters = List<String>.from(
      sortedFromQuestions.join() == sortedExpected.join()
          ? fromQuestions
          : expectedLetters,
    );

    _totalCount = letters.length;
    letters.shuffle();
    _shuffledLetters = List.from(letters);
  }

  void _onItemAnswered(String letter) {
    setState(() {
      _answeredCount++;
      _shuffledLetters.remove(letter);
    });
  }

  bool get _allAnswered => _answeredCount >= _totalCount;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: Column(
          children: [
            _buildDashboardStyleHeader(),
            _buildInstructionSection(),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 10.h,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ExerciseItem(
                        answerLabel: 'ق',
                        blankSuffix: 'طـة',
                        imagePath: AppImagesConstants.cat,
                        borderColor: AppColors.orange,
                        onAnswered: () => _onItemAnswered('ق'),
                      ),
                      ExerciseItem(
                        answerLabel: 'ق',
                        blankPrefix: 'بطريـ',
                        imagePath: AppImagesConstants.penguin,
                        borderColor: AppColors.green,
                        onAnswered: () => _onItemAnswered('ق'),
                      ),
                      ExerciseItem(
                        answerLabel: 'ل',
                        blankPrefix: 'نحـ',
                        blankSuffix: 'ـة',
                        imagePath: AppImagesConstants.bee,
                        borderColor: AppColors.yellow,
                        onAnswered: () => _onItemAnswered('ل'),
                      ),
                      ExerciseItem(
                        answerLabel: 'د',
                        blankPrefix: 'ضفـ',
                        blankSuffix: 'ع',
                        imagePath: AppImagesConstants.frog,
                        borderColor: AppColors.green,
                        onAnswered: () => _onItemAnswered('د'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (_shuffledLetters.isNotEmpty) _buildLettersBank(),
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 20.h),
              child: AnimatedOpacity(
                duration: const Duration(milliseconds: 300),
                opacity: _allAnswered ? 1.0 : 0.4,
                child: SizedBox(
                  width: double.infinity,
                  height: 56.h,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.orange,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                      elevation: 0,
                    ),
                    onPressed: _allAnswered
                        ? () async {
                            // Capture the navigator before the async gap so the
                            // context is never used across it.
                            final NavigatorState navigator = Navigator.of(
                              context,
                            );

                            // حفظ التقدم لفتح السؤال التالي (with real award)
                            await AppProgressService.instance
                                .saveHomeworkProgress(
                                  homeworkId: widget.args.activity.id,
                                  isCompleted: true,
                                  points: _answeredCount * 10,
                                  stars: 3,
                                  subjectId: widget.args.subject.id,
                                );

                            if (!mounted) return;

                            navigator.pushReplacementNamed(
                              AppRoutes.completion,
                              arguments: SolveResultArgs(
                                subject: widget.args.subject,
                                result: SolveResult(
                                  activity: widget.args.activity,
                                  correctAnswers: _answeredCount,
                                  totalQuestions: _totalCount,
                                  earnedPoints: _answeredCount * 10,
                                  earnedStars: 3,
                                ),
                              ),
                            );
                          }
                        : null,
                    child: Text(
                      'إنهاء الواجب',
                      style: TextStyle(
                        fontSize: 18.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Tajawal',
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // الـ Widgets المساعدة (Header, Instruction, LettersBank)
  /// Null-safe user stream keyed by the active session id. Previously this
  /// used `doc('')` for Firestore-student sessions (no Firebase Auth user),
  /// which throws and red-screens the first Arabic homework.
  Stream<DocumentSnapshot>? _userStream() {
    final String userId = AppProgressService.instance.effectiveUserId ?? '';
    if (userId.isEmpty) return null;
    try {
      return FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .snapshots();
    } catch (_) {
      return null;
    }
  }

  Widget _buildDashboardStyleHeader() {
    final AppProgressService service = AppProgressService.instance;
    return StreamBuilder<DocumentSnapshot>(
      stream: _userStream(),
      builder: (context, snapshot) {
        // StudentAvatar prefers the live session selection; fallback is
        // only the Firestore profile avatar (empty = clean icon).
        String avatarAsset = '';
        String displayName = service.activeStudentDisplayName;
        if (snapshot.hasData && snapshot.data!.exists) {
          final data = snapshot.data!.data() as Map<String, dynamic>;
          if (service.sessionAvatar.value.isEmpty &&
              data['avatarUrl'] != null &&
              data['avatarUrl'].toString().isNotEmpty) {
            avatarAsset = data['avatarUrl'].toString();
          }
          if (data['displayName'] != null &&
              data['displayName'].toString().isNotEmpty) {
            displayName = data['displayName'].toString();
          }
        }
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 15.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            textDirection: TextDirection.rtl,
            children: [
              StudentAvatar(size: 56.r, fallbackPath: avatarAsset),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "مرحباً $displayName! ✨",
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 20.sp,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Tajawal',
                        color: Colors.black87,
                      ),
                    ),
                    Text(
                      "مستعدة لمغامرة اليوم؟",
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12.sp,
                        fontFamily: 'Tajawal',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInstructionSection() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        textDirection: TextDirection.rtl,
        children: [
          Image.asset(
            'assets/images/boy_character.png',
            width: 60.w,
            errorBuilder: (c, e, s) => const Icon(Icons.person),
          ),
          SizedBox(width: 10.w),
          Flexible(
            child: Text(
              'هيا بنا نبحث عن الحروف المفقودة',
              style: TextStyle(
                fontSize: 17.sp,
                color: AppColors.orange,
                fontWeight: FontWeight.bold,
                fontFamily: 'Tajawal',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLettersBank() {
    return Container(
      padding: EdgeInsets.all(16.r),
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: BoxDecoration(
        color: AppColors.archColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(24.r),
      ),
      child: Wrap(
        spacing: 15.w,
        runSpacing: 15.h,
        alignment: WrapAlignment.center,
        children: _shuffledLetters
            .map(
              (char) => Draggable<String>(
                data: char,
                feedback: _buildLetterBox(char),
                childWhenDragging: Opacity(
                  opacity: 0.3,
                  child: _buildLetterBox(char),
                ),
                child: _buildLetterBox(char),
              ),
            )
            .toList(),
      ),
    );
  }

  Widget _buildLetterBox(String label) {
    return Material(
      color: Colors.transparent,
      child: Container(
        width: 54.w,
        height: 54.w,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6.r)],
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 24.sp,
            fontWeight: FontWeight.bold,
            color: AppColors.black,
          ),
        ),
      ),
    );
  }
}
