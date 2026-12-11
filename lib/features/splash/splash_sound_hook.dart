import 'package:flutter/services.dart';

/// Optional sound/haptic cue hook for the splash welcome moment.
///
/// The app bundles no audio plugin or welcome sound asset, so this hook
/// deliberately degrades to a clean haptic cue only — it never throws and
/// never blocks splash routing. If an `audioplayers`-style plugin and a
/// welcome sound asset are added later, real playback can slot in here
/// behind the same try/catch so splash startup stays crash-free.
class SplashSoundHook {
  SplashSoundHook._();

  /// Plays the welcome cue (haptic-only today). Safe to call unawaited
  /// from `initState`: all platform failures are swallowed.
  static Future<void> playWelcomeCue() async {
    try {
      await HapticFeedback.mediumImpact();
    } catch (_) {
      // No haptics available (tests/desktop): visual animation continues.
    }
  }
}
