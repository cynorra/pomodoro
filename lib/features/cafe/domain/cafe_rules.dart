// Pure rules for the cafe menu: what each item does, how a boost changes the
// points of a session, and how a streak shield covers missed days. Kept free
// of Flutter, Isar and Firebase so it can be unit-tested directly.

enum CafeEffect {
  /// Multiplies the points of the next focus sessions.
  pointBoost,

  /// Keeps the streak alive across a missed day.
  streakShield,
}

class CafeCatalogEntry {
  final String itemId;
  final String nameEn;
  final String nameTr;
  final String icon;
  final int cost;
  final CafeEffect effect;

  /// Listed under food instead of drinks in the menu.
  final bool isFood;

  /// Point multiplier in percent (150 = +50%, 200 = x2); 0 for non-boosts.
  final int boostPercent;

  /// How many focus sessions a boost lasts.
  final int boostSessions;

  const CafeCatalogEntry({
    required this.itemId,
    required this.nameEn,
    required this.nameTr,
    required this.icon,
    required this.cost,
    required this.effect,
    this.boostPercent = 0,
    this.boostSessions = 0,
    this.isFood = false,
  });
}

const cafeCatalog = <CafeCatalogEntry>[
  CafeCatalogEntry(
    itemId: 'tea_green',
    nameEn: 'Green Tea',
    nameTr: 'Yeşil Çay',
    icon: '🍵',
    cost: 25,
    effect: CafeEffect.pointBoost,
    boostPercent: 150,
    boostSessions: 3,
  ),
  CafeCatalogEntry(
    itemId: 'coffee_espresso',
    nameEn: 'Espresso',
    nameTr: 'Espresso',
    icon: '☕',
    cost: 40,
    effect: CafeEffect.pointBoost,
    boostPercent: 200,
    boostSessions: 3,
  ),
  CafeCatalogEntry(
    itemId: 'cake_cheese',
    nameEn: 'Cheesecake',
    nameTr: 'Cheesecake',
    icon: '🍰',
    cost: 100,
    effect: CafeEffect.pointBoost,
    boostPercent: 300,
    boostSessions: 3,
    isFood: true,
  ),
  CafeCatalogEntry(
    itemId: streakShieldId,
    nameEn: 'Croissant',
    nameTr: 'Kruvasan',
    icon: '🥐',
    cost: 60,
    effect: CafeEffect.streakShield,
    isFood: true,
  ),
  CafeCatalogEntry(
    itemId: 'tea_black',
    nameEn: 'Black Tea',
    nameTr: 'Demli Çay',
    icon: '🫖',
    cost: 15,
    effect: CafeEffect.pointBoost,
    boostPercent: 130,
    boostSessions: 3,
  ),
  CafeCatalogEntry(
    itemId: 'ayran',
    nameEn: 'Ayran',
    nameTr: 'Ayran',
    icon: '🥛',
    cost: 20,
    effect: CafeEffect.pointBoost,
    boostPercent: 140,
    boostSessions: 3,
  ),
  CafeCatalogEntry(
    itemId: 'lemonade',
    nameEn: 'Lemonade',
    nameTr: 'Limonata',
    icon: '🍋',
    cost: 30,
    effect: CafeEffect.pointBoost,
    boostPercent: 160,
    boostSessions: 3,
  ),
  CafeCatalogEntry(
    itemId: 'turkish_coffee',
    nameEn: 'Turkish Coffee',
    nameTr: 'Türk Kahvesi',
    icon: '☕',
    cost: 35,
    effect: CafeEffect.pointBoost,
    boostPercent: 170,
    boostSessions: 3,
  ),
  CafeCatalogEntry(
    itemId: 'salep',
    nameEn: 'Salep',
    nameTr: 'Salep',
    icon: '🍶',
    cost: 45,
    effect: CafeEffect.pointBoost,
    boostPercent: 190,
    boostSessions: 3,
  ),
  CafeCatalogEntry(
    itemId: 'latte',
    nameEn: 'Latte',
    nameTr: 'Latte',
    icon: '🥤',
    cost: 50,
    effect: CafeEffect.pointBoost,
    boostPercent: 200,
    boostSessions: 3,
  ),
  CafeCatalogEntry(
    itemId: 'iced_coffee',
    nameEn: 'Iced Coffee',
    nameTr: 'Buzlu Kahve',
    icon: '🧊',
    cost: 55,
    effect: CafeEffect.pointBoost,
    boostPercent: 175,
    boostSessions: 5,
  ),
  CafeCatalogEntry(
    itemId: 'hot_chocolate',
    nameEn: 'Hot Chocolate',
    nameTr: 'Sıcak Çikolata',
    icon: '🍫',
    cost: 65,
    effect: CafeEffect.pointBoost,
    boostPercent: 230,
    boostSessions: 3,
  ),
  CafeCatalogEntry(
    itemId: 'smoothie',
    nameEn: 'Smoothie',
    nameTr: 'Smoothie',
    icon: '🍓',
    cost: 70,
    effect: CafeEffect.pointBoost,
    boostPercent: 240,
    boostSessions: 3,
  ),
  CafeCatalogEntry(
    itemId: 'orange_juice',
    nameEn: 'Orange Juice',
    nameTr: 'Portakal Suyu',
    icon: '🍊',
    cost: 40,
    effect: CafeEffect.pointBoost,
    boostPercent: 140,
    boostSessions: 6,
  ),
  CafeCatalogEntry(
    itemId: 'simit',
    nameEn: 'Simit',
    nameTr: 'Simit',
    icon: '🥯',
    cost: 20,
    effect: CafeEffect.pointBoost,
    boostPercent: 140,
    boostSessions: 3,
    isFood: true,
  ),
  CafeCatalogEntry(
    itemId: 'cookie',
    nameEn: 'Cookie',
    nameTr: 'Kurabiye',
    icon: '🍪',
    cost: 30,
    effect: CafeEffect.pointBoost,
    boostPercent: 160,
    boostSessions: 3,
    isFood: true,
  ),
  CafeCatalogEntry(
    itemId: 'toast',
    nameEn: 'Toast',
    nameTr: 'Tost',
    icon: '🥪',
    cost: 50,
    effect: CafeEffect.pointBoost,
    boostPercent: 150,
    boostSessions: 6,
    isFood: true,
  ),
  CafeCatalogEntry(
    itemId: 'pizza',
    nameEn: 'Pizza Slice',
    nameTr: 'Dilim Pizza',
    icon: '🍕',
    cost: 60,
    effect: CafeEffect.pointBoost,
    boostPercent: 220,
    boostSessions: 3,
    isFood: true,
  ),
  CafeCatalogEntry(
    itemId: 'borek',
    nameEn: 'Borek',
    nameTr: 'Börek',
    icon: '🥟',
    cost: 70,
    effect: CafeEffect.pointBoost,
    boostPercent: 170,
    boostSessions: 6,
    isFood: true,
  ),
  CafeCatalogEntry(
    itemId: 'brownie',
    nameEn: 'Brownie',
    nameTr: 'Brownie',
    icon: '🟫',
    cost: 80,
    effect: CafeEffect.pointBoost,
    boostPercent: 260,
    boostSessions: 3,
    isFood: true,
  ),
  CafeCatalogEntry(
    itemId: 'menemen',
    nameEn: 'Menemen',
    nameTr: 'Menemen',
    icon: '🍳',
    cost: 85,
    effect: CafeEffect.pointBoost,
    boostPercent: 200,
    boostSessions: 5,
    isFood: true,
  ),
  CafeCatalogEntry(
    itemId: 'baklava',
    nameEn: 'Baklava',
    nameTr: 'Baklava',
    icon: '🍯',
    cost: 90,
    effect: CafeEffect.pointBoost,
    boostPercent: 280,
    boostSessions: 3,
    isFood: true,
  ),
  CafeCatalogEntry(
    itemId: 'kunefe',
    nameEn: 'Kunefe',
    nameTr: 'Künefe',
    icon: '🧀',
    cost: 130,
    effect: CafeEffect.pointBoost,
    boostPercent: 300,
    boostSessions: 4,
    isFood: true,
  ),
];

