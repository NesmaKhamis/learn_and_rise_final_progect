import '../../core/constants/app_images.dart';
import '../../core/grade/student_grade.dart';
import '../models/models.dart';

/// Bundled, grade-scoped curriculum catalog.
///
/// This is the single source for the distinct per-grade content served to
/// `grade_1`, `grade_2` and `grade_3` when Firestore has no matching
/// documents (offline first launch, or a database seeded before per-grade
/// content existed). The same catalog is written to Firestore by
/// `FirestoreSeedService`, so online and offline content stay identical.
///
/// Every (subject, grade) pair has its own lessons, homeworks and questions —
/// lesson/homework titles never repeat across grades — while the UI that
/// renders them is shared unchanged.
class GradeCurriculum {
  GradeCurriculum._();

  static const List<String> subjectIds = <String>[
    'arabic',
    'math',
    'science',
    'english',
  ];

  static String _grade(Object? gradeId) =>
      StudentGrade.normalizeGradeId(gradeId) ?? StudentGrade.grade1Id;

  static String _subject(String subjectId) {
    final String id = subjectId.trim().toLowerCase();
    return subjectIds.contains(id) ? id : '';
  }

  static String _key(String grade, String subject) => '${grade}_$subject';

  // ---------------------------------------------------------------------------
  // Subjects (shared catalogue; the grade is the student's context)
  // ---------------------------------------------------------------------------

  static List<Subject> subjectsForGrade(String gradeId) {
    final String grade = _grade(gradeId);
    final Map<String, String> descriptions = _subjectDescriptions[grade]!;
    final Map<String, String> titles = _subjectTitles;
    return subjectIds.map((String id) {
      return Subject(
        id: id,
        title: titles[id]!,
        description: descriptions[id]!,
        grade: grade,
        order: subjectIds.indexOf(id) + 1,
        isActive: true,
        imageUrl: _subjectImage(id),
      );
    }).toList();
  }

  static String? _subjectImage(String subjectId) {
    switch (subjectId) {
      case 'arabic':
        return AppImagesConstants.arabic;
      case 'math':
        return AppImagesConstants.math;
      case 'science':
        return AppImagesConstants.science;
      case 'english':
        return AppImagesConstants.english;
      default:
        return null;
    }
  }

  static const Map<String, String> _subjectTitles = <String, String>{
    'arabic': 'اللغة العربية',
    'math': 'الرياضيات',
    'science': 'العلوم',
    'english': 'English',
  };

  static const Map<String, Map<String, String>> _subjectDescriptions =
      <String, Map<String, String>>{
        StudentGrade.grade1Id: <String, String>{
          'arabic': 'الحروف الأبجدية والكلمات الأولى بأصوات ممتعة.',
          'math': 'العدّ والجمع والطرح حتى ١٠ بمكعبات ملونة.',
          'science': 'حواسي الخمس والحيوانات والنباتات من حولي.',
          'english': 'Letters A–C, colors, and my body words.',
        },
        StudentGrade.grade2Id: <String, String>{
          'arabic': 'الحركات والمدود وقراءة جمل قصيرة بثقة.',
          'math': 'الجمع والطرح حتى ١٠٠ والقياس والضرب الأول.',
          'science': 'دورة حياة الفراشة والمواد ومصادر الضوء.',
          'english': 'Numbers, days, animals, and simple sentences.',
        },
        StudentGrade.grade3Id: <String, String>{
          'arabic': 'ال القمرية والشمسية والهمزات وعلامات الترقيم.',
          'math': 'الضرب والقسمة والكسور والمحيط بطريقة ذكية.',
          'science': 'دورة الماء والنظام الشمسي وتغيّرات المادة.',
          'english': 'Family, classroom words, and describing things.',
        },
      };

  // ---------------------------------------------------------------------------
  // Lessons
  // ---------------------------------------------------------------------------

  static List<Lesson> lessonsForGrade(String subjectId, String gradeId) {
    final String subject = _subject(subjectId);
    final String grade = _grade(gradeId);
    if (subject.isEmpty) return const <Lesson>[];
    final List<_LessonSpec> specs = <_LessonSpec>[
      ...(_lessons[_key(grade, subject)] ?? const <_LessonSpec>[]),
      ...(_extraLessons[_key(grade, subject)] ?? const <_LessonSpec>[]),
      ...(_grade3MoreLessons[_key(grade, subject)] ?? const <_LessonSpec>[]),
    ];
    return <Lesson>[
      for (int i = 0; i < specs.length; i++)
        Lesson(
          id: '${subject}_${grade}_lesson_${i + 1}',
          subjectId: subject,
          grade: grade,
          title: specs[i].title,
          description: specs[i].description,
          order: i + 1,
          durationMinutes: specs[i].minutes,
          isLocked: i > 0,
          imageUrl: _subjectImage(subject),
        ),
    ];
  }

  static List<Lesson> get allLessons => <Lesson>[
    for (final String grade in <String>[
      StudentGrade.grade1Id,
      StudentGrade.grade2Id,
      StudentGrade.grade3Id,
    ])
      for (final String subject in subjectIds)
        ...lessonsForGrade(subject, grade),
  ];

  // ---------------------------------------------------------------------------
  // Homeworks
  // ---------------------------------------------------------------------------

  static List<Homework> homeworksForGrade(String subjectId, String gradeId) {
    final String subject = _subject(subjectId);
    final String grade = _grade(gradeId);
    if (subject.isEmpty) return const <Homework>[];
    final List<_HomeworkSpec> specs = _homeworkSpecs(subject, grade);
    return <Homework>[
      for (int i = 0; i < specs.length; i++)
        Homework(
          id: '${subject}_${grade}_hw${i + 1}',
          subjectId: subject,
          grade: grade,
          order: i + 1,
          title: specs[i].title,
          description: specs[i].description,
          type: 'multiple_choice',
          questionsCount: specs[i].questions.length,
          pointsReward: 50 + i * 10,
          isLocked: i > 0,
        ),
    ];
  }

  static List<Homework> get allHomeworks => <Homework>[
    for (final String grade in <String>[
      StudentGrade.grade1Id,
      StudentGrade.grade2Id,
      StudentGrade.grade3Id,
    ])
      for (final String subject in subjectIds)
        ...homeworksForGrade(subject, grade),
  ];

  // ---------------------------------------------------------------------------
  // Challenges & quiz questions (derived from the grade's own homework specs,
  // so they are automatically distinct per grade too)
  // ---------------------------------------------------------------------------

  static List<Challenge> challengesForGrade(String subjectId, String gradeId) {
    final String subject = _subject(subjectId);
    final String grade = _grade(gradeId);
    if (subject.isEmpty) return const <Challenge>[];
    final String key = _key(grade, subject);
    final List<String> titles = <String>[
      if (_challengeTitles[key] != null) _challengeTitles[key]!,
      ...(_extraChallengeTitles[key] ?? const <String>[]),
      ...(_grade3MoreChallengeTitles[key] ?? const <String>[]),
    ];
    final List<String> effectiveTitles = titles.isEmpty
        ? const <String>['تحدي الأبطال']
        : titles;
    return <Challenge>[
      for (int i = 0; i < effectiveTitles.length; i++)
        Challenge(
          id: '${subject}_${grade}_challenge${i + 1}',
          subjectId: subject,
          grade: grade,
          title: effectiveTitles[i],
          description:
              'أجب عن أسئلة ${_subjectTitles[subject]} الخاصة بصفك '
              'لتربح النقاط والنجوم.',
          pointsReward: 70 + i * 10,
          starsReward: 4,
          difficulty: grade == StudentGrade.grade3Id ? 'hard' : 'medium',
          isActive: true,
        ),
    ];
  }

  static List<Challenge> get allChallenges => <Challenge>[
    for (final String grade in <String>[
      StudentGrade.grade1Id,
      StudentGrade.grade2Id,
      StudentGrade.grade3Id,
    ])
      for (final String subject in subjectIds)
        ...challengesForGrade(subject, grade),
  ];

  /// Questions for a homework/challenge activity id from this catalog.
  static List<QuizQuestion> questionsForActivity(
    String parentId,
    String parentType, {
    String? gradeId,
    String? subjectId,
  }) {
    final String type = parentType.toLowerCase();
    if (type == 'homework') {
      final Homework? homework = allHomeworks
          .where((Homework item) => item.id == parentId)
          .firstOrNull;
      if (homework == null) return const <QuizQuestion>[];
      return _questionsFor(
        homework.id,
        homework.subjectId,
        homework.grade,
        _specsFor(homework.subjectId, homework.grade, homework.order - 1),
        parentType: 'homework',
      );
    }
    if (type == 'challenge') {
      final Challenge? challenge = allChallenges
          .where((Challenge item) => item.id == parentId)
          .firstOrNull;
      if (challenge == null) return const <QuizQuestion>[];
      // Challenge N draws its questions from homework N, so expanded
      // challenge lists stay distinct from one another.
      final RegExpMatch? match = RegExp(
        r'challenge(\d+)$',
      ).firstMatch(parentId);
      final int challengeIndex = (int.tryParse(match?.group(1) ?? '') ?? 1) - 1;
      return _questionsFor(
        challenge.id,
        challenge.subjectId,
        challenge.grade,
        _specsFor(challenge.subjectId, challenge.grade, challengeIndex),
        parentType: 'challenge',
      );
    }
    // Quiz activities are keyed by subject id (+grade).
    final String subject = _subject(subjectId ?? parentId);
    if (subject.isEmpty) return const <QuizQuestion>[];
    return quizQuestionsFor(subject, gradeId ?? StudentGrade.grade1Id);
  }

  /// Number of general («أسئلة عامة») questions per (grade, subject):
  /// expanded pairs (Grade 1 Science/English, all of Grade 2 and Grade 3) get
  /// 8, everything else keeps the original 2. Always ≤ 8.
  static int quizQuestionCount(String subjectId, String gradeId) {
    final String subject = _subject(subjectId);
    final String grade = _grade(gradeId);
    if (grade == StudentGrade.grade2Id || grade == StudentGrade.grade3Id) {
      return 8;
    }
    if (grade == StudentGrade.grade1Id &&
        (subject == 'science' || subject == 'english')) {
      return 8;
    }
    return 2;
  }

