/// The three dhikr on the counter, in tab order. [id] is the stored value.
/// [arabic] is shown as written.
enum Dhikr {
  subhanallah('subhanallah', 'سُبْحَانَ اللَّهِ'),
  alhamdulillah('alhamdulillah', 'الْحَمْدُ لِلَّهِ'),
  allahuAkbar('allahuAkbar', 'اللَّهُ أَكْبَرُ');

  const Dhikr(this.id, this.arabic);

  final String id;
  final String arabic;

  static Dhikr? fromId(String id) {
    for (final d in values) {
      if (d.id == id) return d;
    }
    return null;
  }
}

/// Counts per dhikr (kept until reset) and the total for one day (starts
/// again each day).
class TasbihState {
  const TasbihState({
    required this.date,
    this.counts = const {},
    this.todayTotal = 0,
  });

  /// After each prayer: 33 of each.
  static const int target = 33;

  /// The day [todayTotal] belongs to (midnight).
  final DateTime date;
  final Map<Dhikr, int> counts;
  final int todayTotal;

  int countOf(Dhikr dhikr) => counts[dhikr] ?? 0;

  bool isDone(Dhikr dhikr) => countOf(dhikr) >= target;

  /// This state seen on [today]: the day's total starts at 0 on a new day.
  TasbihState on(DateTime today) {
    final day = DateTime(today.year, today.month, today.day);
    return day == date
        ? this
        : TasbihState(date: day, counts: counts, todayTotal: 0);
  }

  TasbihState tapped(Dhikr dhikr, DateTime today) {
    final current = on(today);
    return TasbihState(
      date: current.date,
      counts: {...current.counts, dhikr: current.countOf(dhikr) + 1},
      todayTotal: current.todayTotal + 1,
    );
  }

  /// Back to 0 for [dhikr]; the day's total is kept.
  TasbihState reset(Dhikr dhikr) => TasbihState(
    date: date,
    counts: {...counts, dhikr: 0},
    todayTotal: todayTotal,
  );
}
