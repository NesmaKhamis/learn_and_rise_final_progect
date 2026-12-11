import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../data/services/app_progress_service.dart';

/// A single XP level on the progression ladder.
class AchievementsLevel {
  const AchievementsLevel(this.index, this.title, this.minPoints);

  final int index;
  final String title;
  final int minPoints;
}

/// Points thresholds per level (index 0 = first level).
const List<AchievementsLevel> achievementsLevels = <AchievementsLevel>[
  AchievementsLevel(0, 'المستوى الأول', 0),
  AchievementsLevel(1, 'المستوى الثاني', 100),
  AchievementsLevel(2, 'المستوى الثالث', 300),
  AchievementsLevel(3, 'المستوى الرابع', 600),
  AchievementsLevel(4, 'المستوى الخامس', 1000),
  AchievementsLevel(5, 'المستوى السادس', 1600),
];

/// Resolved progression state for a given points total.
class LevelProgressInfo {
  const LevelProgressInfo({
    required this.level,
    required this.progressToNext,
    required this.pointsIntoLevel,
    required this.pointsToNextLevel,
    required this.nextLevel,
  });

  final AchievementsLevel level;

  /// 0..1 progress from this level's floor to the next level's floor.
  final double progressToNext;
  final int pointsIntoLevel;
  final int? pointsToNextLevel;
  final AchievementsLevel? nextLevel;
}

/// Computes the current level and XP progress for [totalPoints].
LevelProgressInfo levelForPoints(int totalPoints) {
  int currentIndex = 0;
  for (int i = 0; i < achievementsLevels.length; i++) {
    if (totalPoints >= achievementsLevels[i].minPoints) {
      currentIndex = i;
    }
  }
  final AchievementsLevel level = achievementsLevels[currentIndex];
  final int into = totalPoints - level.minPoints;

  if (currentIndex == achievementsLevels.length - 1) {
    return LevelProgressInfo(
      level: level,
      progressToNext: 1,
      pointsIntoLevel: into,
      pointsToNextLevel: null,
      nextLevel: null,
    );
  }

  final AchievementsLevel next = achievementsLevels[currentIndex + 1];
  final int span = next.minPoints - level.minPoints;
  return LevelProgressInfo(
    level: level,
    progressToNext: span <= 0 ? 1 : (into / span).clamp(0.0, 1.0),
    pointsIntoLevel: into,
    pointsToNextLevel: span - into,
    nextLevel: next,
  );
}

/// Static catalog data for one earnable badge. Unlock state and the
/// remaining requirement are computed live by [resolveBadge].
class BadgeDefinition {
  const BadgeDefinition({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.requirementLabel,
  });

  final String id;
  final String title;
  final String description;
  final IconData icon;
  final Color color;

  /// Static requirement summary, e.g. «اجمع 100 نقطة».
  final String requirementLabel;
}

/// The badge catalog shown on the achievements screen.
const List<BadgeDefinition> badgeDefinitions = <BadgeDefinition>[
  BadgeDefinition(
    id: 'first-lesson',
    title: 'أول خطوة',
    description: 'أكملت أول درس في رحلتك',
    icon: Icons.menu_book_rounded,
    color: ParentColors.accentTeal,
    requirementLabel: 'أكمل درساً واحداً',
  ),
  BadgeDefinition(
    id: 'points-100',
    title: 'نجم صاعد',
    description: 'جمعت 100 نقطة من التعلم',
    icon: Icons.stars_rounded,
    color: ParentColors.warning,
    requirementLabel: 'اجمع 100 نقطة',
  ),
  BadgeDefinition(
    id: 'challenges-5',
    title: 'بطل التحديات',
    description: 'أكملت 5 تحديات بنجاح',
    icon: Icons.emoji_events_rounded,
    color: ParentColors.royalBlue,
    requirementLabel: 'أكمل 5 تحديات',
  ),
  BadgeDefinition(
    id: 'homeworks-5',
    title: 'نجم الواجبات',
    description: 'أكملت 5 واجبات كاملة',
    icon: Icons.assignment_turned_in_rounded,
    color: ParentColors.info,
    requirementLabel: 'أكمل 5 واجبات',
  ),
  BadgeDefinition(
    id: 'streak-5',
    title: 'سلسلة النار',
    description: 'تعلّمت 5 أيام متتالية',
    icon: Icons.local_fire_department_rounded,
    color: ParentColors.danger,
    requirementLabel: 'تعلّم 5 أيام متتالية',
  ),
  BadgeDefinition(
    id: 'stars-25',
    title: 'أسطورة النجوم',
    description: 'جمعت 25 نجمة',
    icon: Icons.workspace_premium_rounded,
    color: ParentColors.chartViolet,
    requirementLabel: 'اجمع 25 نجمة',
  ),
  BadgeDefinition(
    id: 'science-explorer',
    title: 'مستكشف العلوم',
    description: 'أكملت 3 دروس علوم',
    icon: Icons.science_rounded,
    color: ParentColors.accentTeal,
    requirementLabel: 'أكمل 3 دروس علوم',
  ),
  BadgeDefinition(
    id: 'math-hero',
    title: 'بطل الرياضيات',
    description: 'أنجزت 3 أنشطة رياضيات',
    icon: Icons.functions_rounded,
    color: ParentColors.royalBlue,
    requirementLabel: 'أنجز 3 أنشطة رياضيات',
  ),
];