  /// General questions for a subject in a grade, pooled round-robin from
  /// the grade's own homeworks so they stay grade-appropriate and distinct.
  static List<QuizQuestion> quizQuestionsFor(String subjectId, String gradeId) {
    final String subject = _subject(subjectId);
    final String grade = _grade(gradeId);
    if (subject.isEmpty) return const <QuizQuestion>[];
    final List<_HomeworkSpec> homeworks = _homeworkSpecs(subject, grade);
    final List<_QuestionSpec> pool = <_QuestionSpec>[];
    int round = 0;
    while (pool.length < quizQuestionCount(subject, grade)) {
      bool added = false;
      for (final _HomeworkSpec homework in homeworks) {
        if (round < homework.questions.length &&
            pool.length < quizQuestionCount(subject, grade)) {
          pool.add(homework.questions[round]);
          added = true;
        }
      }
      if (!added) break;
      round++;
    }
    final List<_QuestionSpec> specs = pool;
    return <QuizQuestion>[
      for (int i = 0; i < specs.length; i++)
        QuizQuestion(
          id: '${subject}_${grade}_quiz_q${i + 1}',
          subjectId: subject,
          grade: grade,
          parentId: subject,
          parentType: 'quiz',
          question: _arabicPrompt(subject, specs[i].question),
          options: specs[i].options,
          correctAnswer: specs[i].correct,
          type: 'multiple_choice',
          order: i + 1,
        ),
    ];
  }

  /// Every math question is presented in clear, kid-friendly Arabic: bare
  /// expressions (`7 × 8`) become prompts (`ما ناتج 7 × 8؟`), while prompts
  /// that already contain Arabic wording are kept verbatim.
  static String _arabicPrompt(String subject, String question) {
    if (subject != 'math') return question;
    final String trimmed = question.trim();
    final String expression = trimmed.replaceAll(RegExp(r'[؟?]+\s*$'), '');
    // Arabic letters only: the trailing `؟` alone does not count as wording.
    if (RegExp('[\\u0621-\\u064A]').hasMatch(expression)) return trimmed;
    return 'ما ناتج $expression؟';
  }

  static List<QuizQuestion> get allQuestions => <QuizQuestion>[
    for (final Homework homework in allHomeworks)
      ..._questionsFor(
        homework.id,
        homework.subjectId,
        homework.grade,
        _specsFor(homework.subjectId, homework.grade, homework.order - 1),
        parentType: 'homework',
      ),
    for (final Challenge challenge in allChallenges)
      ...questionsForActivity(challenge.id, 'challenge'),
    for (final String grade in <String>[
      StudentGrade.grade1Id,
      StudentGrade.grade2Id,
      StudentGrade.grade3Id,
    ])
      for (final String subject in subjectIds)
        ...quizQuestionsFor(subject, grade),
  ];

  /// Base homework specs plus the expansion specs for expanded
  /// (grade, subject) pairs (Grade 1 Science/English, all of Grade 2).
  static List<_HomeworkSpec> _homeworkSpecs(String subject, String grade) {
    return <_HomeworkSpec>[
      ...(_homeworks[_key(grade, subject)] ?? const <_HomeworkSpec>[]),
      ...(_extraHomeworks[_key(grade, subject)] ?? const <_HomeworkSpec>[]),
      ...(_grade3MoreHomeworks[_key(grade, subject)] ??
          const <_HomeworkSpec>[]),
    ];
  }

  static List<_QuestionSpec> _specsFor(
    String subject,
    String grade,
    int index,
  ) {
    final List<_HomeworkSpec> specs = _homeworkSpecs(subject, grade);
    if (specs.isEmpty) return const <_QuestionSpec>[];
    final int safe = index.clamp(0, specs.length - 1).toInt();
    return specs[safe].questions;
  }

  static List<QuizQuestion> _questionsFor(
    String parentId,
    String subject,
    String grade,
    List<_QuestionSpec> specs, {
    required String parentType,
  }) {
    return <QuizQuestion>[
      for (int i = 0; i < specs.length; i++)
        QuizQuestion(
          id: '${parentId}_q${i + 1}',
          subjectId: subject,
          grade: grade,
          parentId: parentId,
          parentType: parentType,
          question: _arabicPrompt(subject, specs[i].question),
          options: specs[i].options,
          correctAnswer: specs[i].correct,
          type: 'multiple_choice',
          order: i + 1,
        ),
    ];
  }

  static const Map<String, String> _challengeTitles = <String, String>{
    'grade_1_arabic': 'تحدي كلماتي الأولى',
    'grade_2_arabic': 'تحدي الحركات والمدود',
    'grade_3_arabic': 'تحدي ال الشمسية والقمرية',
    'grade_1_math': 'تحدي العدّ السريع',
    'grade_2_math': 'تحدي أبطال المئة',
    'grade_3_math': 'تحدي وحش الضرب والقسمة',
    'grade_1_science': 'تحدي حواسي الرائعة',
    'grade_2_science': 'تحدي المستكشف الصغير',
    'grade_3_science': 'تحدي عالم الماء والفضاء',
    'grade_1_english': 'تحدي الحروف الملونة',
    'grade_2_english': 'تحدي الكلمات اليومية',
    'grade_3_english': 'تحدي النجوم باللغة الإنجليزية',
  };

  // ---------------------------------------------------------------------------
  // Lesson specs: 3 distinct lessons per (grade, subject)
  // ---------------------------------------------------------------------------

  static const Map<String, List<_LessonSpec>> _lessons =
      <String, List<_LessonSpec>>{
        'grade_1_arabic': <_LessonSpec>[
          _LessonSpec(
            'أصوات الحروف أ ب ت',
            'نتعلم أصوات الحروف الأولى ونميزها بالصور والأغاني.',
            8,
          ),
          _LessonSpec(
            'الحرف الناقص في كلمتي',
            'نكمل الكلمات المألوفة بالحرف الصحيح مثل قطة ونحلة.',
            9,
          ),
          _LessonSpec(
            'كلماتي الأولى حولي',
            'نقرأ كلمات من بيئتنا: باب، كتاب، شمس.',
            10,
          ),
        ],
        'grade_2_arabic': <_LessonSpec>[
          _LessonSpec(
            'الحركات القصيرة الثلاث',
            'الفتحة والضمة والكسرة تغير صوت الحرف والمعنى.',
            10,
          ),
          _LessonSpec(
            'المد بالألف والياء والواو',
            'نطيل الصوت في كلمات مثل باب وبابا ونور.',
            11,
          ),
          _LessonSpec(
            'التاء المربوطة والهاء',
            'نفرق بين ة و هـ في كلمات ونطق سليم.',
            12,
          ),
        ],
        'grade_3_arabic': <_LessonSpec>[
          _LessonSpec(
            'ال الشمسية وال القمرية',
            'نميز ال التعريف وننطقها صحيحاً في الكلمات.',
            12,
          ),
          _LessonSpec(
            'همزتا الوصل والقطع',
            'متى نكتب الهمزة فوق الألف ومتى تختفي في النطق؟',
            13,
          ),
          _LessonSpec(
            'الجملة الاسمية والفعلية',
            'نبني جملاً مفيدة ونرتب الكلمات ترتيباً صحيحاً.',
            14,
          ),
        ],
        'grade_1_math': <_LessonSpec>[
          _LessonSpec(
            'العدّ حتى ٢٠',
            'نعدّ العناصر والأشياء من حولنا خطوة بخطوة.',
            10,
          ),
          _LessonSpec(
            'الجمع حتى ١٠',
            'نجمع الأعداد بالمكعبات والصور بطريقة مرئية.',
            11,
          ),
          _LessonSpec(
            'الطرح حتى ١٠',
            'نأخذ ونعدّ المتبقي في مواقف يومية بسيطة.',
            11,
          ),
        ],
        'grade_2_math': <_LessonSpec>[
          _LessonSpec(
            'الجمع والطرح حتى ١٠٠',
            'نجمع ونطرح أعداداً من منزلتين بثقة.',
            13,
          ),
          _LessonSpec(
            'القياس بالمسطرة والميزان',
            'نقيس الطول والوزن ونقارن بين الأشياء.',
            12,
          ),
          _LessonSpec(
            'مدخل إلى الضرب والكسور',
            'الضرب كجمع متكرر ونصف وربع الأشياء.',
            13,
          ),
        ],
        'grade_3_math': <_LessonSpec>[
          _LessonSpec(
            'الضرب والقسمة بطلاقة',
            'جداول الضرب والقسمة العكسية لحل المسائل بسرعة.',
            14,
          ),
          _LessonSpec(
            'الكسور المتكافئة والأكبر والأصغر',
            'نقارن الكسور ونبسطها بأمثلة من البيتزا.',
            14,
          ),
          _LessonSpec(
            'المحيط والمساحة البسيطة',
            'نحسب محيط المربع والمستطيل بالوحدات.',
            15,
          ),
        ],
        'grade_1_science': <_LessonSpec>[
          _LessonSpec(
            'حواسي الخمس أعرف بها العالم',
            'العين والأذن والأنف واللسان واليد.',
            9,
          ),
          _LessonSpec(
            'حيوانات مألوفة من حولي',
            'القط والكلب والعصفور وأصواتها وبيئاتها.',
            10,
          ),
          _LessonSpec(
            'النباتات في حديقتي',
            'أجزاء النبات واحتياجه للماء والشمس.',
            10,
          ),
        ],
        'grade_2_science': <_LessonSpec>[
          _LessonSpec(
            'دورة حياة الفراشة',
            'من اليرقة إلى الشرنقة ثم الفراشة الجميلة.',
            11,
          ),
          _LessonSpec(
            'المواد حولنا صلب وسائل وغاز',
            'نصنف الأشياء مثل الماء والحديد والهواء.',
            12,
          ),
          _LessonSpec(
            'مصادر الضوء والصوت',
            'الشمس والمصباح واهتزاز الأصوات.',
            11,
          ),
        ],
        'grade_3_science': <_LessonSpec>[
          _LessonSpec(
            'دورة الماء في الطبيعة',
            'التبخر والتكثف والسقوط في رحلة لا تنتهي.',
            13,
          ),
          _LessonSpec(
            'النظام الشمسي وكواكبنا',
            'الشمس والكواكب الثمانية وترتيبها.',
            13,
          ),
          _LessonSpec(
            'تغيرات المادة من حولنا',
            'ذوبان الثلج وصدأ الحديد وتغيرات حالات المادة.',
            14,
          ),
        ],
        'grade_1_english': <_LessonSpec>[
          _LessonSpec(
            'Letters Aa Bb Cc Sounds',
            'Learn the first English letter sounds with pictures.',
            9,
          ),
          _LessonSpec(
            'Colors and My Body',
            'Red, blue, yellow — head, eyes, nose and hands.',
            10,
          ),
          _LessonSpec(
            'My First English Words',
            'Cat, dog, book and ball named in English.',
            10,
          ),
        ],
        'grade_2_english': <_LessonSpec>[
          _LessonSpec(
            'Numbers 1 to 10 and Days',
            'Count in English and name the days of the week.',
            11,
          ),
          _LessonSpec(
            'Animals Around Me',
            'Farm animals and pets: cow, duck and rabbit.',
            11,
          ),
          _LessonSpec(
            'I Like Sentences',
            'Simple sentences: I like apples. I like football.',
            12,
          ),
        ],
        'grade_3_english': <_LessonSpec>[
          _LessonSpec(
            'My Family and Classroom',
            'Mother, father, teacher, desk and book in sentences.',
            12,
          ),
          _LessonSpec(
            'Bigger and Smaller',
            'Comparatives: the elephant is bigger than the mouse.',
            13,
          ),
          _LessonSpec(
            'Reading Short Stories',
            'Read and answer questions about a short story.',
            14,
          ),
        ],
      };

