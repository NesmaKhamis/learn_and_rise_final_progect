import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

import '../../../core/imports/common_imports.dart';
import '../../../core/routing/route_arguments.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../data/models/models.dart';
import '../../../data/services/app_progress_service.dart';

/// Resolves the playable video URL for a lesson.
///
/// Falls back to the curated YouTube links per lesson topic and finally to
/// a YouTube search-results URL (rendered gracefully by
/// [LessonVideoScreen] when it cannot be embedded).
String resolveLessonVideoUrl({
  required Lesson lesson,
  required Subject subject,
}) {
  if (lesson.videoUrl != null && lesson.videoUrl!.trim().isNotEmpty) {
    return lesson.videoUrl!.trim();
  }
  if (lesson.title.contains('الحروف المفقودة')) {
    return 'https://youtu.be/0DNh2CYMy_Y';
  }
  if (lesson.title.contains('بناء الكلمات')) {
    return 'https://youtu.be/jlPK4Cg49Vg';
  }
  if (lesson.title.contains('جمع')) {
    return 'https://youtu.be/IhkRM33kb7E';
  }
  if (lesson.title.contains('طرح')) {
    return 'https://youtu.be/ypsHZmPa_3o';
  }
  if (lesson.title.contains('ضرب')) {
    return 'https://youtu.be/PjWVYQLPU_U';
  }

  final String query = Uri.encodeComponent(
    '${subject.title} ${lesson.title} للأطفال',
  );
  return 'https://www.youtube.com/results?search_query=$query';
}

/// True for direct media-file URLs/assets playable by `video_player`
/// (as opposed to YouTube watch links or non-playable pages).
bool isDirectVideoUrl(String url) {
  final String path =
      Uri.tryParse(url)?.path.toLowerCase() ?? url.toLowerCase();
  return path.endsWith('.mp4') ||
      path.endsWith('.mov') ||
      path.endsWith('.webm') ||
      path.endsWith('.m4v') ||
      url.startsWith('assets/');
}

/// In-app lesson video player.
///
/// YouTube links play embedded via `youtube_player_flutter` (hybrid
/// composition disabled for reliable Android WebView playback); direct
/// media files play via `video_player`; anything else (e.g. YouTube search
/// pages) degrades gracefully to a friendly card with an external-open
/// button instead of crashing.
class LessonVideoScreen extends StatefulWidget {
  const LessonVideoScreen({super.key, required this.args});

  final LessonVideoArgs args;

  @override
  State<LessonVideoScreen> createState() => _LessonVideoScreenState();
}

class _LessonVideoScreenState extends State<LessonVideoScreen> {
  YoutubePlayerController? _playerController;
  VideoPlayerController? _videoController;
  bool _youtubeReady = false;
  bool _videoFailed = false;

  Lesson get lesson => widget.args.lesson;
  Subject get subject => widget.args.subject;
  String get videoUrl => widget.args.videoUrl;

  Color get _accentColor {
    switch (subject.id.toLowerCase()) {
      case 'arabic':
        return ChildColors.arabic;
      case 'math':
        return ChildColors.math;
      case 'science':
        return ChildColors.science;
      case 'english':
        return ChildColors.english;
      default:
        return ChildColors.primaryOrange;
    }
  }

  @override
  void initState() {
    super.initState();
    final String? videoId = YoutubePlayer.convertUrlToId(videoUrl);
    if (videoId != null && videoId.isNotEmpty) {
      _playerController = YoutubePlayerController(
        initialVideoId: videoId,
        flags: const YoutubePlayerFlags(
          autoPlay: false,
          mute: false,
          enableCaption: true,
          captionLanguage: 'ar',
          forceHD: false,
          // Virtual displays avoid the black-screen/hybrid-composition
          // playback failures seen on several Android devices.
          useHybridComposition: false,
        ),
      );
    } else if (isDirectVideoUrl(videoUrl)) {
      _initDirectVideo();
    }
  }

  Future<void> _initDirectVideo() async {
    final VideoPlayerController controller = videoUrl.startsWith('http')
        ? VideoPlayerController.networkUrl(Uri.parse(videoUrl))
        : VideoPlayerController.asset(videoUrl);
    _videoController = controller;
    try {
      await controller.initialize();
      if (!mounted) return;
      setState(() {});
    } catch (_) {
      if (!mounted) return;
      setState(() => _videoFailed = true);
    }
  }

