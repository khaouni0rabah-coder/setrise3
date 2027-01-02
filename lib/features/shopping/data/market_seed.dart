import 'package:flutter/material.dart';

import '../models/market_models.dart';

/// بذرة الماركت بليس — بيانات تجريبية محلية معلنة بصدق في الواجهة.
/// المشاهدات هنا أرقام جلسة تجريبية مزروعة، وتزداد فعليًا مع كل فتح محلي.
class MarketSeedData {
  const MarketSeedData({required this.sellers, required this.listings});
  final List<SellerProfile> sellers;
  final List<MarketListing> listings;
}

abstract final class MarketSeed {
  static MarketSeedData build() => MarketSeedData(
        sellers: _sellers,
        listings: _listings(),
      );

  static DateTime _daysAgo(int d) =>
      DateTime.now().subtract(Duration(days: d, hours: 5));

  static List<SellerProfile> get _sellers => [
        SellerProfile(
          id: 's1',
          displayName: 'أمين ب.',
          wilaya: 'الجزائر العاصمة',
          bio: 'نبيع حاجاتنا المستعملة النظيفة، المعاينة مرحّب بها.',
          rating: 4.8,
          ratingCount: 96,
          salesCount: 132,
          joinedAt: _daysAgo(420),
        ),
        SellerProfile(
          id: 's2',
          displayName: 'نسرين ق.',
          wilaya: 'وهران',
          bio: 'ملابس وأغراض بيت بحالة ممتازة، تغليف careful.',
          rating: 4.9,
          ratingCount: 64,
          salesCount: 87,
          joinedAt: _daysAgo(300),
        ),
        SellerProfile(
          id: 's3',
          displayName: 'يوسف م.',
          wilaya: 'قسنطينة',
          bio: 'إلكترونيات مفحوصة قبل النشر، صور حقيقية.',
          rating: 4.6,
          ratingCount: 41,
          salesCount: 54,
          joinedAt: _daysAgo(260),
        ),
        SellerProfile(
          id: 's4',
          displayName: 'سمية ل.',
          wilaya: 'عنابة',
          bio: 'أغراض أطفال وأثاث خفيف، التسليم يد بيد أو شحن.',
          rating: 4.7,
          ratingCount: 150,
          salesCount: 210,
          joinedAt: _daysAgo(510),
        ),
        SellerProfile(
          id: 's5',
          displayName: 'كريم د.',
          wilaya: 'سطيف',
          bio: 'رياضة وموسيقى — كل شيء مجرّب وموصوف بصدق.',
          rating: 4.5,
          ratingCount: 22,
          salesCount: 33,
          joinedAt: _daysAgo(150),
        ),
        SellerProfile(
          id: 's6',
          displayName: 'أوريكس الرسمي',
          wilaya: 'الجزائر العاصمة',
          bio: 'المتجر الرسمي — منتجات مجددة بضمان 6 أشهر.',
          rating: 4.9,
          ratingCount: 830,
          salesCount: 1240,
          joinedAt: _daysAgo(700),
          isMerchant: true,
        ),
      ];

  static MarketListing _l({
    required String id,
    required String sellerId,
    required String title,
    required String desc,
    required String cat,
    required ListingCondition cond,
    required double price,
    int qty = 1,
    bool offers = true,
    required String wilaya,
    int handling = 2,
    required IconData icon,
    required int seed,
    int gallery = 3,
    Map<String, String> specs = const {},
    int days = 3,
    int views = 120,
    ListingStatus status = ListingStatus.active,
  }) =>
      MarketListing(
        id: id,
        sellerId: sellerId,
        title: title,
        description: desc,
        categoryId: cat,
        condition: cond,
        price: price,
        quantity: cond == ListingCondition.used ? 1 : qty,
        acceptsOffers: offers,
        wilaya: wilaya,
        handlingDays: handling,
        artIcon: icon,
        artSeed: seed,
        galleryCount: gallery,
        specs: {
          'الحالة': cond.label,
          'الموقع التقريبي': wilaya,
          'التجهيز': '$handling أيام',
          ...specs,
        },
        createdAt: _daysAgo(days),
        views: views,
        status: status,
      );

