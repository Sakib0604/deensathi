/// Page layout of the 604-page Madani mushaf, used by the planner.
// TODO(week2): read juz boundaries from the Quran metadata the build script
// produces from Tanzil, and test this table against it.
abstract final class QuranPages {
  static const int total = 604;
  static const int juzCount = 30;

  /// First page of each juz (para) 1–30.
  static const List<int> juzStartPages = [
    1, 22, 42, 62, 82, 102, 121, 142, 162, 182, //
    201, 222, 242, 262, 282, 302, 322, 342, 362, 382, //
    402, 422, 442, 462, 482, 502, 522, 542, 562, 582, //
  ];

  /// The juz (1–30) that [page] belongs to.
  static int juzOfPage(int page) {
    final p = page.clamp(1, total);
    var juz = 1;
    for (var i = 0; i < juzStartPages.length; i++) {
      if (juzStartPages[i] <= p) juz = i + 1;
    }
    return juz;
  }
}