  @override
  void dispose() {
    _playerController?.dispose();
    _videoController?.dispose();
    super.dispose();
  }

  Future<void> _openExternally() async {
    final Uri uri = Uri.parse(videoUrl);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      await launchUrl(uri, mode: LaunchMode.platformDefault);
    }
  }

  Future<void> _markCompleted() async {
    await AppProgressService.instance.completeLesson(
      subjectId: subject.id,
      lessonId: lesson.id,
    );
    Get.snackbar(
      'رائع يا بطل! 🎉',
      'أنجزت الدرس وحصلت على +${AppProgressService.lessonCompletionPoints} نقطة '
          'و+${AppProgressService.lessonCompletionStars} نجمة',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: ChildColors.primaryOrange,
      colorText: Colors.white,
      margin: const EdgeInsets.all(AppSpacing.cardSpacing),
      borderRadius: AppSpacing.radiusMedium,
      duration: const Duration(seconds: 2),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color accent = _accentColor;

    return Scaffold(
      backgroundColor: ChildColors.softCreamBg,
      body: SafeArea(
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            children: <Widget>[
              const SizedBox(height: AppSpacing.xs),
              CustomAppBar(
                title: 'مشاهدة الدرس',
                onBackPressed: () => Get.back(),
              ),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenPadding,
                    AppSpacing.xs,
                    AppSpacing.screenPadding,
                    AppSpacing.sectionSpacing,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      _buildHeroCard(accent),
                      const SizedBox(height: AppSpacing.cardSpacing),
                      _buildPlayerCard(accent),
                      const SizedBox(height: AppSpacing.cardSpacing),
                      _buildAboutCard(accent),
                      const SizedBox(height: AppSpacing.cardSpacing),
                      _buildTipCard(accent),
                      const SizedBox(height: AppSpacing.sectionSpacing),
                      _buildCompleteButton(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroCard(Color accent) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardSpacing),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: <Color>[
            Color.alphaBlend(
              accent.withValues(alpha: 0.16),
              ChildColors.cardWhite,
            ),
            ChildColors.cardWhite,
          ],
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
        border: Border.all(color: accent.withValues(alpha: 0.16), width: 1.2),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: accent.withValues(alpha: 0.14),
            blurRadius: 20,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
                ),
                child: Icon(
                  Icons.play_circle_fill_rounded,
                  color: accent,
                  size: 30,
                ),
              ),
              const SizedBox(width: AppSpacing.elementSpacing),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      lesson.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 19.sp,
                        fontWeight: FontWeight.w900,
                        color: ChildColors.textDark,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subject.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w600,
                        color: ChildColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.elementSpacing),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
                child: Text(
                  '${lesson.durationMinutes} دقيقة',
                  style: TextStyle(
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w700,
                    color: accent,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: ChildColors.sunnyYellow.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      Icons.star_rounded,
                      size: 13,
                      color: ChildColors.sunnyYellow,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '+${AppProgressService.lessonCompletionPoints} نقطة عند الإنجاز',
                      style: TextStyle(
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w700,
                        color: ChildColors.textDark,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPlayerCard(Color accent) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
        // YouTube/direct video keep a 16:9 stage; the fallback card sizes
        // to its content so it can never overflow on small screens.
        child: _playerController != null
            ? AspectRatio(
                aspectRatio: 16 / 9,
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    YoutubePlayer(
                      controller: _playerController!,
                      showVideoProgressIndicator: true,
                      progressIndicatorColor: ChildColors.primaryOrange,
                      progressColors: ProgressBarColors(
                        playedColor: ChildColors.primaryOrange,
                        handleColor: ChildColors.primaryOrange,
                        bufferedColor: Colors.white.withValues(alpha: 0.5),
                        backgroundColor: Colors.white.withValues(alpha: 0.25),
                      ),
                      onReady: () {
                        if (mounted) {
                          setState(() => _youtubeReady = true);
                        }
                      },
                    ),
                    if (!_youtubeReady) _buildLoadingOverlay(accent),
                  ],
                ),
              )
            : (_videoController != null && !_videoFailed)
            ? _buildDirectVideoPlayer(accent)
            : _buildFallbackPlayer(accent),
      ),
    );
  }

  Widget _buildLoadingOverlay(Color accent) {
    return Container(
      color: Colors.black.withValues(alpha: 0.55),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const CircularProgressIndicator(color: Colors.white),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'جارٍ تحميل الفيديو...',
              style: TextStyle(
                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDirectVideoPlayer(Color accent) {
    final VideoPlayerController controller = _videoController!;
    final bool isInitialized = controller.value.isInitialized;

    if (!isInitialized) {
      return AspectRatio(
        aspectRatio: 16 / 9,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: <Color>[accent, accent.withValues(alpha: 0.75)],
            ),
          ),
          child: _buildLoadingOverlay(accent),
        ),
      );
    }

    return AspectRatio(
      aspectRatio: controller.value.aspectRatio > 0
          ? controller.value.aspectRatio
          : 16 / 9,
      child: GestureDetector(
        onTap: () {
          if (controller.value.isPlaying) {
            controller.pause();
          } else {
            controller.play();
          }
          setState(() {});
        },
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            VideoPlayer(controller),
            Center(
              child: AnimatedOpacity(
                opacity: controller.value.isPlaying ? 0 : 1,
                duration: const Duration(milliseconds: 200),
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: const BoxDecoration(
                    color: Colors.black45,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 40,
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: VideoProgressIndicator(
                controller,
                allowScrubbing: true,
                padding: const EdgeInsets.all(AppSpacing.xs),
                colors: VideoProgressColors(
                  playedColor: ChildColors.primaryOrange,
                  bufferedColor: Colors.white.withValues(alpha: 0.5),
                  backgroundColor: Colors.white.withValues(alpha: 0.25),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFallbackPlayer(Color accent) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: <Color>[accent, accent.withValues(alpha: 0.75)],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.cardSpacing),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Icon(
              Icons.smart_display_rounded,
              color: Colors.white,
              size: 52,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'هذا الدرس متاح عبر رابط فيديو خارجي',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'اضغط الزر التالي لمشاهدة الشرح، ثم عُد هنا لإنجاز الدرس.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12.sp,
                color: Colors.white.withValues(alpha: 0.9),
                height: 1.4,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            ElevatedButton.icon(
              onPressed: _openExternally,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: accent,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
              ),
              icon: const Icon(Icons.open_in_new_rounded, size: 18),
              label: const Text('فتح الفيديو'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAboutCard(Color accent) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardSpacing),
      decoration: BoxDecoration(
        color: ChildColors.cardWhite,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.menu_book_rounded, color: accent, size: 20),
              const SizedBox(width: AppSpacing.xs),
              Text(
                'عن الدرس',
                style: TextStyle(
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w800,
                  color: ChildColors.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            lesson.description.isNotEmpty
                ? lesson.description
                : 'شاهد الشرح بهدوء وتابع الخطوات خطوة بخطوة، ثم اضغط زر الإنجاز عندما تفهم الدرس جيداً.',
            style: TextStyle(
              fontSize: 13.sp,
              height: 1.6,
              color: ChildColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTipCard(Color accent) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.cardSpacing),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
        border: Border.all(color: accent.withValues(alpha: 0.16)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(Icons.lightbulb_outline_rounded, color: accent, size: 22),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'نصيحة البطل: أعد مشاهدة الأجزاء الصعبة، وحل الاختبار بعد الفيديو لتثبيت ما تعلمته.',
              style: TextStyle(
                fontSize: 12.5.sp,
                height: 1.55,
                color: ChildColors.textDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompleteButton() {
    return ValueListenableBuilder<AppProgressSnapshot>(
      valueListenable: AppProgressService.instance.progress,
      builder: (BuildContext context, AppProgressSnapshot snapshot, _) {
        final bool isCompleted = AppProgressService.instance.isLessonCompleted(
          lesson.id,
        );

        return SizedBox(
          height: 56,
          child: ElevatedButton.icon(
            onPressed: isCompleted ? null : _markCompleted,
            style: ElevatedButton.styleFrom(
              backgroundColor: isCompleted
                  ? ChildColors.mintGreen
                  : ChildColors.primaryOrange,
              foregroundColor: Colors.white,
              disabledBackgroundColor: ChildColors.mintGreen,
              disabledForegroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
              ),
            ),
            icon: Icon(
              isCompleted
                  ? Icons.check_circle_rounded
                  : Icons.emoji_events_rounded,
            ),
            label: Text(
              isCompleted
                  ? 'تم إنجاز الدرس! أحسنت يا بطل 🎉'
                  : 'أنجزت الدرس واكسب +${AppProgressService.lessonCompletionPoints} نقطة',
              style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w800),
            ),
          ),
        );
      },
    );
  }
}