  static List<MarketListing> _listings() => [
        _l(
          id: 'L01', sellerId: 's1',
          title: 'هاتف ذكي 128GB مستعمل نظيف مع العلبة والشاحن الأصلي',
          desc: 'استعمال سنة واحدة، البطارية 91%، الشاشة بلا خدوش '
              '(كان عليه واقي من أول يوم).Cause البيع: الترقية لهاتف آخر. '
              'المعاينة متاحة قبل الدفع عند الاستلام.',
          cat: 'electronics', cond: ListingCondition.used,
          price: 620, wilaya: 'الجزائر العاصمة',
          icon: Icons.smartphone_rounded, seed: 101, gallery: 4,
          specs: {'التخزين': '128GB', 'البطارية': '91%', 'العلبة': 'أصلية'},
          days: 1, views: 840,
        ),
        _l(
          id: 'L02', sellerId: 's3',
          title: 'لابتوب 15.6" i5 جيل 11 RAM 16GB SSD 512 — حالة ممتازة',
          desc: 'مستعمل للدراسة فقط، ما شاف لا قيمنق لا مونتاج ثقيل. '
              'لوحة المفاتيح سليمة والمفصلات محكمة. يُسلّم مع الشاحن '
              'وحقيبة حماية.',
          cat: 'electronics', cond: ListingCondition.used,
          price: 1450, wilaya: 'قسنطينة', handling: 3,
          icon: Icons.laptop_mac_rounded, seed: 102, gallery: 4,
          specs: {'المعالج': 'i5-1135G7', 'الرام': '16GB', 'التخزين': '512GB SSD'},
          days: 2, views: 620,
        ),
        _l(
          id: 'L03', sellerId: 's6',
          title: 'سماعات أوريكس برو مجدّدة بضمان 6 أشهر — مثل الجديدة',
          desc: 'وحدة مرتجعة فحصها فريقنا رسميًا: بطارية جديدة، '
              'وسادات جديدة، وتغليف مغلق. نفس أداء الجديد بسعر أقل.',
          cat: 'electronics', cond: ListingCondition.refurbished,
          price: 95, qty: 12, offers: false, wilaya: 'الجزائر العاصمة',
          icon: Icons.headphones_rounded, seed: 103,
          specs: {'الضمان': '6 أشهر', 'البطارية': 'جديدة', 'التغليف': 'مغلق'},
          days: 4, views: 410,
        ),
        _l(
          id: 'L04', sellerId: 's3',
          title: 'شاشة 24" IPS 75Hz مستعملة — بلا بكسل ميت',
          desc: 'شاشة مكتبية استعمال خفيف، الألوان ممتازة والحواف '
              'سليمة. تُسلّ مع كابل HDMI وقاعدة أصلية.',
          cat: 'electronics', cond: ListingCondition.used,
          price: 310, wilaya: 'قسنطينة',
          icon: Icons.desktop_windows_rounded, seed: 104,
          specs: {'الدقة': 'FHD 1080p', 'التردد': '75Hz', 'المنافذ': 'HDMI + VGA'},
          days: 6, views: 280,
        ),
        _l(
          id: 'L05', sellerId: 's3',
          title: 'جهاز ألعاب منزلي مع يدين و3 أقراص — نظيف جدًا',
          desc: 'الجهاز ما فيه لا drift ولا صوت مروحة زائد. '
              'اليدان أصليتان والأقراص بلا خدوش. البيع كامل كطقم.',
          cat: 'electronics', cond: ListingCondition.used,
          price: 780, wilaya: 'قسنطينة', handling: 3,
          icon: Icons.sports_esports_rounded, seed: 105, gallery: 4,
          specs: {'اليدان': '2 أصليتان', 'الأقراص': '3', 'العلبة': 'موجودة'},
          days: 3, views: 730,
        ),
        _l(
          id: 'L06', sellerId: 's2',
          title: 'جاكيت شتوي رجالي L جديد بالتيكيه — لم يُلبس',
          desc: 'هدية ما ناسبتنيش، التيكيه مازال عليه. خامة مبطنة '
              'مقاومة للرياح، اللون زيتي كما في الصور.',
          cat: 'fashion', cond: ListingCondition.brandNew,
          price: 90, wilaya: 'وهران',
          icon: Icons.checkroom_rounded, seed: 106,
          specs: {'المقاس': 'L', 'اللون': 'زيتي', 'التيكيه': 'موجود'},
          days: 1, views: 190,
        ),
        _l(
          id: 'L07', sellerId: 's2',
          title: 'حذاء رياضي 42 جديد في علبته — مقاس غلط عليّ',
          desc: 'اشتريته أونلاين وطلع ضيق، ما خرجش من البيت. '
              'العلبة والفاتورة موجودان. بيع نهائي بسعر أقل من الشراء.',
          cat: 'fashion', cond: ListingCondition.brandNew,
          price: 110, wilaya: 'وهران',
          icon: Icons.directions_run_rounded, seed: 107,
          days: 9, views: 350, status: ListingStatus.sold,
        ),
        _l(
          id: 'L08', sellerId: 's4',
          title: 'طاولة قهوة خشب زان مستعملة بحالة ممتازة',
          desc: 'خشب زان حقيقي وليس MDF، رجلاها محكمة والسطح '
              'بلا كسور. أثر استعمال خفيف جدًا في الأسفل.',
          cat: 'home', cond: ListingCondition.used,
          price: 120, wilaya: 'عنابة', handling: 4,
          icon: Icons.table_restaurant_rounded, seed: 108,
          specs: {'الخامة': 'خشب زان', 'الأبعاد': '90×50×45 سم'},
          days: 5, views: 240,
        ),
        _l(
          id: 'L09', sellerId: 's4',
          title: 'عربة أطفال قابلة للطي مستعملة نظيفة — فرامل سليمة',
          desc: 'استعمال طفل واحد، القماش مغسول والفرامل تعمل 100%. '
              'تُطوى بحركة واحدة وتدخل في صندوق السيارة.',
          cat: 'kids', cond: ListingCondition.used,
          price: 160, wilaya: 'عنابة',
          icon: Icons.child_friendly_rounded, seed: 109, gallery: 4,
          specs: {'الطي': 'بيد واحدة', 'الفرامل': 'سليمة', 'الحزام': 'خماسي'},
          days: 2, views: 310,
        ),
        _l(
          id: 'L10', sellerId: 's4',
          title: 'مكعبات بناء 300 قطعة كاملة — غسل ونظّف قبل النشر',
          desc: 'الطقم كامل حسب الكتالوج، القطع مغسولة ومعقمة. '
              'العلبة الأصلية موجودة للتخزين.',
          cat: 'kids', cond: ListingCondition.used,
          price: 45, wilaya: 'عنابة',
          icon: Icons.toys_rounded, seed: 110,
          days: 7, views: 150,
        ),
        _l(
          id: 'L11', sellerId: 's5',
          title: 'دراجة هوائية 26" مستعملة — إطارات جديدة هذا الشهر',
          desc: 'الهيكل ألمنيوم بلا صدع، الفرامل والسرعات مضبوطة '
              'عند ميكانيكي قبل النشر. الإطارات جديدة بالفاتورة.',
          cat: 'sports', cond: ListingCondition.used,
          price: 240, wilaya: 'سطيف', handling: 3,
          icon: Icons.pedal_bike_rounded, seed: 111, gallery: 4,
          specs: {'الهيكل': 'ألمنيوم', 'السرعات': '21', 'الإطارات': 'جديدة'},
          days: 4, views: 460,
        ),
        _l(
          id: 'L12', sellerId: 's5',
          title: 'قيثارة كلاسيك 3/4 للمبتدئين مع حقيبة وأوتار احتياط',
          desc: 'مناسبة للتعلم، الصوت سليم والزند مستقيم. '
              'تُسلّ مع حقيبة مبطنة وطقم أوتار احتياطي.',
          cat: 'sports', cond: ListingCondition.used,
          price: 260, wilaya: 'سطيف',
          icon: Icons.music_note_rounded, seed: 112,
          specs: {'المقاس': '3/4', 'الحقيبة': 'مبطنة', 'الإضافات': 'أوتار + ريش'},
          days: 8, views: 200,
        ),
        _l(
          id: 'L13', sellerId: 's1',
          title: 'ساعة يد أنالوج جلد بني — جديدة هدية غير مستعملة',
          desc: 'هدية مكررة، ما تُلبستش نهائيًا. الزجاج سليم '
              'والعلبة الأصلية موجودة. عقارب هادئة بلا تيك تاك.',
          cat: 'accessories', cond: ListingCondition.brandNew,
          price: 180, wilaya: 'الجزائر العاصمة',
          icon: Icons.watch_rounded, seed: 113,
          days: 3, views: 270,
        ),
        _l(
          id: 'L14', sellerId: 's1',
          title: 'حقيبة ظهر لابتوب 15.6" مجدّدة — سحابات مستبدلة',
          desc: 'حقيبة عالية الجودة جدّدناها: سحابات جديدة أصلية '
              'وتنظيف كامل. البطانة الداخلية سليمة 100%.',
          cat: 'bags', cond: ListingCondition.refurbished,
          price: 85, qty: 3, wilaya: 'الجزائر العاصمة',
          icon: Icons.backpack_rounded, seed: 114,
          specs: {'اللابتوب': 'حتى 15.6"', 'السحابات': 'جديدة', 'التنظيف': 'كامل'},
          days: 2, views: 180,
        ),
      ];
}