  // ---------------------------------------------------------------------------
  // Homework specs: 2 homeworks (3 questions each) per (grade, subject)
  // ---------------------------------------------------------------------------

  static const Map<String, List<_HomeworkSpec>> _homeworks =
      <String, List<_HomeworkSpec>>{
        'grade_1_arabic': <_HomeworkSpec>[
          _HomeworkSpec(
            'واجب الحروف الناقصة',
            'أكمل الكلمة بالحرف الصحيح.',
            <_QuestionSpec>[
              _QuestionSpec('ما الحرف الناقص في كلمة "ق_طة"؟', <String>[
                'ق',
                'ف',
                'ن',
              ], 'ق'),
              _QuestionSpec('ما الحرف الناقص في كلمة "نح_ة"؟', <String>[
                'ل',
                'ر',
                'ق',
              ], 'ل'),
              _QuestionSpec('ما الحرف الناقص في كلمة "بطري_ق"؟', <String>[
                'ن',
                'ز',
                'ق',
              ], 'ق'),
            ],
          ),
          _HomeworkSpec(
            'واجب كلماتي الأولى',
            'اختر الكلمة الصحيحة لكل صورة ووصف.',
            <_QuestionSpec>[
              _QuestionSpec('أي كلمة تدل على حيوان أليف يموء؟', <String>[
                'قطة',
                'كتاب',
                'باب',
              ], 'قطة'),
              _QuestionSpec('ما الكلمة التي نطلبها للقراءة؟', <String>[
                'قلم',
                'كتاب',
                'كرسي',
              ], 'كتاب'),
              _QuestionSpec('أي كلمة تبدأ بحرف "ش"؟', <String>[
                'شمس',
                'قمر',
                'نجمة',
              ], 'شمس'),
            ],
          ),
        ],
        'grade_2_arabic': <_HomeworkSpec>[
          _HomeworkSpec(
            'واجب الحركات القصيرة',
            'ميز حركة الحرف الأول في الكلمات.',
            <_QuestionSpec>[
              _QuestionSpec('ما حركة الحرف الأول في كلمة "كَتَبَ"؟', <String>[
                'الفتحة',
                'الكسرة',
                'الضمة',
              ], 'الفتحة'),
              _QuestionSpec('ما حركة الحرف الأخير في كلمة "كِتاب"؟', <String>[
                'الفتحة',
                'الضمة',
                'الكسرة',
              ], 'الفتحة'),
              _QuestionSpec('أي كلمة تبدأ بضمة؟', <String>[
                'نور',
                'باب',
                'بيت',
              ], 'نور'),
            ],
          ),
          _HomeworkSpec(
            'واجب المدود والتاء المربوطة',
            'اختر الإجابة الصحيحة عن المد والحرف.',
            <_QuestionSpec>[
              _QuestionSpec('أي كلمة بها مد بالألف؟', <String>[
                'باب',
                'بيت',
                'كتاب',
              ], 'باب'),
              _QuestionSpec('ما الحرف الأخير في كلمة "مدرسة"؟', <String>[
                'ة',
                'هـ',
                'ت',
              ], 'ة'),
              _QuestionSpec('أي كلمة بها مد بالياء؟', <String>[
                'نار',
                'ديك',
                'باب',
              ], 'ديك'),
            ],
          ),
        ],
        'grade_3_arabic': <_HomeworkSpec>[
          _HomeworkSpec(
            'واجب ال الشمسية والقمرية',
            'حدد نوع ال في الكلمات.',
            <_QuestionSpec>[
              _QuestionSpec('أي كلمة بها لام شمسية؟', <String>[
                'الشمس',
                'القمر',
                'الكتاب',
              ], 'الشمس'),
              _QuestionSpec('أي كلمة بها لام قمرية؟', <String>[
                'النجم',
                'الشجرة',
                'السماء',
              ], 'النجم'),
              _QuestionSpec('ما نوع ال في كلمة "الولد"؟', <String>[
                'قمرية',
                'شمسية',
                'مد',
              ], 'قمرية'),
            ],
          ),
          _HomeworkSpec(
            'واجب الهمزات والجمل',
            'اختر الكتابة والجملة الصحيحة.',
            <_QuestionSpec>[
              _QuestionSpec('أي كلمة تبدأ بهمزة قطع؟', <String>[
                'أكل',
                'ابن',
                'احمد',
              ], 'أكل'),
              _QuestionSpec('أي جملة صحيحة؟', <String>[
                'يقرأ الولد القصة',
                'الولد يقرأ القصة بسرعة جداً أمس غداً',
                'القصة الولد يقرأ',
              ], 'يقرأ الولد القصة'),
              _QuestionSpec(
                'ما علامة نهاية الجملة الاسمية "العلمُ نورٌ"؟',
                <String>['نقطة', 'استفهام', 'فاصلة'],
                'نقطة',
              ),
            ],
          ),
        ],
        'grade_1_math': <_HomeworkSpec>[
          _HomeworkSpec(
            'واجب العدّ والجمع حتى ١٠',
            'اختر الإجابة الصحيحة بعد العدّ والجمع.',
            <_QuestionSpec>[
              _QuestionSpec('4 + 3 = ؟', <String>['7', '8', '6'], '7'),
              _QuestionSpec('6 + 2 = ؟', <String>['9', '8', '7'], '8'),
              _QuestionSpec('5 + 1 = ؟', <String>['5', '7', '6'], '6'),
            ],
          ),
          _HomeworkSpec(
            'واجب الطرح حتى ١٠',
            'حل مسائل طرح قصيرة.',
            <_QuestionSpec>[
              _QuestionSpec('9 - 3 = ؟', <String>['6', '7', '5'], '6'),
              _QuestionSpec('10 - 4 = ؟', <String>['6', '5', '7'], '6'),
              _QuestionSpec('7 - 2 = ؟', <String>['4', '6', '5'], '5'),
            ],
          ),
        ],
        'grade_2_math': <_HomeworkSpec>[
          _HomeworkSpec(
            'واجب الجمع والطرح حتى ١٠٠',
            'اجمع واطرح أعداداً من منزلتين.',
            <_QuestionSpec>[
              _QuestionSpec('45 + 30 = ؟', <String>['65', '75', '70'], '75'),
              _QuestionSpec('80 - 25 = ؟', <String>['55', '45', '65'], '55'),
              _QuestionSpec('26 + 14 = ؟', <String>['30', '40', '50'], '40'),
            ],
          ),
          _HomeworkSpec(
            'واجب الضرب الأول والقياس',
            'الضرب كجمع متكرر وقارن الأطوال.',
            <_QuestionSpec>[
              _QuestionSpec('3 × 4 = ؟', <String>['7', '12', '10'], '12'),
              _QuestionSpec('ما العدد الأكبر؟', <String>[
                '5 سم',
                '2 سم',
                '9 سم',
              ], '9 سم'),
              _QuestionSpec('ما نصف العدد 8؟', <String>['2', '4', '6'], '4'),
            ],
          ),
        ],
        'grade_3_math': <_HomeworkSpec>[
          _HomeworkSpec(
            'واجب الضرب والقسمة',
            'طبق جداول الضرب والقسمة.',
            <_QuestionSpec>[
              _QuestionSpec('7 × 8 = ؟', <String>['54', '56', '63'], '56'),
              _QuestionSpec('36 ÷ 6 = ؟', <String>['5', '6', '7'], '6'),
              _QuestionSpec('12 × 5 = ؟', <String>['50', '60', '70'], '60'),
            ],
          ),
          _HomeworkSpec(
            'واجب الكسور والمحيط',
            'قارن الكسور واحسب المحيط.',
            <_QuestionSpec>[
              _QuestionSpec('أي كسر أكبر: 3/4 أم 1/2؟', <String>[
                '3/4',
                '1/2',
                'متساويان',
              ], '3/4'),
              _QuestionSpec('محيط مربع طول ضلعه 5 هو؟', <String>[
                '10',
                '20',
                '25',
              ], '20'),
              _QuestionSpec('1/2 + 1/2 = ؟', <String>['1', '1/4', '2'], '1'),
            ],
          ),
        ],
        'grade_1_science': <_HomeworkSpec>[
          _HomeworkSpec(
            'واجب حواسي الخمس',
            'اربط كل حاسة بعضوها المناسب.',
            <_QuestionSpec>[
              _QuestionSpec('ما عضو حاسة الشم؟', <String>[
                'الأنف',
                'العين',
                'الأذن',
              ], 'الأنف'),
              _QuestionSpec('بماذا نسمع الأصوات؟', <String>[
                'العين',
                'الأذن',
                'اللسان',
              ], 'الأذن'),
              _QuestionSpec('بماذا نرى الألوان؟', <String>[
                'اليد',
                'العين',
                'الأنف',
              ], 'العين'),
            ],
          ),
          _HomeworkSpec(
            'واجب الحيوانات والنباتات',
            'اختر الإجابة عن الحيوانات والنباتات.',
            <_QuestionSpec>[
              _QuestionSpec('أي حيوان يطير؟', <String>[
                'العصفور',
                'الكلب',
                'القطة',
              ], 'العصفور'),
              _QuestionSpec('ماذا تحتاج النباتات لتنمو؟', <String>[
                'الماء والشمس',
                'الحلوى',
                'الظلام فقط',
              ], 'الماء والشمس'),
              _QuestionSpec('أي جزء من النبات فوق الأرض؟', <String>[
                'الجذر',
                'الساق',
                'البذرة',
              ], 'الساق'),
            ],
          ),
        ],
        'grade_2_science': <_HomeworkSpec>[
          _HomeworkSpec(
            'واجب دورة حياة الفراشة',
            'رتب مراحل حياة الفراشة.',
            <_QuestionSpec>[
              _QuestionSpec('ما أول مرحلة في حياة الفراشة؟', <String>[
                'البيضة',
                'اليرقة',
                'الفراشة',
              ], 'البيضة'),
              _QuestionSpec('ماذا تسمى مرحلة الشرنقة؟', <String>[
                'العذراء',
                'البيضة',
                'اليرقة',
              ], 'العذراء'),
              _QuestionSpec('ماذا تأكل اليرقة غالباً؟', <String>[
                'أوراق الشجر',
                'الخبز',
                'اللحم',
              ], 'أوراق الشجر'),
            ],
          ),
          _HomeworkSpec(
            'واجب المواد والضوء',
            'صنف المواد ومصادر الضوء.',
            <_QuestionSpec>[
              _QuestionSpec('أي مادة سائلة؟', <String>[
                'الماء',
                'الحجر',
                'الخشب',
              ], 'الماء'),
              _QuestionSpec('أي مصدر للضوء الطبيعي؟', <String>[
                'الشمس',
                'المصباح',
                'الشمعة',
              ], 'الشمس'),
              _QuestionSpec('أي مادة صلبة؟', <String>[
                'الهواء',
                'الماء',
                'الحديد',
              ], 'الحديد'),
            ],
          ),
        ],
        'grade_3_science': <_HomeworkSpec>[
          _HomeworkSpec(
            'واجب دورة الماء',
            'تابع رحلة الماء في الطبيعة.',
            <_QuestionSpec>[
              _QuestionSpec('كيف يتحول الماء إلى بخار؟', <String>[
                'بالتبخر',
                'بالتجمد',
                'بالذوبان',
              ], 'بالتبخر'),
              _QuestionSpec('أين تتكون الغيوم؟', <String>[
                'في السماء',
                'في البحر',
                'تحت الأرض',
              ], 'في السماء'),
              _QuestionSpec('ما اسم الماء المتجمد؟', <String>[
                'ثلج',
                'بخار',
                'مطر',
              ], 'ثلج'),
            ],
          ),
          _HomeworkSpec(
            'واجب النظام الشمسي وتغيرات المادة',
            'اختر الإجابة الصحيحة.',
            <_QuestionSpec>[
              _QuestionSpec('ما أقرب كوكب إلى الشمس؟', <String>[
                'عطارد',
                'المريخ',
                'الأرض',
              ], 'عطارد'),
              _QuestionSpec('أي تغير كيميائي؟', <String>[
                'صدأ الحديد',
                'ذوبان الثلج',
                'قص الورق',
              ], 'صدأ الحديد'),
              _QuestionSpec('كم عدد كواكب النظام الشمسي؟', <String>[
                '7',
                '8',
                '9',
              ], '8'),
            ],
          ),
        ],
        'grade_1_english': <_HomeworkSpec>[
          _HomeworkSpec(
            'Homework: Letters and Colors',
            'Choose the correct answer.',
            <_QuestionSpec>[
              _QuestionSpec('What letter does "Apple" start with?', <String>[
                'A',
                'B',
                'C',
              ], 'A'),
              _QuestionSpec('What color is the sun?', <String>[
                'Blue',
                'Yellow',
                'Green',
              ], 'Yellow'),
              _QuestionSpec('What letter does "Ball" start with?', <String>[
                'A',
                'B',
                'C',
              ], 'B'),
            ],
          ),
          _HomeworkSpec(
            'Homework: My Body Words',
            'Pick the right body word.',
            <_QuestionSpec>[
              _QuestionSpec('We see with our...?', <String>[
                'Eyes',
                'Ears',
                'Hands',
              ], 'Eyes'),
              _QuestionSpec('We hear with our...?', <String>[
                'Nose',
                'Ears',
                'Feet',
              ], 'Ears'),
              _QuestionSpec('What is "قطة" in English?', <String>[
                'Dog',
                'Cat',
                'Book',
              ], 'Cat'),
            ],
          ),
        ],
        'grade_2_english': <_HomeworkSpec>[
          _HomeworkSpec(
            'Homework: Numbers and Days',
            'Count and name the days.',
            <_QuestionSpec>[
              _QuestionSpec('What number comes after 7?', <String>[
                '6',
                '8',
                '9',
              ], '8'),
              _QuestionSpec('How many days are in a week?', <String>[
                '5',
                '7',
                '10',
              ], '7'),
              _QuestionSpec('What is the number 5 in English?', <String>[
                'Five',
                'Four',
                'Six',
              ], 'Five'),
            ],
          ),
          _HomeworkSpec(
            'Homework: Animals and Likes',
            'Choose the correct sentence.',
            <_QuestionSpec>[
              _QuestionSpec('Which animal says "moo"?', <String>[
                'Cow',
                'Duck',
                'Cat',
              ], 'Cow'),
              _QuestionSpec('Choose: "I ___ apples."', <String>[
                'like',
                'likes',
                'lining',
              ], 'like'),
              _QuestionSpec('What is "أرنب" in English?', <String>[
                'Rabbit',
                'Fish',
                'Bird',
              ], 'Rabbit'),
            ],
          ),
        ],
        'grade_3_english': <_HomeworkSpec>[
          _HomeworkSpec(
            'Homework: Family and Classroom',
            'Complete the sentences.',
            <_QuestionSpec>[
              _QuestionSpec(
                'This is my ___ . She is my father\'s wife.',
                <String>['Mother', 'Teacher', 'Sister'],
                'Mother',
              ),
              _QuestionSpec('We write in a ___ at school.', <String>[
                'Notebook',
                'Ball',
                'Car',
              ], 'Notebook'),
              _QuestionSpec('The teacher works in the...?', <String>[
                'Classroom',
                'Kitchen',
                'Garden',
              ], 'Classroom'),
            ],
          ),
          _HomeworkSpec(
            'Homework: Bigger, Smaller and Reading',
            'Compare and read carefully.',
            <_QuestionSpec>[
              _QuestionSpec('An elephant is ___ than a mouse.', <String>[
                'Bigger',
                'Smaller',
                'Faster',
              ], 'Bigger'),
              _QuestionSpec('I ___ football every Friday.', <String>[
                'Play',
                'Plays',
                'Played yesterday tomorrow',
              ], 'Play'),
              _QuestionSpec('Choose the correct sentence:', <String>[
                'She reads a story.',
                'She read a story yesterday yesterday',
                'Story a reads she',
              ], 'She reads a story.'),
            ],
          ),
        ],
      };

