/// Compile-time switches for features that arrive in later phases.
abstract final class FeatureFlags {
  /// Boosters cost nothing until the coin economy and rewarded ads exist
  /// (Phases 3 and 4 in docs/PLAN.md).
  static const bool freeBoosters = true;
}

/// Gameplay numbers that are not part of the difficulty curve.
abstract final class GameRules {
  static const int undosPerLevel = 5;
  static const int extraTubesPerLevel = 1;
  static const int coinsPerLevel = 10;
  static const int coinsPerHardLevel = 25;
  static const int coinsPerDaily = 50;
}
