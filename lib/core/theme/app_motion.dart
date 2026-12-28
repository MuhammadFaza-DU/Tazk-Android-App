import 'package:material_ui/material_ui.dart';

/// Motion tokens, repeated in `DESIGN.md`. The mockups in
/// `docs/superpowers/mockups/revisi` move slower: on a phone that was too long.
class AppMotion {
  AppMotion._();

  /// Press feedback only: going down follows a finger, so it has to keep up.
  /// Coming back up may take its time.
  static const Duration pressDown = Duration(milliseconds: 80);
  static const Duration pressUp = Duration(milliseconds: 180);

  /// Small things that answer a tap: colours, switches, choices, swapped text.
  static const Duration quick = Duration(milliseconds: 200);

  /// What travels: pages, tabs, sheets, rows, ticks.
  static const Duration base = Duration(milliseconds: 300);

  /// Closing is a little quicker than opening.
  static const Duration closing = Duration(milliseconds: 220);

  /// Progress and charts filling up. Nobody waits for these, and growing
  /// slowly is what makes the change readable.
  static const Duration fill = Duration(milliseconds: 600);

  static const Duration celebration = Duration(milliseconds: 1800);

  /// Sets off gently, travels early, and lands softly.
  static const Curve easeStandard = Cubic(0.4, 0.1, 0.1, 1.0);

  /// Loops that go back and forth, such as the loading skeleton.
  static const Curve easeGentle = Cubic(0.4, 0.0, 0.2, 1.0);

  /// Overshoots slightly. Only for rare rewards.
  static const Curve springPop = Cubic(0.34, 1.56, 0.64, 1.0);
}

extension AppMotionContext on BuildContext {
  bool get reduceMotion => MediaQuery.maybeOf(this)?.disableAnimations ?? false;

  /// [duration], or nothing at all with reduced motion.
  Duration motion(Duration duration) => reduceMotion ? Duration.zero : duration;
}