  // ---------------------------------------------------------------------------
  // Expansion specs (merged onto the base catalog above):
  //  * Grade 1 Science & English: homeworks 2 -> 6, challenges 1 -> 4,
  //    general questions 2 -> 8
  //  * Grade 2 (all subjects): lessons 3 -> 6, homeworks 2 -> 6,
  //    challenges 1 -> 4, general questions 2 -> 8
  // Every list stays at or below the maximum of 8 items.
  // ---------------------------------------------------------------------------

  static const Map<String, List<_LessonSpec>> _extraLessons =
      <String, List<_LessonSpec>>{
        'grade_2_arabic': <_LessonSpec>[
          _LessonSpec(
            'التنوين بأنواعه',
            'نتعلم الفتحتين والضمتين والكسرتين في نهاية الكلمات.',
            10,
          ),
          _LessonSpec(
            'قراءة قصة قصيرة بطلاقة',
            'نقرأ قصة قصيرة ونفهم أحداثها وشخصياتها.',
            12,
          ),
          _LessonSpec(
            'أسماء الإشارة هذا وهذه',
            'نشير إلى الأشياء القريبة المفردة المذكرة والمؤنثة.',
            11,
          ),
        ],
        'grade_2_math': <_LessonSpec>[
          _LessonSpec(
            'الطرح بالاستلاف حتى ١٠٠',
            'نطرح الأعداد الأكبر بخطوات الاستلاف الواضحة.',
            13,
          ),
          _LessonSpec(
            'تمثيل البيانات بالصور',
            'نقرأ الجداول المصورة ونجيب عن أسئلة منها.',
            12,
          ),
          _LessonSpec(
            'الساعة والوقت',
            'نقرأ الساعة بالساعات والدقائق ونرتب مواعيدنا.',
            12,
          ),
        ],
        'grade_2_science': <_LessonSpec>[
          _LessonSpec(
            'جسم الإنسان وعظامه',
            'نتعرف إلى القلب والرئتين والعظام ووظائفها.',
            12,
          ),
          _LessonSpec(
            'بيئات الحيوانات المختلفة',
            'أين يعيش السمك والجمل والعصفور ولماذا؟',
            11,
          ),
          _LessonSpec(
            'المغناطيس يجذب الحديد',
            'نجرب جذب المواد المختلفة ونصنفها.',
            12,
          ),
        ],
        'grade_2_english': <_LessonSpec>[
          _LessonSpec(
            'My Family Words',
            'Mother, father, brother and sister in sentences.',
            11,
          ),
          _LessonSpec(
            'Fruits at the Market',
            'Apple, banana and orange: colors and tastes.',
            11,
          ),
          _LessonSpec(
            'Action Verbs: Run and Read',
            'Run, swim, read and eat as action words.',
            12,
          ),
        ],
        'grade_3_arabic': <_LessonSpec>[
          _LessonSpec(
            'المفرد والمثنى والجمع',
            'نفرق بين المفرد والمثنى وجمع المذكر والمؤنث في جمل.',
            12,
          ),
          _LessonSpec(
            'الضمائر أنا وأنت وهو',
            'نستخدم الضمائر المنفصلة والمتصلة بشكل صحيح.',
            12,
          ),
          _LessonSpec(
            'الفهم القرائي والاستنتاج',
            'نقرأ قصة قصيرة ونستنتج المشاعر والأسباب.',
            14,
          ),
        ],
        'grade_3_math': <_LessonSpec>[
          _LessonSpec(
            'القسمة مع الباقي',
            'نقسم الأعداد ونتعامل مع الباقي في مسائل واقعية.',
            14,
          ),
          _LessonSpec(
            'الكسور البسيطة النصف والثلث',
            'نتعرف إلى الكسر كجزء من كل ونمثله بالرسم.',
            13,
          ),
          _LessonSpec(
            'الأشكال الهندسية والزوايا',
            'نسمي المثلث والمربع والمستطيل ونعد أضلاعها.',
            13,
          ),
        ],
        'grade_3_science': <_LessonSpec>[
          _LessonSpec(
            'الطاقة والكهرباء الآمنة',
            'مصادر الطاقة وكيف نستخدم الكهرباء بأمان.',
            13,
          ),
          _LessonSpec(
            'إعادة التدوير وحماية البيئة',
            'نفرز الورق والبلاستيك ونحمي كوكبنا.',
            12,
          ),
          _LessonSpec(
            'الضوء والظل',
            'كيف يتكون الظل وماذا يحدث عند حجب الضوء؟',
            12,
          ),
        ],
        'grade_3_english': <_LessonSpec>[
          _LessonSpec(
            'Places in My Town',
            'School, park, hospital and market in sentences.',
            12,
          ),
          _LessonSpec(
            'My Daily Routine and Time',
            'Wake up, go to school and sleep: ordering a day.',
            13,
          ),
          _LessonSpec(
            'Question Words: Who, What, Where',
            'Ask and answer simple questions correctly.',
            13,
          ),
        ],
      };

