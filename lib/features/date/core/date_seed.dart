import '../data/date_interests.dart';
import '../data/mock_date_spots.dart';
import '../data/mock_date_stories.dart';
import '../data/mock_date_users.dart';
import '../data/mock_questions.dart';
import '../models/date_question_model.dart';
import '../models/date_spot_model.dart';
import '../models/date_story_model.dart';
import 'date_models.dart';

const datePromptQuestions = <String>[
  'أفضل موعد بسيط بالنسبة لي هو…', 'لن تتوقع عني أنني…',
  'أبحث عن شخص…', 'أغنية عالقة في رأسي…',
];
const dateGoals = <String>['علاقة جدية', 'تعارف خفيف', 'صداقة أولاً', 'لست متأكداً بعد'];
const datePhotoGlyphs = <String>[
  '🦋','🌸','🌺','💃','🎧','🌊','🏔️','🌙','☕','🎻','🍜','⚽','📚','💎','🎨','🚀',
];
const dateGifts = <DateGift>[
  DateGift('rose', '🌹', 'وردة', 10), DateGift('coffee', '☕', 'قهوة', 15),
  DateGift('spark', '✨', 'بريق', 25), DateGift('cake', '🍰', 'حلوى', 40),
  DateGift('crown', '👑', 'تاج', 80), DateGift('rocket', '🚀', 'صاروخ', 150),
];
const coinPacks = <CoinPack>[
  CoinPack(100, '1.99\$'), CoinPack(350, '4.99\$', 'الأكثر طلباً'),
  CoinPack(900, '9.99\$', '+20% هدية'),
];
const dateIcebreakers = <String>[
  'أهلاً! ما أفضل شيء حدث لك هذا الأسبوع؟', 'قهوة أم شاي؟ ☕',
  'لو تسافر غداً، أين؟ ✈️', 'ما آخر أغنية سمعتها؟ 🎵', 'أخبرني شيئاً غريباً عنك 😄',
];
const dateReportReasons = <String>[
  'محتوى غير لائق', 'تحرّش أو إساءة', 'انتحال شخصية', 'يبدو قاصراً', 'سبام أو إعلان',
];
const dateCities = <String, String>{
  'الجزائر': '🇩🇿', 'الدار البيضاء': '🇲🇦', 'تونس': '🇹🇳', 'دبي': '🇦🇪',
  'الدوحة': '🇶🇦', 'باريس': '🇫🇷', 'لندن': '🇬🇧', 'طوكيو': '🇯🇵',
};

List<String> get dateInterestOptions => List<String>.from(dateInterests);
List<DateSpotModel> get dateSpots => mockDateSpots;
List<DateStoryModel> get dateStories => mockDateStories;
List<DateQuestionModel> get dateQuestions => dailyQuestions;

const liveReplyLines = <List<String>>[
  ['أهلاً! أخيراً شخص لطيف 😄', 'صوتك واضح والصورة ممتازة!', 'أنا من الجزائر، وأنت؟', 'نكمل في الرسائل؟ 💫'],
  ['هاي! كيف يومك؟ ☕', 'أعمل مصممة، وأنت؟', 'أسمع موسيقى طوال اليوم 🎵', 'كانت مكالمة لطيفة ✨'],
  ['مرحباً من دبي! 🌆', 'الجو حار جداً اليوم', 'أحب القهوة المختصة ☕', 'سعيد بالتعرف عليك 🙌'],
  ['سلام! أول مكالمة لي هنا 😅', 'أدرس هندسة معلوماتية', 'ألعب كرة القدم كل أسبوع 🏋️', 'يلا نكمل في الشات 💬'],
];

