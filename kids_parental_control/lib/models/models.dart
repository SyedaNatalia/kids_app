// ── child_model.dart ──────────────────────────────────────────────────
class ChildModel {
  final String id;
  final String name;
  final int age;
  final String avatarUrl;
  final int level;           // 1, 2, or 3
  final int dailyLimitMinutes;
  final int weekendLimitMinutes;
  final String bedtimeStart;  // "21:00"
  final String bedtimeEnd;    // "07:00"
  final List<String> allowedCategories;
  final List<String> blockedKeywords;
  final bool wifiDisableOnTimeout;
  final bool contentFilterEnabled;
  final int totalStars;
  final int streakDays;

  ChildModel({
    required this.id,
    required this.name,
    required this.age,
    required this.avatarUrl,
    required this.level,
    this.dailyLimitMinutes = 60,
    this.weekendLimitMinutes = 90,
    this.bedtimeStart = '21:00',
    this.bedtimeEnd = '07:00',
    this.allowedCategories = const ['videos', 'games', 'stories', 'learn'],
    this.blockedKeywords = const [],
    this.wifiDisableOnTimeout = true,
    this.contentFilterEnabled = true,
    this.totalStars = 0,
    this.streakDays = 0,
  });

  // Age to Level mapper
  static int ageToLevel(int age) {
    if (age <= 5) return 1;
    if (age <= 9) return 2;
    return 3;
  }

  Map<String, dynamic> toMap() => {
    'id': id, 'name': name, 'age': age, 'avatarUrl': avatarUrl,
    'level': level, 'dailyLimitMinutes': dailyLimitMinutes,
    'weekendLimitMinutes': weekendLimitMinutes,
    'bedtimeStart': bedtimeStart, 'bedtimeEnd': bedtimeEnd,
    'allowedCategories': allowedCategories,
    'blockedKeywords': blockedKeywords,
    'wifiDisableOnTimeout': wifiDisableOnTimeout,
    'contentFilterEnabled': contentFilterEnabled,
    'totalStars': totalStars, 'streakDays': streakDays,
  };

  factory ChildModel.fromMap(Map<String, dynamic> map) => ChildModel(
    id: map['id'], name: map['name'], age: map['age'],
    avatarUrl: map['avatarUrl'] ?? '',
    level: map['level'] ?? ChildModel.ageToLevel(map['age']),
    dailyLimitMinutes: map['dailyLimitMinutes'] ?? 60,
    weekendLimitMinutes: map['weekendLimitMinutes'] ?? 90,
    bedtimeStart: map['bedtimeStart'] ?? '21:00',
    bedtimeEnd: map['bedtimeEnd'] ?? '07:00',
    allowedCategories: List<String>.from(map['allowedCategories'] ?? []),
    blockedKeywords: List<String>.from(map['blockedKeywords'] ?? []),
    wifiDisableOnTimeout: map['wifiDisableOnTimeout'] ?? true,
    contentFilterEnabled: map['contentFilterEnabled'] ?? true,
    totalStars: map['totalStars'] ?? 0,
    streakDays: map['streakDays'] ?? 0,
  );
}

// ── usage_report_model.dart ────────────────────────────────────────────
class UsageReport {
  final String childId;
  final DateTime date;
  final int minutesUsed;
  final List<String> contentViewed;
  final List<String> searchesBlocked;
  final Map<String, int> categoryBreakdown; // {'videos': 30, 'games': 20}
  final int starsEarned;
  final String deviceLocation;  // last GPS snapshot

  UsageReport({
    required this.childId,
    required this.date,
    required this.minutesUsed,
    this.contentViewed = const [],
    this.searchesBlocked = const [],
    this.categoryBreakdown = const {},
    this.starsEarned = 0,
    this.deviceLocation = '',
  });
}

// ── content_model.dart ─────────────────────────────────────────────────
class ContentItem {
  final String id;
  final String title;
  final String description;
  final String thumbnailUrl;
  final String contentUrl;
  final String type;          // 'video' | 'game' | 'story' | 'lesson'
  final String category;
  final List<int> levels;     // which age levels can see this
  final List<String> tags;
  final bool isPremium;
  final int durationMinutes;

  ContentItem({
    required this.id,
    required this.title,
    required this.description,
    required this.thumbnailUrl,
    required this.contentUrl,
    required this.type,
    required this.category,
    required this.levels,
    this.tags = const [],
    this.isPremium = false,
    this.durationMinutes = 5,
  });
}

// ── gps_location_model.dart ────────────────────────────────────────────
class GpsLocation {
  final String childId;
  final double latitude;
  final double longitude;
  final DateTime timestamp;
  final double accuracy;
  final String address;

  GpsLocation({
    required this.childId,
    required this.latitude,
    required this.longitude,
    required this.timestamp,
    this.accuracy = 0,
    this.address = '',
  });

  Map<String, dynamic> toMap() => {
    'childId': childId, 'latitude': latitude, 'longitude': longitude,
    'timestamp': timestamp.toIso8601String(),
    'accuracy': accuracy, 'address': address,
  };
}