  static const Map<String, List<_HomeworkSpec>> _extraHomeworks =
      <String, List<_HomeworkSpec>>{
        'grade_1_science': <_HomeworkSpec>[
          _HomeworkSpec(
            'واجب الحيوانات الأليفة',
            'تعرف إلى أصوات الحيوانات الأليفة وبيوتها.',
            <_QuestionSpec>[
              _QuestionSpec('ما صوت القطة؟', <String>[
                'مواء',
                'نباح',
                'زقزقة',
              ], 'مواء'),
              _QuestionSpec('أي حيوان يعطينا الحليب؟', <String>[
                'البقرة',
                'الكلب',
                'العصفور',
              ], 'البقرة'),
              _QuestionSpec('أين ينام الكلب غالباً؟', <String>[
                'في الماء',
                'في بيت صغير',
                'في السماء',
              ], 'في بيت صغير'),
            ],
          ),
          _HomeworkSpec(
            'واجب النباتات تنمو',
            'ماذا تحتاج البذور لتنبت وتكبر؟',
            <_QuestionSpec>[
              _QuestionSpec('ما الجزء الذي يمتص الماء من التربة؟', <String>[
                'الجذر',
                'الزهرة',
                'الورقة',
              ], 'الجذر'),
              _QuestionSpec('ماذا تحتاج البذرة لتنبت؟', <String>[
                'الماء والشمس',
                'الحلوى',
                'الظلام فقط',
              ], 'الماء والشمس'),
              _QuestionSpec('أي نبات له زهرة جميلة ورائحة طيبة؟', <String>[
                'الورد',
                'الجزر',
                'القمح',
              ], 'الورد'),
            ],
          ),
          _HomeworkSpec(
            'واجب الماء من حولنا',
            'أين نجد الماء وما فائدته؟',
            <_QuestionSpec>[
              _QuestionSpec('أين نجد الماء العذب؟', <String>[
                'في النهر',
                'في الرمل',
                'في الهواء الجاف',
              ], 'في النهر'),
              _QuestionSpec('ما فائدة الماء للنبات؟', <String>[
                'يساعده على النمو',
                'يجعله ينام',
                'يغير لونه فقط',
              ], 'يساعده على النمو'),
              _QuestionSpec('ماذا نشرب عندما نعطش؟', <String>[
                'الماء',
                'الرمل',
                'الورق',
              ], 'الماء'),
            ],
          ),
          _HomeworkSpec(
            'واجب مراجعة الحواس والأصدقاء',
            'راجع الحواس والحيوانات من حولك.',
            <_QuestionSpec>[
              _QuestionSpec('بأي حاسة نسمع صوت العصفور؟', <String>[
                'الأذن',
                'العين',
                'الأنف',
              ], 'الأذن'),
              _QuestionSpec('ما حاسة التذوق؟', <String>[
                'اللسان',
                'اليد',
                'العين',
              ], 'اللسان'),
              _QuestionSpec('أي حيوان يطير بجناحين ملونين؟', <String>[
                'الفراشة',
                'الكلب',
                'البقرة',
              ], 'الفراشة'),
            ],
          ),
        ],
        'grade_1_english': <_HomeworkSpec>[
          _HomeworkSpec(
            'Homework: Fun Colors',
            'Name the colors of everyday things.',
            <_QuestionSpec>[
              _QuestionSpec('What color are apples?', <String>[
                'Red',
                'Blue',
                'Black',
              ], 'Red'),
              _QuestionSpec('What color is the sky?', <String>[
                'Blue',
                'Yellow',
                'Brown',
              ], 'Blue'),
              _QuestionSpec('What color is grass?', <String>[
                'Green',
                'Pink',
                'White',
              ], 'Green'),
            ],
          ),
          _HomeworkSpec(
            'Homework: Animal Friends',
            'Animals and the sounds they make.',
            <_QuestionSpec>[
              _QuestionSpec('What sound does a dog make?', <String>[
                'Woof woof',
                'Meow',
                'Tweet',
              ], 'Woof woof'),
              _QuestionSpec('A cat says...?', <String>[
                'Meow',
                'Moo',
                'Roar',
              ], 'Meow'),
              _QuestionSpec('Which animal can fly?', <String>[
                'Bird',
                'Fish',
                'Dog',
              ], 'Bird'),
            ],
          ),
          _HomeworkSpec(
            'Homework: In My Classroom',
            'Words for things in the classroom.',
            <_QuestionSpec>[
              _QuestionSpec('I read a...?', <String>[
                'Book',
                'Ball',
                'Banana',
              ], 'Book'),
              _QuestionSpec('I write with a...?', <String>[
                'Pencil',
                'Spoon',
                'Hat',
              ], 'Pencil'),
              _QuestionSpec('I sit on a...?', <String>[
                'Chair',
                'Car',
                'Tree',
              ], 'Chair'),
            ],
          ),
          _HomeworkSpec(
            'Homework: Review Letters, Body and Colors',
            'A quick review of letters, body and colors.',
            <_QuestionSpec>[
              _QuestionSpec('B is for...?', <String>[
                'Ball',
                'Cat',
                'Sun',
              ], 'Ball'),
              _QuestionSpec('We clap with our...?', <String>[
                'Hands',
                'Feet',
                'Eyes',
              ], 'Hands'),
              _QuestionSpec('Lemons are...?', <String>[
                'Yellow',
                'Red',
                'Blue',
              ], 'Yellow'),
            ],
          ),
        ],
        'grade_2_arabic': <_HomeworkSpec>[
          _HomeworkSpec(
            'واجب التنوين بأنواعه',
            'ميز بين تنوين الفتح والضم والكسر.',
            <_QuestionSpec>[
              _QuestionSpec('أي كلمة منونة بالفتح؟', <String>[
                'كتاباً',
                'كتابٌ',
                'كتابٍ',
              ], 'كتاباً'),
              _QuestionSpec('ما التنوين في كلمة «ولدٌ»؟', <String>[
                'ضمتان',
                'فتحتان',
                'كسرتان',
              ], 'ضمتان'),
              _QuestionSpec('أي كلمة منونة بالكسر؟', <String>[
                'طالبٍ',
                'طالبٌ',
                'طالباً',
              ], 'طالبٍ'),
            ],
          ),
          _HomeworkSpec(
            'واجب قراءة القصة',
            'اختر الجملة الصحيحة ومعنى الكلمة.',
            <_QuestionSpec>[
              _QuestionSpec('أي جملة مرتبة صحيحة؟', <String>[
                'ذهب الولد إلى المدرسة',
                'المدرسة الولد ذهب إلى',
                'إلى الولد ذهب المدرسة',
              ], 'ذهب الولد إلى المدرسة'),
              _QuestionSpec('ما معنى كلمة «بطل»؟', <String>[
                'شجاع وقوي',
                'نائم جداً',
                'بعيد جداً',
              ], 'شجاع وقوي'),
              _QuestionSpec('ماذا يفعل القارئ الجيد؟', <String>[
                'يقرأ بهدوء ويفهم',
                'يغلق الكتاب فوراً',
                'يقرأ بصوت عالٍ جداً فقط',
              ], 'يقرأ بهدوء ويفهم'),
            ],
          ),
          _HomeworkSpec(
            'واجب أسماء الإشارة',
            'اختر اسم الإشارة المناسب.',
            <_QuestionSpec>[
              _QuestionSpec('أكمل: ___ كتاب مفيد.', <String>[
                'هذا',
                'هذه',
                'ذلك البعيد',
              ], 'هذا'),
              _QuestionSpec('أكمل: ___ سيارة سريعة.', <String>[
                'هذه',
                'هذا',
                'هؤلاء',
              ], 'هذه'),
              _QuestionSpec('ما اسم الإشارة للمذكر القريب؟', <String>[
                'هذا',
                'هذه',
                'تلك',
              ], 'هذا'),
            ],
          ),
          _HomeworkSpec(
            'واجب مراجعة المد والتنوين',
            'راجع المدود والتنوين والحركات.',
            <_QuestionSpec>[
              _QuestionSpec('أي كلمة بها مد بالواو؟', <String>[
                'نور',
                'باب',
                'بيت',
              ], 'نور'),
              _QuestionSpec('أي كلمة منونة بالفتح؟', <String>[
                'باباً',
                'بابٌ',
                'بابٍ',
              ], 'باباً'),
              _QuestionSpec('ما حركة الحرف الأول في «دَرَسَ»؟', <String>[
                'الفتحة',
                'الضمة',
                'الكسرة',
              ], 'الفتحة'),
            ],
          ),
        ],
        'grade_2_math': <_HomeworkSpec>[
          _HomeworkSpec(
            'واجب الطرح بالاستلاف',
            'اطرح الأعداد الأكبر بخطوات الاستلاف.',
            <_QuestionSpec>[
              _QuestionSpec('52 - 28 = ؟', <String>['24', '34', '26'], '24'),
              _QuestionSpec('70 - 36 = ؟', <String>['44', '34', '40'], '34'),
              _QuestionSpec('91 - 45 = ؟', <String>['56', '46', '51'], '46'),
            ],
          ),
          _HomeworkSpec(
            'واجب تمثيل البيانات بالصور',
            'اقرأ الجدول المصور وأجب.',
            <_QuestionSpec>[
              _QuestionSpec(
                'تفاح: 3 صور، موز: صورتان. أي فاكهة أكثر؟',
                <String>['التفاح', 'الموز', 'متساويان'],
                'التفاح',
              ),
              _QuestionSpec(
                '5 طلاب يحبون الرسم و3 يحبون الرياضة. المجموع؟',
                <String>['7', '8', '9'],
                '8',
              ),
              _QuestionSpec('أي عدد أكبر: 3 أم 5؟', <String>[
                '5',
                '3',
                'متساويان',
              ], '5'),
            ],
          ),
          _HomeworkSpec(
            'واجب الساعة والوقت',
            'اقرأ الساعة واحسب الدقائق.',
            <_QuestionSpec>[
              _QuestionSpec('كم دقيقة في ساعة واحدة؟', <String>[
                '60',
                '100',
                '12',
              ], '60'),
              _QuestionSpec('الساعة 3:00 تعني؟', <String>[
                'الثالثة تماماً',
                'الثانية تماماً',
                'الرابعة تماماً',
              ], 'الثالثة تماماً'),
              _QuestionSpec('بعد ساعة من الساعة 2:00 تكون؟', <String>[
                '3:00',
                '1:00',
                '4:00',
              ], '3:00'),
            ],
          ),
          _HomeworkSpec(
            'واجب مراجعة الأعداد حتى ١٠٠',
            'راجع الجمع والطرح والضرب الأول.',
            <_QuestionSpec>[
              _QuestionSpec('15 + 27 = ؟', <String>['32', '42', '52'], '42'),
              _QuestionSpec('4 × 5 = ؟', <String>['9', '20', '25'], '20'),
              _QuestionSpec('99 - 58 = ؟', <String>['31', '41', '51'], '41'),
            ],
          ),
        ],
        'grade_2_science': <_HomeworkSpec>[
          _HomeworkSpec(
            'واجب جسم الإنسان',
            'تعرف إلى أعضاء الجسم ووظائفها.',
            <_QuestionSpec>[
              _QuestionSpec('ما العضو الذي يضخ الدم في جسمنا؟', <String>[
                'القلب',
                'العين',
                'الأذن',
              ], 'القلب'),
              _QuestionSpec('ما الذي يحمي أعضاء جسمنا بالداخل؟', <String>[
                'العظام',
                'الجلد فقط',
                'الشعر',
              ], 'العظام'),
              _QuestionSpec('بماذا نتنفس الهواء؟', <String>[
                'الرئتان',
                'القلب',
                'المعدة',
              ], 'الرئتان'),
            ],
          ),
          _HomeworkSpec(
            'واجب بيئات الحيوانات',
            'أين يعيش كل حيوان؟',
            <_QuestionSpec>[
              _QuestionSpec('أين يعيش السمك؟', <String>[
                'في الماء',
                'على الشجرة',
                'في الرمل',
              ], 'في الماء'),
              _QuestionSpec('أي حيوان يعيش في الصحراء؟', <String>[
                'الجمل',
                'البطريق',
                'السمكة',
              ], 'الجمل'),
              _QuestionSpec('أين يبني العصفور بيته؟', <String>[
                'على الشجرة',
                'في الماء',
                'تحت الأرض',
              ], 'على الشجرة'),
            ],
          ),
          _HomeworkSpec(
            'واجب المغناطيس',
            'اكتشف قوة جذب المغناطيس.',
            <_QuestionSpec>[
              _QuestionSpec('ماذا يجذب المغناطيس؟', <String>[
                'الحديد',
                'الخشب',
                'الورق',
              ], 'الحديد'),
              _QuestionSpec('أي مادة لا يجذبها المغناطيس؟', <String>[
                'الخشب',
                'المسمار الحديدي',
                'الدبوس',
              ], 'الخشب'),
              _QuestionSpec('كم قطباً للمغناطيس؟', <String>[
                'قطبان',
                'قطب واحد',
                'ثلاثة أقطاب',
              ], 'قطبان'),
            ],
          ),
          _HomeworkSpec(
            'واجب مراجعة الطبيعة من حولنا',
            'راجع الفراشة والمواد والهواء.',
            <_QuestionSpec>[
              _QuestionSpec('أين تعيش يرقة الفراشة قبل تحولها؟', <String>[
                'على أوراق الشجر',
                'في الماء',
                'في الهواء',
              ], 'على أوراق الشجر'),
              _QuestionSpec('أي مادة غازية نتنفسها؟', <String>[
                'الهواء',
                'الماء',
                'الحديد',
              ], 'الهواء'),
              _QuestionSpec('ما الذي نراه يلمع في سماء الليل؟', <String>[
                'القمر والنجوم',
                'الشمس',
                'الغيوم',
              ], 'القمر والنجوم'),
            ],
          ),
        ],
        'grade_2_english': <_HomeworkSpec>[
          _HomeworkSpec(
            'Homework: My Family Words',
            'Words for people in your family.',
            <_QuestionSpec>[
              _QuestionSpec('My mother\'s sister is my...?', <String>[
                'Aunt',
                'Brother',
                'Baby',
              ], 'Aunt'),
              _QuestionSpec('My father\'s son is my...?', <String>[
                'Brother',
                'Sister',
                'Grandma',
              ], 'Brother'),
              _QuestionSpec('The baby\'s father is...?', <String>[
                'Dad',
                'Teacher',
                'Doctor',
              ], 'Dad'),
            ],
          ),
          _HomeworkSpec(
            'Homework: Fruits at the Market',
            'Fruits, colors and tastes.',
            <_QuestionSpec>[
              _QuestionSpec('I eat a red...?', <String>[
                'Apple',
                'Banana',
                'Lemon',
              ], 'Apple'),
              _QuestionSpec('Bananas are...?', <String>[
                'Yellow',
                'Blue',
                'Black',
              ], 'Yellow'),
              _QuestionSpec('Orange juice is...?', <String>[
                'Sweet',
                'Salty',
                'Hot',
              ], 'Sweet'),
            ],
          ),
          _HomeworkSpec(
            'Homework: Action Verbs',
            'Choose the action word.',
            <_QuestionSpec>[
              _QuestionSpec('Birds ___ in the sky.', <String>[
                'Fly',
                'Swim',
                'Read',
              ], 'Fly'),
              _QuestionSpec('She ___ a story every night.', <String>[
                'Reads',
                'Eats',
                'Runs',
              ], 'Reads'),
              _QuestionSpec('Fish ___ in water.', <String>[
                'Swim',
                'Fly',
                'Write',
              ], 'Swim'),
            ],
          ),
          _HomeworkSpec(
            'Homework: Review Days, Animals and Likes',
            'A quick review of numbers, animals and likes.',
            <_QuestionSpec>[
              _QuestionSpec('What number comes after 9?', <String>[
                'Ten',
                'Eight',
                'Eleven',
              ], 'Ten'),
              _QuestionSpec('A duck says...?', <String>[
                'Quack',
                'Moo',
                'Meow',
              ], 'Quack'),
              _QuestionSpec('I ___ milk for breakfast.', <String>[
                'Drink',
                'Eat a book',
                'Wear',
              ], 'Drink'),
            ],
          ),
        ],
        'grade_3_arabic': <_HomeworkSpec>[
          _HomeworkSpec(
            'واجب المفرد والمثنى والجمع',
            'ميز بين صيغ الكلمات في الجمل.',
            <_QuestionSpec>[
              _QuestionSpec('ما مثنى كلمة «كتاب»؟', <String>[
                'كتابان',
                'كتب',
                'كتيب',
              ], 'كتابان'),
              _QuestionSpec('ما جمع كلمة «طالب»؟', <String>[
                'طلاب',
                'طالبان',
                'طالبة',
              ], 'طلاب'),
              _QuestionSpec('أي كلمة مفردة؟', <String>[
                'شجرة',
                'شجرتان',
                'أشجار',
              ], 'شجرة'),
            ],
          ),
          _HomeworkSpec(
            'واجب الضمائر',
            'اختر الضمير المناسب للجملة.',
            <_QuestionSpec>[
              _QuestionSpec('___ طالب مجتهد. (المتكلم)', <String>[
                'أنا',
                'هو',
                'هم',
              ], 'أنا'),
              _QuestionSpec('___ يلعب في الحديقة. (الغائب المفرد)', <String>[
                'هو',
                'أنا',
                'نحن',
              ], 'هو'),
              _QuestionSpec('___ نذهب إلى المدرسة معاً.', <String>[
                'نحن',
                'هي',
                'أنت',
              ], 'نحن'),
            ],
          ),
          _HomeworkSpec(
            'واجب الفهم القرائي',
            'اقرأ الجمل واستنتج المعنى.',
            <_QuestionSpec>[
              _QuestionSpec(
                '«ركض سعيد لأنه تأخر عن المدرسة». لماذا ركض؟',
                <String>['لأنه تأخر', 'لأنه جائع', 'لأنه يلعب'],
                'لأنه تأخر',
              ),
              _QuestionSpec('«فرحت مريم بالهدية». ما شعور مريم؟', <String>[
                'الفرح',
                'الغضب',
                'الخوف',
              ], 'الفرح'),
              _QuestionSpec('أي جملة تعبر عن التعاون؟', <String>[
                'ساعدني صديقي في حمل الكتب',
                'أخذت كتاب صديقي دون إذن',
                'تركت الكتب على الأرض',
              ], 'ساعدني صديقي في حمل الكتب'),
            ],
          ),
          _HomeworkSpec(
            'واجب مراجعة شاملة للغة العربية',
            'راجع الهمزات والجمل والضمائر.',
            <_QuestionSpec>[
              _QuestionSpec('أي كلمة تبدأ بهمزة وصل؟', <String>[
                'استمع',
                'أحمد',
                'إبراهيم',
              ], 'استمع'),
              _QuestionSpec('أكمل الجملة الاسمية: «الطالب ___».', <String>[
                'مجتهد',
                'يقرأ',
                'ذهب',
              ], 'مجتهد'),
              _QuestionSpec('ما الضمير في كلمة «كتابي»؟', <String>[
                'ياء المتكلم',
                'هاء الغائب',
                'كاف المخاطب',
              ], 'ياء المتكلم'),
            ],
          ),
        ],
        'grade_3_math': <_HomeworkSpec>[
          _HomeworkSpec(
            'واجب القسمة مع الباقي',
            'اقسم وحدد الباقي في كل مسألة.',
            <_QuestionSpec>[
              _QuestionSpec('17 ÷ 5 = ؟', <String>[
                '3 والباقي 2',
                '3 والباقي 1',
                '2 والباقي 7',
              ], '3 والباقي 2'),
              _QuestionSpec('23 ÷ 4 = ؟', <String>[
                '5 والباقي 3',
                '4 والباقي 7',
                '6 والباقي 1',
              ], '5 والباقي 3'),
              _QuestionSpec('ما الباقي عند قسمة 20 على 6؟', <String>[
                '2',
                '3',
                '4',
              ], '2'),
            ],
          ),
          _HomeworkSpec(
            'واجب الكسور البسيطة',
            'مثل الكسور وقارن بينها.',
            <_QuestionSpec>[
              _QuestionSpec('ما نصف العدد 10؟', <String>['5', '2', '10'], '5'),
              _QuestionSpec('ما ثلث العدد 9؟', <String>['3', '6', '9'], '3'),
              _QuestionSpec('أي كسر أكبر: النصف أم الثلث؟', <String>[
                'النصف',
                'الثلث',
                'متساويان',
              ], 'النصف'),
            ],
          ),
          _HomeworkSpec(
            'واجب المحيط والأشكال',
            'احسب المحيط وتعرف إلى الأشكال.',
            <_QuestionSpec>[
              _QuestionSpec('محيط مربع طول ضلعه 4 سم؟', <String>[
                '16 سم',
                '8 سم',
                '12 سم',
              ], '16 سم'),
              _QuestionSpec('كم ضلعاً للمثلث؟', <String>['3', '4', '5'], '3'),
              _QuestionSpec('محيط مستطيل 5 سم و 3 سم؟', <String>[
                '16 سم',
                '8 سم',
                '15 سم',
              ], '16 سم'),
            ],
          ),
          _HomeworkSpec(
            'واجب مسائل كلامية متعددة الخطوات',
            'اقرأ المسألة ثم اختر الحل الصحيح.',
            <_QuestionSpec>[
              _QuestionSpec(
                'مع ليان 12 قصة، أعطت صديقتها 4 ثم اشترت 3. كم بقي؟',
                <String>['11', '9', '8'],
                '11',
              ),
              _QuestionSpec(
                'في الصف 4 صفوف، كل صف 6 طلاب. كم طالباً؟',
                <String>['24', '10', '18'],
                '24',
              ),
              _QuestionSpec('قطعت سيارة 30 كم ثم 25 كم. المجموع؟', <String>[
                '55 كم',
                '45 كم',
                '65 كم',
              ], '55 كم'),
            ],
          ),
        ],
        'grade_3_science': <_HomeworkSpec>[
          _HomeworkSpec(
            'واجب الطاقة والكهرباء',
            'تعرف إلى مصادر الطاقة والاستخدام الآمن.',
            <_QuestionSpec>[
              _QuestionSpec('ما مصدر الضوء الطبيعي؟', <String>[
                'الشمس',
                'المصباح',
                'التلفاز',
              ], 'الشمس'),
              _QuestionSpec('أي مادة توصل الكهرباء؟', <String>[
                'الحديد',
                'الخشب',
                'البلاستيك',
              ], 'الحديد'),
              _QuestionSpec('ماذا نفعل قبل لمس مفتاح الكهرباء؟', <String>[
                'نجفف أيدينا',
                'نبلل أيدينا',
                'نقف على الماء',
              ], 'نجفف أيدينا'),
            ],
          ),
          _HomeworkSpec(
            'واجب إعادة التدوير',
            'صنف النفايات لحماية البيئة.',
            <_QuestionSpec>[
              _QuestionSpec('أين نضع علبة البلاستيك؟', <String>[
                'سلة البلاستيك',
                'سلة الورق',
                'سلة الطعام',
              ], 'سلة البلاستيك'),
              _QuestionSpec('ماذا نصنع من الورق المعاد تدويره؟', <String>[
                'أوراق جديدة',
                'زجاجاً',
                'حديداً',
              ], 'أوراق جديدة'),
              _QuestionSpec('لماذا نعيد التدوير؟', <String>[
                'لنحمي البيئة',
                'لنزيد النفايات',
                'لنلوث الماء',
              ], 'لنحمي البيئة'),
            ],
          ),
          _HomeworkSpec(
            'واجب الضوء والظل',
            'اكتشف كيف يتكون الظل.',
            <_QuestionSpec>[
              _QuestionSpec('متى يتكون الظل؟', <String>[
                'عند حجب الضوء بجسم',
                'عند إضاءة الجسم من كل الجهات',
                'في الظلام التام',
              ], 'عند حجب الضوء بجسم'),
              _QuestionSpec(
                'ماذا يحدث للظل عند اقتراب الجسم من الضوء؟',
                <String>['يكبر', 'يصغر', 'يختفي'],
                'يكبر',
              ),
              _QuestionSpec('أي جسم يسمح بمرور الضوء؟', <String>[
                'الزجاج الشفاف',
                'الكتاب',
                'الخشب',
              ], 'الزجاج الشفاف'),
            ],
          ),
          _HomeworkSpec(
            'واجب مراجعة الكون والمادة',
            'راجع دورة الماء والكواكب وتغيرات المادة.',
            <_QuestionSpec>[
              _QuestionSpec('ما أول مرحلة في دورة الماء؟', <String>[
                'التبخر',
                'التكثف',
                'الهطول',
              ], 'التبخر'),
              _QuestionSpec('ما أقرب كوكب إلى الشمس؟', <String>[
                'عطارد',
                'الأرض',
                'زحل',
              ], 'عطارد'),
              _QuestionSpec('ماذا يحدث للثلج عند التسخين؟', <String>[
                'يتحول إلى ماء',
                'يتحول إلى حديد',
                'يبقى جامداً',
              ], 'يتحول إلى ماء'),
            ],
          ),
        ],
        'grade_3_english': <_HomeworkSpec>[
          _HomeworkSpec(
            'Homework: Places in My Town',
            'Name the places and what we do there.',
            <_QuestionSpec>[
              _QuestionSpec('We read books at the...?', <String>[
                'Library',
                'Hospital',
                'Market',
              ], 'Library'),
              _QuestionSpec('We buy food at the...?', <String>[
                'Market',
                'School',
                'Park',
              ], 'Market'),
              _QuestionSpec('Doctors work in a...?', <String>[
                'Hospital',
                'Zoo',
                'Bank',
              ], 'Hospital'),
            ],
          ),
          _HomeworkSpec(
            'Homework: My Daily Routine',
            'Put the day in order and choose the right verb.',
            <_QuestionSpec>[
              _QuestionSpec('I ___ up at seven o\'clock.', <String>[
                'Wake',
                'Sleep',
                'Eat',
              ], 'Wake'),
              _QuestionSpec('I go to ___ every morning.', <String>[
                'School',
                'Bed',
                'Moon',
              ], 'School'),
              _QuestionSpec('At night I go to...?', <String>[
                'Bed',
                'School',
                'Market',
              ], 'Bed'),
            ],
          ),
          _HomeworkSpec(
            'Homework: Question Words',
            'Choose who, what or where.',
            <_QuestionSpec>[
              _QuestionSpec('___ is your name?', <String>[
                'What',
                'Where',
                'Who',
              ], 'What'),
              _QuestionSpec('___ is your teacher?', <String>[
                'Who',
                'Where',
                'What',
              ], 'Who'),
              _QuestionSpec('___ do you live?', <String>[
                'Where',
                'Who',
                'What',
              ], 'Where'),
            ],
          ),
          _HomeworkSpec(
            'Homework: Review Comparatives and Stories',
            'Review bigger/smaller and short story details.',
            <_QuestionSpec>[
              _QuestionSpec('An elephant is ___ than a mouse.', <String>[
                'Bigger',
                'Smaller',
                'Shorter',
              ], 'Bigger'),
              _QuestionSpec('A story has a beginning, middle and...?', <String>[
                'End',
                'Wall',
                'Spoon',
              ], 'End'),
              _QuestionSpec('The sun is ___ than the moon.', <String>[
                'Bigger',
                'Smaller',
                'Colder',
              ], 'Bigger'),
            ],
          ),
        ],
      };

