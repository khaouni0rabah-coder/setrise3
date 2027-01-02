import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/catalog_models.dart';
import '../models/commerce_models.dart';

/// بيانات مزروعة واقعية — المتجر يفتح ممتلئًا منذ أول إطار.
/// هذا مستودع محلي تجريبي صادق: لا انتحال backend حقيقي.
class ShopSeedData {
  const ShopSeedData({
    required this.categories,
    required this.products,
    required this.reviews,
    required this.coupons,
    required this.addresses,
    required this.banners,
  });

  final List<ShopCategory> categories;
  final List<Product> products;
  final List<Review> reviews;
  final List<Coupon> coupons;
  final List<Address> addresses;
  final List<PromoBanner> banners;
}

abstract final class ShopSeed {
  static ShopSeedData build() {
    return ShopSeedData(
      categories: _categories,
      products: _products(),
      reviews: _reviews(),
      coupons: _coupons,
      addresses: _addresses,
      banners: _banners,
    );
  }

  // ── أدوات ──
  static DateTime _daysAgo(int d) =>
      DateTime.now().subtract(Duration(days: d, hours: 3));
  static DateTime _hoursLater(int h) => DateTime.now().add(Duration(hours: h));

  /// توزيع نجوم مشتق من المتوسط — مجموع يساوي reviewCount تمامًا.
  static Map<int, int> _breakdown(double rating, int total) {
    final weights = <int, double>{};
    var sum = 0.0;
    for (var s = 5; s >= 1; s--) {
      final d = (rating - s).abs();
      final w = math.exp(-d * d * 1.8);
      weights[s] = w;
      sum += w;
    }
    final counts = <int, int>{};
    var assigned = 0;
    for (var s = 5; s >= 2; s--) {
      final c = (total * weights[s]! / sum).round();
      counts[s] = c;
      assigned += c;
    }
    counts[1] = total - assigned;
    if (counts[1]! < 0) {
      counts[2] = counts[2]! + counts[1]!;
      counts[1] = 0;
    }
    return counts;
  }

  static VariantGroup _colors(Map<String, int> swatches) => VariantGroup(
        id: 'color',
        name: 'اللون',
        options: [
          for (final e in swatches.entries)
            VariantOption(id: e.key, label: e.key, swatch: Color(e.value)),
        ],
      );

  static VariantGroup _sizes(List<String> labels) => VariantGroup(
        id: 'size',
        name: 'المقاس',
        options: [
          for (final l in labels) VariantOption(id: l, label: l),
        ],
      );

  static Product _p({
    required String id,
    required String title,
    required String brand,
    required String cat,
    required double price,
    double? was,
    required double rating,
    required int reviews,
    required int sold,
    int stock = 60,
    bool freeShip = true,
    bool cod = true,
    int days = 3,
    required IconData icon,
    required int seed,
    int gallery = 4,
    List<String> tags = const [],
    Map<String, String> specs = const {},
    List<VariantGroup> groups = const [],
    int? flashHours,
  }) =>
      Product(
        id: id,
        title: title,
        brand: brand,
        categoryId: cat,
        price: price,
        compareAtPrice: was,
        rating: rating,
        reviewCount: reviews,
        ratingCounts: _breakdown(rating, reviews),
        soldCount: sold,
        stock: stock,
        freeShipping: freeShip,
        codAvailable: cod,
        shipsInDays: days,
        description:
            '$title من $brand — اختيار ذكي بجودة تفوق السعر. '
            'منتج مفحوص ضمن ضمان SetRise مع إرجاع مجاني خلال 15 يومًا '
            'ودعم عربي على مدار الساعة.',
        specs: specs,
        tags: tags,
        artIcon: icon,
        artSeed: seed,
        galleryCount: gallery,
        variantGroups: groups,
        isFlashDeal: flashHours != null,
        flashEndsAt: flashHours == null ? null : _hoursLater(flashHours),
      );

  static Review _r(
    String id,
    String pid,
    String author,
    int stars,
    String text, {
    int days = 3,
    bool verified = true,
    int helpful = 0,
    int photos = 0,
    String? variant,
  }) =>
      Review(
        id: id,
        productId: pid,
        author: author,
        rating: stars,
        text: text,
        date: _daysAgo(days),
        verifiedPurchase: verified,
        helpfulCount: helpful,
        photos: photos,
        variantLabel: variant,
      );

