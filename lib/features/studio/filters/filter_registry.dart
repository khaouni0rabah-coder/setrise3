library;

/// وصف مرشح فيديو للعرض في لوحة المرشحات والمعاينة الحية.
///
/// [colorMatrix] تُستخدم في المعاينة عبر `ColorFilter.matrix`
/// (انظر widgets/preview_canvas.dart)، و[ffmpegFilter] تُستخدم عند
/// التصدير. [name] هو الاسم المعروض في لوحة المرشحات.
class FilterDescriptor {
  final String id;
  final String name;
  final String ffmpegFilter;
  final double intensity; // 0..1
  final FilterColorMatrix colorMatrix;

  const FilterDescriptor({
    required this.id,
    required this.name,
    required this.ffmpegFilter,
    required this.colorMatrix,
    this.intensity = 1.0,
  });

  /// Alias للاسم المعروض.
  String get label => name;
}

/// مصفوفة ألوان 4x5 بصيغة ColorFilter.matrix (20 قيمة).
class FilterColorMatrix {
  final List<double> values;

  const FilterColorMatrix(this.values);

  static const FilterColorMatrix identity = FilterColorMatrix([
    1, 0, 0, 0, 0,
    0, 1, 0, 0, 0,
    0, 0, 1, 0, 0,
    0, 0, 0, 1, 0,
  ]);

  static const FilterColorMatrix vivid = FilterColorMatrix([
    1.3148, -0.286, -0.0288, 0, 0,
    -0.0852, 1.114, -0.0288, 0, 0,
    -0.0852, -0.286, 1.3712, 0, 0,
    0, 0, 0, 1, 0,
  ]);

  static const FilterColorMatrix warm = FilterColorMatrix([
    1.1, 0, 0, 0, 10,
    0, 1, 0, 0, 0,
    0, 0, 0.9, 0, -10,
    0, 0, 0, 1, 0,
  ]);

  static const FilterColorMatrix cool = FilterColorMatrix([
    0.9, 0, 0, 0, -10,
    0, 1, 0, 0, 0,
    0, 0, 1.1, 0, 10,
    0, 0, 0, 1, 0,
  ]);

  static const FilterColorMatrix grayscale = FilterColorMatrix([
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0.2126, 0.7152, 0.0722, 0, 0,
    0, 0, 0, 1, 0,
  ]);

  static const FilterColorMatrix sepia = FilterColorMatrix([
    0.393, 0.769, 0.189, 0, 0,
    0.349, 0.686, 0.168, 0, 0,
    0.272, 0.534, 0.131, 0, 0,
    0, 0, 0, 1, 0,
  ]);

  static const FilterColorMatrix invert = FilterColorMatrix([
    -1, 0, 0, 0, 255,
    0, -1, 0, 0, 255,
    0, 0, -1, 0, 255,
    0, 0, 0, 1, 0,
  ]);

  static const FilterColorMatrix fade = FilterColorMatrix([
    0.77964, 0.2002, 0.02016, 0, 0,
    0.05964, 0.9202, 0.02016, 0, 0,
    0.05964, 0.2002, 0.74016, 0, 0,
    0, 0, 0, 1, 0,
  ]);
}

/// سجل المرشحات المتاحة في المحرر.
class FilterRegistry {
  FilterRegistry._();

  static const List<FilterDescriptor> _all = [
    FilterDescriptor(
      id: 'none',
      name: 'الأصلي',
      ffmpegFilter: '',
      colorMatrix: FilterColorMatrix.identity,
    ),
    FilterDescriptor(
      id: 'vivid',
      name: 'زاهي',
      ffmpegFilter: 'eq=saturation=1.4:contrast=1.06',
      colorMatrix: FilterColorMatrix.vivid,
    ),
    FilterDescriptor(
      id: 'warm',
      name: 'دافئ',
      ffmpegFilter: 'colorbalance=rs=0.06:gs=0.0:bs=-0.06',
      colorMatrix: FilterColorMatrix.warm,
    ),
    FilterDescriptor(
      id: 'cool',
      name: 'بارد',
      ffmpegFilter: 'colorbalance=rs=-0.06:gs=0.0:bs=0.06',
      colorMatrix: FilterColorMatrix.cool,
    ),
    FilterDescriptor(
      id: 'grayscale',
      name: 'أبيض وأسود',
      ffmpegFilter: 'hue=s=0',
      colorMatrix: FilterColorMatrix.grayscale,
    ),
    FilterDescriptor(
      id: 'mono',
      name: 'أحادي',
      ffmpegFilter: 'hue=s=0',
      colorMatrix: FilterColorMatrix.grayscale,
    ),
    FilterDescriptor(
      id: 'fade',
      name: 'باهت',
      ffmpegFilter: 'eq=saturation=0.72:contrast=0.94',
      colorMatrix: FilterColorMatrix.fade,
    ),
    FilterDescriptor(
      id: 'noir',
      name: 'نوار',
      ffmpegFilter: 'eq=saturation=0:contrast=1.2:brightness=-0.04',
      colorMatrix: FilterColorMatrix.grayscale,
    ),
    FilterDescriptor(
      id: 'sepia',
      name: 'سيبيا',
      ffmpegFilter:
          'colorchannelmixer=0.393:0.349:0.272:0:0.769:0.686:0.534:0:0.189:0.168:0.131:0',
      colorMatrix: FilterColorMatrix.sepia,
    ),
    FilterDescriptor(
      id: 'vintage',
      name: 'قديم',
      ffmpegFilter: 'curves=preset=vintage',
      colorMatrix: FilterColorMatrix.sepia,
    ),
    FilterDescriptor(
      id: 'cinema',
      name: 'سينمائي',
      ffmpegFilter: 'eq=contrast=1.14:saturation=1.08',
      colorMatrix: FilterColorMatrix.vivid,
    ),
    FilterDescriptor(
      id: 'invert',
      name: 'عكسي',
      ffmpegFilter: 'negate',
      colorMatrix: FilterColorMatrix.invert,
    ),
  ];

  static List<FilterDescriptor> all() => _all;

  static FilterDescriptor? byId(String id) =>
      _all.firstWhere((f) => f.id == id, orElse: () => _all.first);
}