  static const Map<String, List<String>> _extraChallengeTitles =
      <String, List<String>>{
        'grade_1_science': <String>[
          'تحدي أصدقاء الحيوانات',
          'تحدي حديقتي الخضراء',
          'تحدي الماء والشمس',
        ],
        'grade_1_english': <String>[
          'تحدي ألواني الجميلة',
          'تحدي أجزاء جسمي',
          'تحدي كلماتي الأولى في الفصل',
        ],
        'grade_2_arabic': <String>[
          'تحدي قراءة القصص',
          'تحدي أسماء الإشارة',
          'تحدي التنوين السريع',
        ],
        'grade_2_math': <String>[
          'تحدي الجمع الذكي',
          'تحدي القياس الدقيق',
          'تحدي بطل الوقت',
        ],
        'grade_2_science': <String>[
          'تحدي دورة الفراشة',
          'تحدي المواد حولنا',
          'تحدي المغناطيس الذكي',
        ],
        'grade_2_english': <String>[
          'تحدي الأرقام والأيام',
          'تحدي الحيوانات الأليفة',
          'تحدي جملتي الأولى',
        ],
        'grade_3_arabic': <String>[
          'تحدي المفرد والمثنى والجمع',
          'تحدي الضمائر',
          'تحدي الفهم القرائي',
        ],
        'grade_3_math': <String>[
          'تحدي القسمة والباقي',
          'تحدي الكسور',
          'تحدي المسائل الذكية',
        ],
        'grade_3_science': <String>[
          'تحدي الطاقة والكهرباء',
          'تحدي إعادة التدوير',
          'تحدي الضوء والظل',
        ],
        'grade_3_english': <String>[
          'تحدي أماكن المدينة',
          'تحدي الروتين اليومي',
          'تحدي أدوات الاستفهام',
        ],
      };