  // ── الفئات ──
  static const List<ShopCategory> _categories = [
    ShopCategory(id: 'electronics', name: 'إلكترونيات', icon: Icons.headphones_rounded),
    ShopCategory(id: 'fashion', name: 'أزياء', icon: Icons.checkroom_rounded),
    ShopCategory(id: 'home', name: 'المنزل والمطبخ', icon: Icons.kitchen_rounded),
    ShopCategory(id: 'beauty', name: 'الجمال والعناية', icon: Icons.spa_rounded),
    ShopCategory(id: 'sports', name: 'رياضة', icon: Icons.fitness_center_rounded),
    ShopCategory(id: 'kids', name: 'أطفال وألعاب', icon: Icons.toys_rounded),
    ShopCategory(id: 'accessories', name: 'إكسسوارات', icon: Icons.watch_rounded),
    ShopCategory(id: 'bags', name: 'حقائب وسفر', icon: Icons.luggage_rounded),
  ];

  // ── الكتالوج: 26 منتجًا ──
  static List<Product> _products() => [
        _p(
          id: 'p01',
          title: 'سماعات أوريكس برو اللاسلكية بعزل ضوضاء ANC وبطارية 40 ساعة',
          brand: 'أوريكس', cat: 'electronics',
          price: 149, was: 329, rating: 4.8, reviews: 3240, sold: 12800,
          stock: 8, icon: Icons.headphones_rounded, seed: 1, gallery: 5,
          flashHours: 6,
          tags: ['سماعات', 'بلوتوث', 'عزل ضوضاء'],
          specs: {'البطارية': '40 ساعة', 'البلوتوث': '5.4', 'عمق العزل': '-45dB', 'الشحن': 'سريع USB-C'},
          groups: [_colors({'أسود': 0xFF1C1C1E, 'أبيض': 0xFFF2F2F2, 'كحلي': 0xFF1E3A5F})],
        ),
        _p(
          id: 'p02',
          title: 'ساعة فولت S9 الذكية بشاشة AMOLED ومقاومة ماء IP68',
          brand: 'فولت', cat: 'electronics',
          price: 199, was: 459, rating: 4.7, reviews: 2110, sold: 8600,
          icon: Icons.watch_rounded, seed: 2, gallery: 5, flashHours: 12,
          tags: ['ساعة ذكية', 'رياضة', 'صحة'],
          specs: {'الشاشة': 'AMOLED 1.96"', 'البطارية': '10 أيام', 'المقاومة': 'IP68', 'المكالمات': 'بلوتوث'},
          groups: [_colors({'أسود': 0xFF1C1C1E, 'فضي': 0xFFC9CDD3, 'وردي': 0xFFE8B4B8})],
        ),
        _p(
          id: 'p03',
          title: 'شاحن نوردك 65W GaN ثلاثي المنافذ شحن سريع للابتوب والجوال',
          brand: 'نوردك', cat: 'electronics',
          price: 89, was: 159, rating: 4.9, reviews: 1830, sold: 15200,
          icon: Icons.bolt_rounded, seed: 3,
          tags: ['شاحن', 'GaN', 'سفر'],
          specs: {'القدرة': '65W', 'المنافذ': '2×USB-C + USB-A', 'التقنية': 'GaN III', 'الحماية': 'حرارية ذكية'},
        ),
        _p(
          id: 'p04',
          title: 'كاميرا لومينا المنزلية 2K بمتابعة الحركة ورؤية ليلية ملونة',
          brand: 'لومينا', cat: 'electronics',
          price: 129, was: 249, rating: 4.6, reviews: 980, sold: 4300,
          icon: Icons.videocam_rounded, seed: 4,
          tags: ['كاميرا', 'أمان', 'منزل ذكي'],
          specs: {'الدقة': '2K QHD', 'التتبع': '360° ذكي', 'الرؤية الليلية': 'ملونة', 'التخزين': 'SD حتى 256GB'},
        ),
        _p(
          id: 'p05',
          title: 'لوحة مفاتيح زينو الميكانيكية RGB بتبديل سريع للسويتشات',
          brand: 'زينو', cat: 'electronics',
          price: 219, was: 389, rating: 4.7, reviews: 1420, sold: 5100,
          icon: Icons.keyboard_rounded, seed: 5, gallery: 5,
          tags: ['قيمنق', 'ميكانيكية', 'RGB'],
          specs: {'التخطيط': '75% عربي/إنجليزي', 'الاتصال': 'سلكي + 2.4G + BT', 'البطارية': '4000mAh', 'Hot-swap': 'نعم'},
          groups: [const VariantGroup(id: 'switch', name: 'نوع السويتش', options: [
            VariantOption(id: 'red', label: 'أحمر خطي'),
            VariantOption(id: 'brown', label: 'بني tactile'),
            VariantOption(id: 'blue', label: 'أزرق نقر', priceDelta: 10),
          ])],
        ),
        _p(
          id: 'p06',
          title: 'باور بانك أطلس 20000mAh بشحن سريع 22.5W وشاشة نسبة',
          brand: 'أطلس', cat: 'electronics',
          price: 119, was: 199, rating: 4.8, reviews: 2650, sold: 11400,
          icon: Icons.battery_charging_full_rounded, seed: 6,
          tags: ['باور بانك', 'شحن', 'سفر'],
          specs: {'السعة': '20000mAh', 'الخرج': '22.5W', 'المنافذ': '3', 'الطيران': 'مسموح'},
        ),
        _p(
          id: 'p07',
          title: 'جاكيت بيلا الشتوي المبطن مقاوم للرياح بياقة عالية',
          brand: 'بيلا', cat: 'fashion',
          price: 179, was: 349, rating: 4.5, reviews: 760, sold: 2900,
          icon: Icons.checkroom_rounded, seed: 7,
          tags: ['جاكيت', 'شتاء', 'رجال'],
          specs: {'الخامة': 'بوليستر مبطن', 'المقاومة': 'رياح + رذاذ', 'الجيوب': '4 داخلية وخارجية'},
          groups: [
            _sizes(['S', 'M', 'L', 'XL', 'XXL']),
            _colors({'أسود': 0xFF1C1C1E, 'زيتي': 0xFF4B5320, 'جملي': 0xFFC19A6B}),
          ],
        ),
        _p(
          id: 'p08',
          title: 'حذاء رياضي خفيف بنعل مرن وامتصاص صدمات للجري اليومي',
          brand: 'أطلس', cat: 'fashion',
          price: 139, was: 269, rating: 4.6, reviews: 1980, sold: 9700,
          icon: Icons.directions_run_rounded, seed: 8, gallery: 5,
          tags: ['حذاء', 'جري', 'رياضة'],
          specs: {'الوزن': '240غ', 'النعل': 'EVA مرن', 'التهوية': 'شبك علوي'},
          groups: [
            _sizes(['40', '41', '42', '43', '44', '45']),
            _colors({'أسود': 0xFF1C1C1E, 'أبيض': 0xFFF2F2F2, 'رمادي': 0xFF8A8F98}),
          ],
        ),
        _p(
          id: 'p09',
          title: 'قميص قطني أوفرسايز 240غ بقصّة عصرية وألوان ثابتة',
          brand: 'بيلا', cat: 'fashion',
          price: 69, was: 129, rating: 4.4, reviews: 640, sold: 3800,
          icon: Icons.dry_cleaning_rounded, seed: 9,
          tags: ['قميص', 'قطن', 'كاجوال'],
          specs: {'الخامة': 'قطن 100% 240غ', 'القصّة': 'Oversize', 'العناية': 'غسيل بارد'},
          groups: [
            _sizes(['S', 'M', 'L', 'XL']),
            _colors({'أبيض': 0xFFF2F2F2, 'أسود': 0xFF1C1C1E, 'بيج': 0xFFD9C7A7}),
          ],
        ),
        _p(
          id: 'p10',
          title: 'فستان صيفي بنقشة زهور وخامة باردة بطول ميدي',
          brand: 'بيلا', cat: 'fashion',
          price: 119, was: 229, rating: 4.7, reviews: 890, sold: 3200,
          icon: Icons.woman_rounded, seed: 10,
          tags: ['فستان', 'صيف', 'نسائي'],
          specs: {'الخامة': 'فيسكوز بارد', 'الطول': 'ميدي', 'البطانة': 'نعم'},
          groups: [_sizes(['S', 'M', 'L', 'XL'])],
        ),
        _p(
          id: 'p11',
          title: 'طقم قدور جرانيت 9 قطع غير لاصق مناسب لجميع المواقد',
          brand: 'كوزي', cat: 'home',
          price: 249, was: 499, rating: 4.8, reviews: 1210, sold: 6800,
          stock: 9, icon: Icons.soup_kitchen_rounded, seed: 11, gallery: 5,
          flashHours: 24,
          tags: ['قدور', 'مطبخ', 'جرانيت'],
          specs: {'القطع': '9', 'الطلاء': 'جرانيت 5 طبقات', 'التوافق': 'غاز + كهرباء + إندكشن', 'الغسالة': 'آمن'},
        ),
        _p(
          id: 'p12',
          title: 'مكنسة لاسلكية 25kPa بفلتر HEPA وبطارية 45 دقيقة',
          brand: 'كوزي', cat: 'home',
          price: 329, was: 649, rating: 4.6, reviews: 870, sold: 2400,
          icon: Icons.cleaning_services_rounded, seed: 12,
          tags: ['مكنسة', 'لاسلكية', 'تنظيف'],
          specs: {'الشفط': '25kPa', 'البطارية': '45 دقيقة', 'الفلتر': 'HEPA قابل للغسل', 'الوزن': '1.6كغ'},
        ),
        _p(
          id: 'p13',
          title: 'مصباح مكتب LED بذراع مرن و3 درجات إضاءة ولمس ذكي',
          brand: 'لومينا', cat: 'home',
          price: 59, was: 99, rating: 4.5, reviews: 1500, sold: 7600,
          icon: Icons.desk_rounded, seed: 13,
          tags: ['مصباح', 'مكتب', 'دراسة'],
          specs: {'الإضاءة': '3 درجات', 'التحكم': 'لمس', 'الذراع': 'مرن 360°', 'المنفذ': 'USB شحن'},
        ),
        _p(
          id: 'p14',
          title: 'منظم مطبخ دوّار 360° بطبقتين للتوابل والعبوات',
          brand: 'كوزي', cat: 'home',
          price: 45, was: 85, rating: 4.3, reviews: 2200, sold: 13800,
          icon: Icons.rotate_right_rounded, seed: 14,
          tags: ['تنظيم', 'مطبخ', 'توابل'],
          specs: {'الدوران': '360°', 'الطبقات': '2', 'الخامة': 'ABS متين', 'القطر': '25سم'},
        ),
        _p(
          id: 'p15',
          title: 'سيروم فيتامين C المركّز 30مل لتوحيد اللون والنضارة',
          brand: 'لومي', cat: 'beauty',
          price: 79, was: 149, rating: 4.7, reviews: 3100, sold: 16400,
          icon: Icons.water_drop_rounded, seed: 15,
          tags: ['سيروم', 'فيتامين C', 'عناية'],
          specs: {'التركيز': '15%', 'الحجم': '30مل', 'مناسب لـ': 'جميع أنواع البشرة', 'خالٍ من': 'العطور والبارابين'},
        ),
        _p(
          id: 'p16',
          title: 'مجفف شعر أيوني 1600W بـ3 حرارات وملقط تصفيف مغناطيسي',
          brand: 'لومي', cat: 'beauty',
          price: 149, was: 299, rating: 4.6, reviews: 1120, sold: 4900,
          icon: Icons.air_rounded, seed: 16,
          tags: ['مجفف', 'شعر', 'تصفيف'],
          specs: {'القدرة': '1600W', 'التقنية': 'أيونية', 'الحرارات': '3 + بارد', 'الوزن': '480غ'},
        ),
        _p(
          id: 'p17',
          title: 'طقم فرش مكياج 12 قطعة بشعيرات ناعمة وحقيبة سفر',
          brand: 'لومي', cat: 'beauty',
          price: 65, was: 125, rating: 4.5, reviews: 980, sold: 5600,
          icon: Icons.brush_rounded, seed: 17,
          tags: ['مكياج', 'فرش', 'أدوات'],
          specs: {'القطع': '12 فرشاة + حقيبة', 'الشعيرات': 'صناعية ناعمة', 'المقبض': 'مطلي مقاوم'},
        ),
        _p(
          id: 'p18',
          title: 'حزام مقاومة رياضي 5 مستويات لتمارين المنزل والسحب',
          brand: 'أطلس', cat: 'sports',
          price: 39, was: 79, rating: 4.6, reviews: 2890, sold: 18200,
          icon: Icons.fitness_center_rounded, seed: 18,
          tags: ['مقاومة', 'تمارين', 'منزل'],
          specs: {'المستويات': '5', 'الخامة': 'لاتكس طبيعي', 'الحقيبة': 'مرفقة', 'الدليل': 'تمارين عربي'},
        ),
        _p(
          id: 'p19',
          title: 'زجاجة ماء حافظة للحرارة 1 لتر ستانلس مزدوج الجدار',
          brand: 'أطلس', cat: 'sports',
          price: 55, was: 99, rating: 4.8, reviews: 1900, sold: 12100,
          icon: Icons.local_drink_rounded, seed: 19,
          tags: ['زجاجة', 'حافظ حرارة', 'رياضة'],
          specs: {'السعة': '1 لتر', 'الحفظ': 'بارد 24س / حار 12س', 'الخامة': 'ستانلس 316', 'مانع تسريب': 'نعم'},
          groups: [_colors({'أسود': 0xFF1C1C1E, 'أبيض': 0xFFF2F2F2, 'أخضر': 0xFF2E7D5B})],
        ),
        _p(
          id: 'p20',
          title: 'دمبل قابل للتعديل 20كغ بتثبيت سريع وأقراص مطلية',
          brand: 'أطلس', cat: 'sports',
          price: 289, was: 499, rating: 4.7, reviews: 560, sold: 1900,
          cod: false, days: 5, freeShip: false,
          icon: Icons.fitness_center_rounded, seed: 20,
          tags: ['دمبل', 'أوزان', 'قوة'],
          specs: {'الوزن': 'حتى 20كغ', 'التثبيت': 'صامولة أمان', 'الطلاء': 'مطاط هادئ'},
        ),
        _p(
          id: 'p21',
          title: 'مكعبات بناء تعليمية 500 قطعة آمنة للأطفال 4+ سنوات',
          brand: 'زينو كيدز', cat: 'kids',
          price: 89, was: 169, rating: 4.9, reviews: 2340, sold: 9800,
          icon: Icons.toys_rounded, seed: 21, gallery: 5,
          tags: ['ألعاب', 'تعليم', 'بناء'],
          specs: {'القطع': '500', 'العمر': '4+', 'الخامة': 'ABS خالٍ من BPA', 'الدليل': '20 نموذجًا'},
        ),
        _p(
          id: 'p22',
          title: 'سيارة تحكم عن بعد بهلوانية 360° بإضاءة وبطارية مزدوجة',
          brand: 'زينو كيدز', cat: 'kids',
          price: 109, was: 199, rating: 4.5, reviews: 1230, sold: 6100,
          icon: Icons.directions_car_rounded, seed: 22,
          tags: ['سيارة', 'تحكم', 'أطفال'],
          specs: {'الدوران': '360°', 'البطاريات': '2× قابلة للشحن', 'المدى': '30م', 'الإضاءة': 'LED'},
        ),
        _p(
          id: 'p23',
          title: 'نظارة شمسية بولارايزد UV400 بإطار خفيف مرن',
          brand: 'نوردك', cat: 'accessories',
          price: 75, was: 159, rating: 4.4, reviews: 860, sold: 4700,
          icon: Icons.sunny_rounded, seed: 23,
          tags: ['نظارة', 'شمس', 'صيف'],
          specs: {'الحماية': 'UV400', 'العدسات': 'بولارايزد', 'الإطار': 'TR90 مرن', 'الجراب': 'مرفق'},
          groups: [_colors({'أسود': 0xFF1C1C1E, 'بني': 0xFF6B4A2B, 'كحلي': 0xFF1E3A5F})],
        ),
        _p(
          id: 'p24',
          title: 'محفظة جلد طبيعي بحماية RFID و12 خانة للبطاقات',
          brand: 'نوردك', cat: 'accessories',
          price: 95, was: 189, rating: 4.6, reviews: 1340, sold: 7200,
          icon: Icons.wallet_rounded, seed: 24,
          tags: ['محفظة', 'جلد', 'هدية'],
          specs: {'الخامة': 'جلد طبيعي', 'RFID': 'حماية مدمجة', 'الخانات': '12 بطاقة', 'العلبة': 'هدية فاخرة'},
          groups: [_colors({'بني': 0xFF6B4A2B, 'أسود': 0xFF1C1C1E})],
        ),
        _p(
          id: 'p25',
          title: 'حقيبة ظهر مقاومة للماء بمنفذ USB وجيب لابتوب 15.6"',
          brand: 'أطلس', cat: 'bags',
          price: 135, was: 259, rating: 4.7, reviews: 1670, sold: 8900,
          icon: Icons.backpack_rounded, seed: 25, gallery: 5,
          tags: ['حقيبة', 'لابتوب', 'سفر'],
          specs: {'اللابتوب': 'حتى 15.6"', 'المقاومة': 'ماء ورذاذ', 'USB': 'منفذ تمرير', 'السعة': '28 لتر'},
          groups: [_colors({'أسود': 0xFF1C1C1E, 'رمادي': 0xFF6E7681})],
        ),
        _p(
          id: 'p26',
          title: 'حقيبة سفر 20 بوصة بعجلات صامتة وقفل TSA ومقبض ألمنيوم',
          brand: 'أطلس', cat: 'bags',
          price: 259, was: 479, rating: 4.6, reviews: 720, sold: 2600,
          cod: false, days: 5, stock: 7,
          icon: Icons.luggage_rounded, seed: 26, gallery: 5, flashHours: 8,
          tags: ['سفر', 'حقيبة', 'عجلات'],
          specs: {'المقاس': '20" مقصورة', 'العجلات': 'دوارة صامتة', 'القفل': 'TSA', 'الهيكل': 'PC مقاوم'},
          groups: [_colors({'أسود': 0xFF1C1C1E, 'فضي': 0xFFC9CDD3, 'أزرق': 0xFF274690})],
        ),
      ];