DateProfile seedMe() => DateProfile(
      id: 'me', name: 'رباح', age: 25, gender: DateGender.man,
      photos: const ['💻', '🎧', '🏔️'], city: 'الجزائر', flag: '🇩🇿',
      bio: 'مطوّر تطبيقات. أحب السفر والقهوة والموسيقى الهادئة.',
      job: 'مطوّر Flutter', school: 'جامعة الجزائر', goal: 'علاقة جدية',
      interests: const ['💻 تقنية', '✈️ سفر', '🎵 موسيقى'],
      prompts: const {'أفضل موعد بسيط بالنسبة لي هو…': 'قهوة طويلة وحديث أطول ☕'},
      distanceKm: 0, lastActive: DateTime.now(),
    );

DateProfile _p({
  required String id, required String name, required int age, required DateGender gender,
  required List<String> photos, required String city, required String flag,
  required String bio, required String job, required List<String> interests,
  required double km, required bool verified, required bool likesYou,
  required String goal, required Map<String, String> prompts,
}) => DateProfile(
      id: id, name: name, age: age, gender: gender, photos: photos, city: city, flag: flag,
      bio: bio, job: job, interests: interests, distanceKm: km, verified: verified,
      likesYou: likesYou, goal: goal, prompts: prompts,
      lastActive: DateTime.now().subtract(Duration(minutes: id.hashCode.abs() % 240)),
    );