  // ---------------------------------------------------------------------------
  // Grade 3 second expansion (appended after every existing spec so lesson,
  // homework and challenge ids 1..6 keep their meaning and saved progress
  // stays valid): Grade 3 lessons 6 -> 8, homeworks 6 -> 8 (3 questions
  // each), challenges 4 -> 6 per subject. Quiz pools stay capped at 8.
  // ---------------------------------------------------------------------------

  static const Map<String, List<_LessonSpec>> _grade3MoreLessons =
      <String, List<_LessonSpec>>{
        'grade_3_arabic': <_LessonSpec>[
          _LessonSpec(
            'علامات الترقيم والتنقيط',
            'نستخدم النقطة والفاصلة وعلامة الاستفهام في كتابتنا.',
            12,
          ),
          _LessonSpec(
            'كتابة رسالة شكر قصيرة',
            'نكتب رسالة شكر مرتبة من ثلاث جمل واضحة.',
            13,
          ),
        ],
        'grade_3_math': <_LessonSpec>[
          _LessonSpec(
            'الضرب في ١٠ و١٠٠',
            'نضرب الأعداد في عشرة ومئة ونلاحظ إضافة الأصفار.',
            13,
          ),
          _LessonSpec(
            'قياس الأطوال بالمتر والسنتيمتر',
            'نقارن الأطوال ونحول بين المتر والسنتيمتر.',
            14,
          ),
        ],
        'grade_3_science': <_LessonSpec>[
          _LessonSpec(
            'الليل والنهار والفصول الأربعة',
            'دوران الأرض يصنع الليل والنهار والفصول تغير العام.',
            13,
          ),
          _LessonSpec(
            'الموارد الطبيعية والماء النظيف',
            'نحافظ على الماء والهواء والشمس ونرشد استهلاكها.',
            12,
          ),
        ],
        'grade_3_english': <_LessonSpec>[
          _LessonSpec(
            'Jobs in My Town',
            'Doctor, teacher and farmer: jobs and where they work.',
            12,
          ),
          _LessonSpec(
            'In, On and Under',
            'Say where things are: in the bag, on the table, under the bed.',
            13,
          ),
        ],
      };