  // ── التقييمات: 30 تقييمًا واقعيًا موزعًا — نصوص عربية سليمة ──
  static List<Review> _reviews() => [
        _r('r01', 'p01', 'أبو محمد', 5, 'وصل قبل الموعد بيومين والتغليف ممتاز. العزل يفوق التوقعات بهذه الفئة السعرية، استخدمته في الطائرة وكتم صوت المحركات تمامًا. البطارية صمدت أسبوع كامل استخدام يومي.', days: 2, helpful: 184, photos: 3, variant: 'أسود'),
        _r('r02', 'p01', 'سارة ع.', 5, 'الصوت نقي والباس عميق بدون تشويه. مريحة حتى بعد 3 ساعات متواصلة. الشحن السريع أنقذني أكثر من مرة — 10 دقائق تعطي ساعات.', days: 5, helpful: 96, photos: 1, variant: 'أبيض'),
        _r('r03', 'p01', 'خالد الشمري', 4, 'ممتازة عمومًا، لكن التطبيق يحتاج ترجمة عربية أفضل. الميكروفون في المكالمات جيد وليس استثنائيًا. مقابل السعر؟ صفقة رابحة.', days: 9, helpful: 61, variant: 'كحلي'),
        _r('r04', 'p01', 'نورة', 5, 'ثاني طلب لي — الأولى أهديتها لأخوي وطلبت لنفسي. جودة التصنيع متينة والمفصلات معدن وليست بلاستيك رخيص.', days: 14, helpful: 43, photos: 2, variant: 'أسود'),
        _r('r05', 'p01', 'عبدالله', 3, 'العزل جيد لكن وضع الشفافية فيه هسهسة خفيفة تلاحظها في الهدوء. الموسيقى ممتازة. أرجعت الأولى واستبدلوها بدون نقاش — خدمة محترمة.', days: 21, helpful: 28, verified: false),
        _r('r06', 'p02', 'ريم', 5, 'الشاشة AMOLED فعليًا وسطوعها تحت الشمس ممتاز. تتبع النوم دقيق وقارنته بسوار طبي. الإشعارات العربية تظهر صحيحة بدون تقطيع.', days: 3, helpful: 122, photos: 2, variant: 'وردي'),
        _r('r07', 'p02', 'فهد', 4, 'بطارية 8 أيام مع رفع المعصم مفعّل — قريبة من المعلن. المكالمات عبر الساعة واضحة والطرف الآخر ما لاحظ الفرق. السوار الجلد يتعرق صيفًا.', days: 8, helpful: 77, variant: 'أسود'),
        _r('r08', 'p02', 'أم يوسف', 5, 'طلبتها لزوجتي وقاعدة تستخدمها للجيم. مقاومة الماء حقيقية — تسبح فيها ولا مشكلة. التوصيل كان 3 أيام للرياض.', days: 16, helpful: 54, variant: 'فضي'),
        _r('r09', 'p08', 'محمد الغامدي', 5, 'خفيف فعلًا كأنك حافي، لكن دعم الكعب ممتاز. مشيت فيه 10كم أول أسبوع بدون أي احتكاك. المقاس مضبوط حسب الجدول.', days: 4, helpful: 143, photos: 2, variant: '42، أسود'),
        _r('r10', 'p08', 'سلطان', 4, 'مريح للجري الخفيف اليومي. للماراثون أشوف يحتاج دعم أكثر. النعل صامد 3 أشهر استخدام كثيف وما ظهرت علامات تآكل.', days: 12, helpful: 68, variant: '44، رمادي'),
        _r('r11', 'p08', 'عمر', 2, 'المقاس أصغر من المعتاد بنص درجة — اطلب أكبر من مقاسك. الجودة جيدة لكن ضيق أول أسبوع كان مزعج. الاستبدال تم لكنه أخذ وقتًا.', days: 19, helpful: 91, variant: '41، أبيض'),
        _r('r12', 'p11', 'أم عبدالعزيز', 5, 'الجرانيت حقيقي وليس طلاء خفيف — قليت بيض بدون نقطة زيت وما لصق. المقابض ما تسخن. أفضل شراء مطبخ هالسنة بلا منافس.', days: 2, helpful: 210, photos: 4),
        _r('r13', 'p11', 'هند', 5, 'وصلت مغلفة بفقاعات مزدوجة ولا خدش. الأغطية محكمة والقدر الكبير يكفي عائلة 6 أشخاص. الإندكشن يشتغل عليها بكفاءة.', days: 7, helpful: 88, photos: 1),
        _r('r14', 'p11', 'أبو راكان', 4, 'ممتازة مقابل السعر. الطلاء يحتاج ملعقة سيليكون للحفاظ عليه — المعدن يخدشه مع الوقت مثل أي جرانيت. أنظفها بإسفنجة ناعمة.', days: 15, helpful: 52),
        _r('r15', 'p15', 'لمى', 5, 'بشرتي حساسة وجربت فيتامين C كثير يحرقني — هذا لطيف وما سبب احمرار. بعد 6 أسابيع التصبغات حول الفم خفت بشكل واضح. سأعيد الطلب أكيد.', days: 3, helpful: 167, photos: 2),
        _r('r16', 'p15', 'دانة', 4, 'الملمس خفيف ويمتص بسرعة بدون لزوجة. النضارة ملحوظة من أول أسبوع. القطارة تحتاج تحسين — تسحب كمية قليلة.', days: 10, helpful: 73),
        _r('r17', 'p15', 'الجوهرة', 5, 'التغليف معتم يحمي الفيتامين من الأكسدة — تفصيل يدل على شركة تفهم. اللون ما تغير خلال شهرين استخدام.', days: 24, helpful: 59, photos: 1),
        _r('r18', 'p21', 'أم لين', 5, 'أفضل استثمار لوقت الأطفال! بنتي 5 سنوات تبني ساعة كاملة بدون ما تطلب الآيباد. القطع محكمة وما فيها حواف حادة. الألوان زاهية وثابتة.', days: 1, helpful: 198, photos: 3),
        _r('r19', 'p21', 'بدر', 5, 'اشتريته لعيد ميلاد ابني. الدليل فيه 20 نموذجًا متدرج الصعوبة — حتى أنا اندمجت معهم. القطع تتوافق مع الماركات الكبرى المعروفة.', days: 6, helpful: 84),
        _r('r20', 'p21', 'أمل', 4, 'ممتازة لكن القطع الصغيرة تحتاج إشراف للأصغر من 4. الصندوق محكم ويصلح للتخزين. وصل بيومين فقط.', days: 13, helpful: 47),
        _r('r21', 'p19', 'راكان', 5, 'ثلج الصباح يبقى ثلجًا للعصر في حرارة الرياض! الغطاء محكم 100% ومقلوب بالحقيبة ما نقط. الطلاء الخارجي ما يتقشر بالغسالة.', days: 4, helpful: 112, variant: 'أسود'),
        _r('r22', 'p19', 'منيرة', 4, 'حجم اللتر عملي للجيم. الفوهة ضيقة شوي لتنظيف اليد لكن فرشاة الزجاجات تحلها. حافظ الحرارة فعلًا 12 ساعة كما معلن.', days: 11, helpful: 66, variant: 'أخضر'),
        _r('r23', 'p25', 'يوسف', 5, 'الظهر مبطن وشبك يهوّي — ما أعرق ظهري معه. جيب اللابتوب مبطن من الجهتين ومنفذ USB عملي جدًا بالسفر. السحابات YKK سلسة.', days: 3, helpful: 134, photos: 2, variant: 'أسود'),
        _r('r24', 'p25', 'تركي', 4, 'سعر ممتاز لهالجودة. مقاومة الماء جربتها بمطر جدة ونجت الأوراق. لو كان فيه حزام صدر كان صار مثاليًا للسفر الطويل.', days: 9, helpful: 71, variant: 'رمادي'),
        _r('r25', 'p05', 'قيصر', 5, 'السويتشات الحمراء ناعمة وثابتة والتبديل السريع يشتغل — غيرت 5 سويتشات بدون لحام. العربي مطبوع واضح وليس لاصقًا. صوت الضغط إدمان.', days: 5, helpful: 105, photos: 2, variant: 'أحمر خطي'),
        _r('r26', 'p05', 'مشعل', 4, 'الاتصال الثلاثي سريع التبديل بين البيسي واللابتوب. RGB هادئ قابل للتخصيص. البطارية أسبوع بإضاءة متوسطة. وزنها ثابت ما تنزلق.', days: 17, helpful: 49, variant: 'بني tactile'),
        _r('r27', 'p26', 'أبو سارة', 5, 'العجلات صامتة فعلًا — مشيت بمطار دبي وما سمعت لها صوت. القفل TSA اشتغل وفتحوه الجمارك بدون كسر. الحجم مطابق لمقاسات المقصورة.', days: 6, helpful: 92, photos: 1, variant: 'فضي'),
        _r('r28', 'p26', 'غادة', 3, 'جميلة ومتينة لكن وزنها 3.2كغ ياكل من وزن السماح. المقبض فيه اهتزاز بسيط بأقصى امتداد. للرحلات القصيرة ممتازة.', days: 18, helpful: 38, variant: 'أزرق'),
        _r('r29', 'p12', 'أم فيصل', 5, 'شفطت شعر القطط من السجاد اللي المكنسة الكبيرة عجزت عنه. خفيفة أنظف فيها الستائر والسيارة. تفريغ الغبار بضغطة بدون لمس.', days: 2, helpful: 128, photos: 2),
        _r('r30', 'p12', 'ناصر', 4, 'بطارية 40 دقيقة على الوضع العادي — قريبة من المعلن. على الأقصى 15 دقيقة فخطط للتنظيف. الفلتر يتغسل ويرجع مثل جديد.', days: 20, helpful: 57),
      ];

