import 'date_user_model.dart';

/// نموذج ملف تعريف المواعدة المعروض في بطاقة السحب (SwipeCard/MatchOverlay/DiscoverTab).
/// يمدّ DateUserModel بحقول العرض الخاصة بشاشة السحب (التوافق، التعزيز، المسافة بالكم).
class DatingProfile {
  final String id;
  final String name;
  final int age;
  final String bio;
  final List<String> photos; // أول صورة هي الرئيسية
  final List<String> interests;
  final bool isVerified;
  final bool isOnline;
  final String? job; // المسمى الوظيفي
  final String city;
  final int distanceKm; // المسافة بالكيلومتر
  final int compatibilityPct; // نسبة التوافق 0-100
  final bool isBoosted; // ظاهر بترتيب أعلى (Boost)

  const DatingProfile({
    required this.id,
    required this.name,
    required this.age,
    required this.bio,
    required this.photos,
    required this.interests,
    this.isVerified = false,
    this.isOnline = false,
    this.job,
    this.city = 'الجزائر',
    this.distanceKm = 5,
    this.compatibilityPct = 0,
    this.isBoosted = false,
  });

  /// بناء DatingProfile من DateUserModel القياسي.
  factory DatingProfile.fromUser(DateUserModel u, {int compatibilityPct = 0, bool isBoosted = false}) {
    final km = int.tryParse(u.distance?.split(' ').first ?? '') ?? 5;
    return DatingProfile(
      id: u.id,
      name: u.name,
      age: u.age,
      bio: u.bio,
      photos: u.photos,
      interests: u.interests,
      isVerified: u.isVerified,
      isOnline: u.isOnline,
      job: u.jobTitle,
      city: u.education?.replaceFirst('جامعة ', '') ?? 'الجزائر',
      distanceKm: km,
      compatibilityPct: compatibilityPct,
      isBoosted: isBoosted,
    );
  }

  /// بيانات تجريبية لصفحة "استكشف" (Discover).
  static List<DatingProfile> mockProfiles() => [
        DatingProfile(
          id: 'd1', name: 'سارة', age: 24,
          bio: 'أحب السفر والموسيقى. أبحث عن شخص إيجابي ومغامر ✈️',
          photos: ['🦋', '🌸', '🌺', '💃'],
          interests: ['✈️ سفر', '🎵 موسيقى', '☕ قهوة'],
          isVerified: true, isOnline: true, job: 'مصممة جرافيك',
          city: 'الجزائر', distanceKm: 5, compatibilityPct: 92, isBoosted: true,
        ),
        DatingProfile(
          id: 'd2', name: 'أمين', age: 27,
          bio: 'مطور برمجيات، أحب الرياضة والقراءة 📚💪',
          photos: ['🧑‍💻', '🏀', '📖', '✈️'],
          interests: ['💻 تقنية', '⚽ رياضة', '📚 قراءة'],
          isVerified: true, isOnline: false, job: 'مطور تطبيقات',
          city: 'هواري بومدين', distanceKm: 12, compatibilityPct: 87,
        ),
        DatingProfile(
          id: 'd3', name: 'لينا', age: 22,
          bio: 'طالبة طب، أعشق الرسم والقهوة 🎨☕',
          photos: ['👩‍⚕️', '🎨', '☕', '🌸'],
          interests: ['🎨 فن', '☕ قهوة', '🐶 حيوانات'],
          isVerified: false, isOnline: true, job: 'طالبة طب',
          city: 'الجزائر', distanceKm: 3, compatibilityPct: 78,
        ),
        DatingProfile(
          id: 'd4', name: 'كريم', age: 29,
          bio: 'رائد أعمال، أبحث عن شريكة حياة طموحة 🚀',
          photos: ['👔', '🚀', '🌍', '💼'],
          interests: ['💻 تقنية', '✈️ سفر', '🍳 طبخ'],
          isVerified: true, isOnline: true, job: 'مدير تنفيذي',
          city: 'الجزائر', distanceKm: 8, compatibilityPct: 85, isBoosted: true,
        ),
      ];
}

/// نموذج عنصر قائمة "التطابقات" (MatchesTab): تطابق + بيانات المحادثة الأخيرة.
class MatchModel {
  final String id;
  final String name;
  final String imageUrl; // رابط الصورة (أو emoji يعرضه errorBuilder)
  final bool isNew;
  final bool isOnline;
  final int unreadCount;
  final String? lastMessage;
  final String timeAgo; // نص جاهز للعرض مثل "2h"

  const MatchModel({
    required this.id, required this.name, required this.imageUrl,
    this.isNew = false, this.isOnline = false, this.unreadCount = 0,
    this.lastMessage, this.timeAgo = 'الآن',
  });

  /// بيانات تجريبية لقائمة التطابقات.
  static List<MatchModel> mockMatches() => [
        MatchModel(id: 'm1', name: 'سارة', imageUrl: '🦋',
            isNew: true, isOnline: true, unreadCount: 2,
            lastMessage: 'أهلاً! كيف حالك؟ 😊', timeAgo: '2 س'),
        MatchModel(id: 'm2', name: 'كريم', imageUrl: '👔',
            isNew: true, isOnline: false, timeAgo: '5 س'),
        MatchModel(id: 'm3', name: 'لينا', imageUrl: '🎨',
            isOnline: true, unreadCount: 1,
            lastMessage: 'شكراً على الدعوة 🎨', timeAgo: 'يوم'),
        MatchModel(id: 'm4', name: 'أمين', imageUrl: '🧑‍💻',
            lastMessage: 'قابل للنقاش، راسلني متى تريد', timeAgo: '3 أيام'),
      ];
}
