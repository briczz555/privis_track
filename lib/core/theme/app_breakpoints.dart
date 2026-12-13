/// Titik henti (breakpoint) lebar layar untuk layout responsif.
///
/// Nilai mengikuti guideline Material 3 yang disederhanakan: compact untuk HP,
/// medium untuk tablet, dan expanded/desktop untuk layar lebar.
abstract class AppBreakpoints {
  const AppBreakpoints._();

  /// Tablet ke atas.
  static const medium = 700.0;

  /// Desktop: dashboard memakai layout dua kolom.
  static const expanded = 1000.0;
}