/// Resolved view of one badge against the current progress.
class ResolvedBadge {
  const ResolvedBadge({
    required this.definition,
    required this.unlocked,
    required this.remainingLabel,
  });

  final BadgeDefinition definition;
  final bool unlocked;

  /// Null when unlocked; otherwise «تبقّى X …» for the missing amount.
  final String? remainingLabel;
}

/// Resolves [definition] against the live snapshot/counters.
ResolvedBadge resolveBadge(
  BadgeDefinition definition,
  AppProgressSnapshot snapshot,
  AppProgressService service,
) {
  final bool unlocked = _isUnlocked(definition.id, snapshot, service);
  return ResolvedBadge(
    definition: definition,
    unlocked: unlocked,
    remainingLabel: unlocked
        ? null
        : _remainingLabel(definition.id, snapshot, service),
  );
}

bool _isUnlocked(
  String id,
  AppProgressSnapshot snapshot,
  AppProgressService service,
) {
  switch (id) {
    case 'first-lesson':
      return snapshot.completedLessons >= 1;
    case 'points-100':
      return snapshot.totalPoints >= 100;
    case 'challenges-5':
      return snapshot.completedChallenges >= 5;
    case 'homeworks-5':
      return snapshot.completedHomeworks >= 5;
    case 'streak-5':
      return service.currentStreakDays() >= 5;
    case 'stars-25':
      return snapshot.totalStars >= 25;
    case 'science-explorer':
      return service.completedLessonsForSubject('science') >= 3;
    case 'math-hero':
      return service.completedHomeworksForSubject('math') +
              service.completedChallengesForSubject('math') >=
          3;
    default:
      return false;
  }
}

String? _remainingLabel(
  String id,
  AppProgressSnapshot snapshot,
  AppProgressService service,
) {
  switch (id) {
    case 'first-lesson':
      final int missing = 1 - snapshot.completedLessons;
      return missing > 0 ? 'تبقّى $missing درس' : null;
    case 'points-100':
      final int missing = 100 - snapshot.totalPoints;
      return missing > 0 ? 'تبقّى $missing نقطة' : null;
    case 'challenges-5':
      final int missing = 5 - snapshot.completedChallenges;
      return missing > 0 ? 'تبقّى $missing تحديات' : null;
    case 'homeworks-5':
      final int missing = 5 - snapshot.completedHomeworks;
      return missing > 0 ? 'تبقّى $missing واجبات' : null;
    case 'streak-5':
      final int missing = 5 - service.currentStreakDays();
      return missing > 0 ? 'تبقّى $missing أيام' : null;
    case 'stars-25':
      final int missing = 25 - snapshot.totalStars;
      return missing > 0 ? 'تبقّى $missing نجمة' : null;
    case 'science-explorer':
      final int missing = 3 - service.completedLessonsForSubject('science');
      return missing > 0 ? 'تبقّى $missing دروس علوم' : null;
    case 'math-hero':
      final int done =
          service.completedHomeworksForSubject('math') +
          service.completedChallengesForSubject('math');
      final int missing = 3 - done;
      return missing > 0 ? 'تبقّى $missing أنشطة رياضيات' : null;
    default:
      return null;
  }
}