const streakShieldId = 'streak_shield';

CafeCatalogEntry? catalogEntry(String itemId) {
  for (final entry in cafeCatalog) {
    if (entry.itemId == itemId) return entry;
  }
  return null;
}

/// A boost that is currently running.
class ActiveBoost {
  final String itemId;
  final int percent;
  final int sessionsLeft;

  const ActiveBoost({
    required this.itemId,
    required this.percent,
    required this.sessionsLeft,
  });

  Map<String, Object> toJson() => {
        'id': itemId,
        'pct': percent,
        'left': sessionsLeft,
      };

  static ActiveBoost? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    final pct = json['pct'];
    final left = json['left'];
    if (id is! String || pct is! int || left is! int) return null;
    if (left <= 0 || pct <= 100 || pct > 1000) return null;
    return ActiveBoost(itemId: id, percent: pct, sessionsLeft: left);
  }

  /// The boost after one more focus session used it up; null once spent.
  ActiveBoost? afterSession() => sessionsLeft <= 1
      ? null
      : ActiveBoost(
          itemId: itemId,
          percent: percent,
          sessionsLeft: sessionsLeft - 1,
        );
}

/// Points for a session with an optional boost; a boost never lowers them.
int boostedPoints(int base, ActiveBoost? boost) {
  if (boost == null || base <= 0) return base;
  return (base * boost.percent / 100).round();
}

/// The boost a cafe item starts, or null when the item is not a boost.
ActiveBoost? boostFor(String itemId) {
  final entry = catalogEntry(itemId);
  if (entry == null || entry.effect != CafeEffect.pointBoost) return null;
  return ActiveBoost(
    itemId: itemId,
    percent: entry.boostPercent,
    sessionsLeft: entry.boostSessions,
  );
}

/// What a completed focus session does to the streak.
///
/// [daysSinceLast] is the calendar-day gap to the previous study day (1 means
/// yesterday). Every day in between is a missed day; each one is covered by
/// one shield. If there are not enough shields the streak restarts at 1 and
/// no shield is spent.
({int streak, int shieldsUsed}) streakAfterSession({
  required int storedStreak,
  required int daysSinceLast,
  required int shields,
}) {
  if (daysSinceLast <= 0) return (streak: storedStreak, shieldsUsed: 0);
  final missed = daysSinceLast - 1;
  if (missed == 0) return (streak: storedStreak + 1, shieldsUsed: 0);
  if (shields >= missed) {
    return (streak: storedStreak + 1, shieldsUsed: missed);
  }
  return (streak: 1, shieldsUsed: 0);
}

/// True while a stored streak is still alive, counting shields that would
/// cover the missed days.
bool streakAlive({required int daysSinceLast, required int shields}) =>
    daysSinceLast <= 1 || daysSinceLast - 1 <= shields;

/// Short label for a point multiplier: 200 -> "×2", 150 -> "+50%".
String boostLabel(int percent) =>
    percent % 100 == 0 ? '×${percent ~/ 100}' : '+${percent - 100}%';