  // ── الكوبونات ──
  static const List<Coupon> _coupons = [
    Coupon(
      code: 'WELCOME15',
      kind: CouponKind.percent,
      value: 15,
      minSubtotal: 100,
      maxDiscount: 60,
      description: 'خصم 15% على أول طلب حتى 60 ر.س',
    ),
    Coupon(
      code: 'SAVE30',
      kind: CouponKind.fixed,
      value: 30,
      minSubtotal: 200,
      description: 'خصم 30 ر.س عند الشراء بـ 200 ر.س فأكثر',
    ),
    Coupon(
      code: 'FREESHIP',
      kind: CouponKind.freeShipping,
      value: 0,
      minSubtotal: 80,
      description: 'شحن مجاني للطلبات من 80 ر.س',
    ),
  ];

  // ── العناوين المزروعة ──
  static const List<Address> _addresses = [
    Address(
      id: 'a1',
      label: 'المنزل',
      fullName: 'سارة الأحمد',
      phone: '0551234567',
      city: 'الرياض',
      district: 'حي الياسمين',
      street: 'شارع الأمير سعود بن عبدالله',
      details: 'مبنى 12، شقة 3، الدور الثاني',
      isDefault: true,
    ),
    Address(
      id: 'a2',
      label: 'العمل',
      fullName: 'سارة الأحمد',
      phone: '0551234567',
      city: 'الرياض',
      district: 'العليا',
      street: 'طريق الملك فهد',
      details: 'برج الأعمال، الدور 8',
    ),
  ];

  // ── بانرات الصفحة الرئيسية ──
  static const List<PromoBanner> _banners = [
    PromoBanner(
      id: 'b1',
      title: 'تخفيضات الموسم حتى 70%',
      subtitle: 'عروض خاطفة تنتهي قريبًا — الكمية محدودة فعلًا',
      icon: Icons.local_fire_department_rounded,
      kind: BannerKind.deal,
    ),
    PromoBanner(
      id: 'b2',
      title: 'خصم 15% على أول طلب',
      subtitle: 'استخدم الكوبون عند إتمام الشراء (حد أدنى 100 ر.س)',
      icon: Icons.confirmation_number_rounded,
      kind: BannerKind.coupon,
      code: 'WELCOME15',
    ),
    PromoBanner(
      id: 'b3',
      title: 'ادفع عند الاستلام',
      subtitle: 'عاين طلبك أولًا وادفع عند وصوله — راحة بالك أولًا',
      icon: Icons.local_shipping_rounded,
      kind: BannerKind.cod,
    ),
  ];
}
