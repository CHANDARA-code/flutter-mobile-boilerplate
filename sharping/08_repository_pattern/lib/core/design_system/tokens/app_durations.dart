abstract class AppDurations {
  /// 150ms: Micro-interactions, selection toggles, chip highlights, icon rotations.
  static const Duration fast = Duration(milliseconds: 150);

  /// 250ms: Standard component animations, accordion collapses, modal dialogs, drawers.
  static const Duration normal = Duration(milliseconds: 250);

  /// 400ms: Extended screen transitions, complex carousels, page route morphs.
  static const Duration slow = Duration(milliseconds: 400);
}