  static const Map<String, List<_HomeworkSpec>>
  _grade3MoreHomeworks = <String, List<_HomeworkSpec>>{
    'grade_3_arabic': <_HomeworkSpec>[
      _HomeworkSpec(
        'واجب علامات الترقيم',
        'اختر علامة الترقيم الصحيحة لكل جملة.',
        <_QuestionSpec>[
          _QuestionSpec('ما علامة نهاية الجملة الاستفهامية؟', <String>[
            '؟',
            '.',
            ',',
          ], '؟'),
          _QuestionSpec(
            'أين نضع الفاصلة في جملة «اشتريت قلماً وكتاباً»؟',
            <String>['بين قلماً وكتاباً', 'في أول الجملة', 'لا حاجة لها'],
            'بين قلماً وكتاباً',
          ),
          _QuestionSpec('ما علامة نهاية الجملة الخبرية؟', <String>[
            '.',
            '؟',
            '!',
          ], '.'),
        ],
      ),
      _HomeworkSpec(
        'واجب ترتيب الجمل وكتابتها',
        'رتب الكلمات واختر الجملة الصحيحة.',
        <_QuestionSpec>[
          _QuestionSpec('رتب: «المدرسة إلى المعلم ذهب»', <String>[
            'ذهب المعلم إلى المدرسة',
            'المعلم المدرسة إلى ذهب',
            'إلى ذهب المدرسة المعلم',
          ], 'ذهب المعلم إلى المدرسة'),
          _QuestionSpec('أي جملة تبدأ باسم؟', <String>[
            'الشمس مشرقة',
            'تشرق الشمس صباحاً',
            'انظر إلى الشمس',
          ], 'الشمس مشرقة'),
          _QuestionSpec('أكمل برسالة شكر: «شكراً يا معلمي لأنك»', <String>[
            'تساعدني دائماً',
            'نمت أمس',
            'بعيد عني',
          ], 'تساعدني دائماً'),
        ],
      ),
    ],
    'grade_3_math': <_HomeworkSpec>[
      _HomeworkSpec(
        'واجب الضرب في عشرة ومئة',
        'طبق الضرب في ١٠ و١٠٠ بسرعة.',
        <_QuestionSpec>[
          _QuestionSpec('6 × 10 = ؟', <String>['60', '16', '600'], '60'),
          _QuestionSpec('9 × 10 = ؟', <String>['90', '19', '900'], '90'),
          _QuestionSpec('5 × 100 = ؟', <String>['500', '50', '150'], '500'),
        ],
      ),
      _HomeworkSpec(
        'واجب القياس والوقت',
        'قارن الأطوال واحسب الدقائق.',
        <_QuestionSpec>[
          _QuestionSpec('كم سنتيمتراً في المتر الواحد؟', <String>[
            '100',
            '10',
            '1000',
          ], '100'),
          _QuestionSpec('ربع ساعة كم دقيقة؟', <String>['15', '30', '60'], '15'),
          _QuestionSpec('ما الأطول: متر أم 90 سنتيمتراً؟', <String>[
            'المتر',
            '90 سنتيمتراً',
            'متساويان',
          ], 'المتر'),
        ],
      ),
    ],
    'grade_3_science': <_HomeworkSpec>[
      _HomeworkSpec(
        'واجب الليل والنهار والفصول',
        'اختر الإجابة عن دوران الأرض والفصول.',
        <_QuestionSpec>[
          _QuestionSpec('ما سبب تعاقب الليل والنهار؟', <String>[
            'دوران الأرض حول نفسها',
            'حركة القمر',
            'نمو الشجرة',
          ], 'دوران الأرض حول نفسها'),
          _QuestionSpec('كم فصلاً في السنة؟', <String>['4', '2', '12'], '4'),
          _QuestionSpec('في أي فصل تنضج الثمار غالباً؟', <String>[
            'الصيف',
            'الشتاء البارد فقط',
            'لا تنضج أبداً',
          ], 'الصيف'),
        ],
      ),
      _HomeworkSpec(
        'واجب حماية الماء والموارد',
        'اختر الطريقة الصحيحة لحماية مواردنا.',
        <_QuestionSpec>[
          _QuestionSpec('كيف نحافظ على الماء؟', <String>[
            'ترشيد استعماله وعدم إهداره',
            'ترك الصنبور مفتوحاً',
            'رمي النفايات في النهر',
          ], 'ترشيد استعماله وعدم إهداره'),
          _QuestionSpec('أي مورد طبيعي لا ينفد بسرعة؟', <String>[
            'الشمس',
            'الفحم',
            'البترول',
          ], 'الشمس'),
          _QuestionSpec('ماذا نفعل بزجاجة بلاستيك فارغة؟', <String>[
            'نعيد تدويرها',
            'نرميها في النهر',
            'نحرقها في الصف',
          ], 'نعيد تدويرها'),
        ],
      ),
    ],
    'grade_3_english': <_HomeworkSpec>[
      _HomeworkSpec(
        'Homework: Jobs Around Us',
        'Choose the job and workplace words.',
        <_QuestionSpec>[
          _QuestionSpec('A doctor works in a...?', <String>[
            'Hospital',
            'Bakery',
            'Garage',
          ], 'Hospital'),
          _QuestionSpec('A farmer grows...?', <String>[
            'Vegetables',
            'Books',
            'Cars',
          ], 'Vegetables'),
          _QuestionSpec('A teacher helps us...?', <String>[
            'Learn',
            'Sleep',
            'Hide',
          ], 'Learn'),
        ],
      ),
      _HomeworkSpec(
        'Homework: In, On and Under',
        'Choose the correct position word.',
        <_QuestionSpec>[
          _QuestionSpec('The book is ___ the table.', <String>[
            'On',
            'Under the sea',
            'Between yesterday',
          ], 'On'),
          _QuestionSpec('The cat is ___ the bed.', <String>[
            'Under',
            'On yesterday',
            'At seven',
          ], 'Under'),
          _QuestionSpec('The keys are ___ my bag.', <String>[
            'In',
            'Over the moon',
            'Behind school yesterday',
          ], 'In'),
        ],
      ),
    ],
  };

  static const Map<String, List<String>>
  _grade3MoreChallengeTitles = <String, List<String>>{
    'grade_3_arabic': <String>['تحدي علامات الترقيم', 'تحدي كاتب الجمل الصغير'],
    'grade_3_math': <String>['تحدي الضرب في عشرة', 'تحدي المقاييس والوقت'],
    'grade_3_science': <String>['تحدي الليل والنهار', 'تحدي حماية الموارد'],
    'grade_3_english': <String>['تحدي المهن من حولي', 'تحدي الكلمات المكانية'],
  };
}

class _LessonSpec {
  const _LessonSpec(this.title, this.description, this.minutes);
  final String title;
  final String description;
  final int minutes;
}

class _QuestionSpec {
  const _QuestionSpec(this.question, this.options, this.correct);
  final String question;
  final List<String> options;
  final String correct;
}

class _HomeworkSpec {
  const _HomeworkSpec(this.title, this.description, this.questions);
  final String title;
  final String description;
  final List<_QuestionSpec> questions;
}