List<DateProfile> seedPool() {
  final base = <DateProfile>[
    _p(id: 'p1', name: 'ليلى', age: 24, gender: DateGender.woman,
        photos: const ['🦋', '🌸', '🌺'], city: 'الجزائر', flag: '🇩🇿',
        bio: 'مصممة جرافيك. القهوة أولاً، ثم نتحدث عن السفر.', job: 'مصممة جرافيك',
        interests: const ['✈️ سفر', '☕ قهوة', '🎬 سينما'], km: 4, verified: true,
        likesYou: true, goal: 'علاقة جدية',
        prompts: const {'أبحث عن شخص…': 'يضحكني بصدق ويحترم وقتي.'}),
    _p(id: 'p2', name: 'أمينة', age: 22, gender: DateGender.woman,
        photos: const ['🌸', '📚'], city: 'تونس', flag: '🇹🇳',
        bio: 'طالبة طب ورسامة. أحب المكتبات القديمة.', job: 'طالبة طب',
        interests: const ['📚 كتب', '🎬 سينما'], km: 12, verified: false, likesYou: true,
        goal: 'صداقة أولاً', prompts: const {'لن تتوقع عني أنني…': 'أرسم الوجوه أفضل من الأسماء.'}),
    _p(id: 'p3', name: 'نورة', age: 27, gender: DateGender.woman,
        photos: const ['💎', '☕', '📚'], city: 'الدوحة', flag: '🇶🇦',
        bio: 'مستشارة أعمال. أقرأ كتاباً كل أسبوع.', job: 'مستشارة أعمال',
        interests: const ['📚 كتب', '💻 تقنية', '☕ قهوة'], km: 28, verified: true,
        likesYou: false, goal: 'علاقة جدية',
        prompts: const {'أفضل موعد بسيط بالنسبة لي هو…': 'معرض كتب ثم عشاء هادئ.'}),
    _p(id: 'p4', name: 'سارة', age: 23, gender: DateGender.woman,
        photos: const ['🎻', '🌙'], city: 'الجزائر', flag: '🇩🇿',
        bio: 'عازفة كمان. الموسيقى لغة لا تخطئ.', job: 'موسيقية',
        interests: const ['🎵 موسيقى', '📚 كتب'], km: 6, verified: true, likesYou: true,
        goal: 'تعارف خفيف', prompts: const {'أغنية عالقة في رأسي…': 'Clair de Lune — دائماً.'}),
    _p(id: 'p5', name: 'يوسف', age: 28, gender: DateGender.man,
        photos: const ['🎧', '🚀'], city: 'دبي', flag: '🇦🇪',
        bio: 'مهندس صوت ودي جي. أسهر لأجل الموسيقى.', job: 'مهندس صوت',
        interests: const ['🎵 موسيقى', '💻 تقنية', '🎮 ألعاب'], km: 34, verified: true,
        likesYou: false, goal: 'لست متأكداً بعد',
        prompts: const {'لن تتوقع عني أنني…': 'أطبخ أفضل مما أمزج.'}),
    _p(id: 'p6', name: 'مهدي', age: 26, gender: DateGender.man,
        photos: const ['⚽', '🏔️'], city: 'الدار البيضاء', flag: '🇲🇦',
        bio: 'مدرب لياقة ورحّالة جبلي.', job: 'مدرب لياقة',
        interests: const ['🏋️ رياضة', '✈️ سفر'], km: 18, verified: false, likesYou: true,
        goal: 'صداقة أولاً', prompts: const {'أفضل موعد بسيط بالنسبة لي هو…': 'مشي طويل عند الغروب.'}),
    _p(id: 'p7', name: 'كينجي', age: 29, gender: DateGender.man,
        photos: const ['🍜', '🌊'], city: 'طوكيو', flag: '🇯🇵',
        bio: 'طاهٍ ومصور شوارع.', job: 'طاهٍ', interests: const ['✈️ سفر', '🎬 سينما'],
        km: 900, verified: true, likesYou: false, goal: 'تعارف خفيف',
        prompts: const {'أبحث عن شخص…': 'يجرّب الطعام الغريب معي.'}),
    _p(id: 'p8', name: 'ريم', age: 25, gender: DateGender.woman,
        photos: const ['🎨', '🌺', '☕'], city: 'الجزائر', flag: '🇩🇿',
        bio: 'رسامة وأعمل في الاستوديو صباحاً.', job: 'رسامة',
        interests: const ['🎨 فن', '☕ قهوة', '🎵 موسيقى'], km: 3, verified: true,
        likesYou: true, goal: 'علاقة جدية',
        prompts: const {'أفضل موعد بسيط بالنسبة لي هو…': 'رسم مشترك في مقهى.'}),
    _p(id: 'p9', name: 'هبة', age: 30, gender: DateGender.woman,
        photos: const ['📚', '🌙'], city: 'لندن', flag: '🇬🇧',
        bio: 'مترجمة. أعيش بين لغتين.', job: 'مترجمة',
        interests: const ['📚 كتب', '✈️ سفر'], km: 700, verified: false, likesYou: true,
        goal: 'علاقة جدية', prompts: const {'لن تتوقع عني أنني…': 'أحفظ الشعر أكثر من الأغاني.'}),
    _p(id: 'p10', name: 'أنس', age: 24, gender: DateGender.man,
        photos: const ['🚀', '💻'], city: 'الجزائر', flag: '🇩🇿',
        bio: 'مطوّر ألعاب indie.', job: 'مطوّر ألعاب',
        interests: const ['🎮 ألعاب', '💻 تقنية'], km: 9, verified: false, likesYou: false,
        goal: 'صداقة أولاً', prompts: const {'أبحث عن شخص…': 'يحب اللعب التعاوني.'}),
  ];

  for (var i = 0; i < mockDateUsers.length; i++) {
    final u = mockDateUsers[i];
    base.add(DateProfile(
      id: 'm_${u.id}', name: u.name, age: u.age,
      gender: i.isEven ? DateGender.woman : DateGender.man,
      photos: u.photos.isEmpty ? const ['🙂'] : u.photos,
      city: dateCities.keys.elementAt(i % dateCities.length),
      flag: dateCities.values.elementAt(i % dateCities.length),
      bio: u.bio, job: u.jobTitle ?? '', school: u.education ?? '',
      interests: u.interests, distanceKm: 2 + (i * 7) % 45,
      verified: u.isVerified, online: u.isOnline, likesYou: i % 3 != 2,
      goal: dateGoals[i % dateGoals.length],
      prompts: {datePromptQuestions[i % datePromptQuestions.length]: u.bio},
      lastActive: DateTime.now().subtract(Duration(minutes: i * 17)),
    ));
  }
  return base;
}
