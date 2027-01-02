import 'package:flutter/material.dart';

import '../models/catalog_models.dart';
import '../models/commerce_models.dart';
import '../services/shop_service.dart';
import '../theme/shop_motion.dart';
import '../theme/shop_palette.dart';
import 'rating_stars.dart';
import 'shop_feedback.dart';
import 'shop_shimmer.dart';

/// نظام التقييمات: ملخص بمدرّج نجوم متحرك قابل للتصفية، بطاقة تقييم
/// بزر "مفيد" حقيقي، قسم مراجعات بترقيم/فرز/فلاتر، وشيت كتابة تقييم.

class RatingSummaryCard extends StatelessWidget {
  const RatingSummaryCard({
    super.key,
    required this.product,
    this.selectedStar,
    required this.onStarTap,
  });

  final Product product;
  final int? selectedStar;
  final ValueChanged<int?> onStarTap;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    final total = product.reviewCount;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Column(
          children: [
            Text(product.rating.toStringAsFixed(1),
                style: text.displaySmall!.copyWith(color: p.ink)),
            const SizedBox(height: 4),
            RatingStars(rating: product.rating, size: 15),
            const SizedBox(height: 4),
            Text('${ShopFormat.compact(total)} تقييم',
                style: text.labelSmall),
          ],
        ),
        const SizedBox(width: 20),
        Expanded(
          child: Column(
            children: [
              for (var star = 5; star >= 1; star--)
                _HistogramRow(
                  star: star,
                  count: product.ratingCounts[star] ?? 0,
                  total: total,
                  selected: selectedStar == star,
                  onTap: () =>
                      onStarTap(selectedStar == star ? null : star),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _HistogramRow extends StatelessWidget {
  const _HistogramRow({
    required this.star,
    required this.count,
    required this.total,
    required this.selected,
    required this.onTap,
  });

  final int star;
  final int count;
  final int total;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    final fraction = total == 0 ? 0.0 : count / total;

    return Semantics(
      button: true,
      selected: selected,
      label: 'تصفية تقييمات $star نجوم، العدد ${ShopFormat.compact(count)}',
      child: ExcludeSemantics(
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: AnimatedContainer(
            duration: ShopMotion.d(context, ShopMotion.micro),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              color: selected ? p.brandSoft : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                SizedBox(
                  width: 12,
                  child: Text('$star',
                      style: text.labelSmall!
                          .copyWith(fontWeight: FontWeight.w800)),
                ),
                const SizedBox(width: 2),
                Icon(Icons.star_rounded, size: 12, color: p.star),
                const SizedBox(width: 8),
                Expanded(
                  child: Stack(
                    children: [
                      Container(
                        height: 8,
                        decoration: BoxDecoration(
                          color: p.surfaceAlt,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: fraction),
                        duration: ShopMotion.d(context, ShopMotion.slow),
                        curve: ShopMotion.enter,
                        builder: (context, v, _) => FractionallySizedBox(
                          alignment: AlignmentDirectional.centerStart,
                          widthFactor: v.clamp(0.0, 1.0),
                          child: Container(
                            height: 8,
                            decoration: BoxDecoration(
                              color: selected ? p.brand : p.star,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 40,
                  child: Text(
                    ShopFormat.compact(count),
                    textAlign: TextAlign.end,
                    style: text.labelSmall,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class ReviewCard extends StatefulWidget {
  const ReviewCard({super.key, required this.review, required this.service});

  final Review review;
  final ShopService service;

  @override
  State<ReviewCard> createState() => _ReviewCardState();
}

class _ReviewCardState extends State<ReviewCard> {
  late Review _review = widget.review;
  bool _expanded = false;

  @override
  void didUpdateWidget(ReviewCard old) {
    super.didUpdateWidget(old);
    if (old.review != widget.review) _review = widget.review;
  }

  void _toggleHelpful() {
    final nowMarked = widget.service.toggleHelpful(_review.id);
    setState(() {
      _review = _review.copyWith(
        helpfulCount:
            (_review.helpfulCount + (nowMarked ? 1 : -1)).clamp(0, 1 << 31),
      );
    });
    ShopHaptics.select();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    final long = _review.text.length > 180;
    final initial =
        _review.author.isEmpty ? '؟' : _review.author[0];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 17,
                backgroundColor: p.surfaceAlt,
                child: Text(initial,
                    style: text.titleSmall!
                        .copyWith(color: p.inkSecondary)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(_review.author,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.titleSmall!
                                  .copyWith(fontWeight: FontWeight.w700)),
                        ),
                        if (_review.verifiedPurchase) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: p.successSoft,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.verified_rounded,
                                    size: 11, color: p.successDeep),
                                const SizedBox(width: 3),
                                Text('شراء موثّق',
                                    style: text.labelSmall!.copyWith(
                                        color: p.successDeep,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w800)),
                              ],
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        RatingStars(rating: _review.rating.toDouble(), size: 12),
                        const SizedBox(width: 8),
                        Text(ShopFormat.relative(_review.date),
                            style: text.labelSmall),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (_review.variantLabel != null) ...[
            const SizedBox(height: 8),
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: p.surfaceAlt,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text('الخيار: ${_review.variantLabel}',
                  style: text.labelSmall),
            ),
          ],
          const SizedBox(height: 8),
          Text(
            _review.text,
            maxLines: _expanded ? null : 4,
            overflow: _expanded ? TextOverflow.clip : TextOverflow.ellipsis,
            style: text.bodyMedium!.copyWith(height: 1.6),
          ),
          if (long)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: () => setState(() => _expanded = !_expanded),
                child: Text(_expanded ? 'عرض أقل' : 'قراءة المزيد'),
              ),
            ),
          const SizedBox(height: 6),
          Row(
            children: [
              _HelpfulChip(
                marked: widget.service.isHelpfulMarked(_review.id),
                count: _review.helpfulCount,
                onTap: _toggleHelpful,
              ),
              const Spacer(),
              if (_review.photos > 0)
                Row(
                  children: [
                    Icon(Icons.photo_library_outlined,
                        size: 14, color: p.inkTertiary),
                    const SizedBox(width: 4),
                    Text('${_review.photos} صور', style: text.labelSmall),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HelpfulChip extends StatelessWidget {
  const _HelpfulChip({
    required this.marked,
    required this.count,
    required this.onTap,
  });

  final bool marked;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    return Semantics(
      button: true,
      toggled: marked,
      label: marked ? 'إزالة إعجابك بهذا التقييم' : 'هذا التقييم مفيد',
      child: ExcludeSemantics(
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          child: AnimatedContainer(
            duration: ShopMotion.d(context, ShopMotion.fast),
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: marked ? p.trustSoft : p.surfaceAlt,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: marked ? p.trust : p.outline),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedSwitcher(
                  duration: ShopMotion.d(context, ShopMotion.micro),
                  child: Icon(
                    marked
                        ? Icons.thumb_up_rounded
                        : Icons.thumb_up_outlined,
                    key: ValueKey(marked),
                    size: 14,
                    color: marked ? p.trust : p.inkSecondary,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  count == 0
                      ? 'مفيد'
                      : 'مفيد · ${ShopFormat.compact(count)}',
                  style: Theme.of(context).textTheme.labelSmall!.copyWith(
                        color: marked ? p.trust : p.inkSecondary,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// قسم المراجعات كامل الإدارة: تصفية بالنجوم/الصور، فرز، ترقيم يدوي
/// (مراجعات محدودة ⇒ تحميل المزيد أوضح من لانهائي)، وكتابة تقييم.
class ReviewsSection extends StatefulWidget {
  const ReviewsSection({
    super.key,
    required this.productId,
    required this.service,
    this.onProductChanged,
  });

  final String productId;
  final ShopService service;
  final VoidCallback? onProductChanged;

  @override
  State<ReviewsSection> createState() => _ReviewsSectionState();
}

class _ReviewsSectionState extends State<ReviewsSection> {
  int? _star;
  bool _photosOnly = false;
  ReviewSort _sort = ReviewSort.helpful;

  List<Review> _items = [];
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = false;
  int _page = 0;
  String? _error;
  int _gen = 0;

  @override
  void initState() {
    super.initState();
    _load(reset: true);
  }

  Future<void> _load({required bool reset}) async {
    final gen = ++_gen;
    setState(() {
      _error = null;
      if (reset) {
        _loading = true;
        _items = [];
        _page = 0;
      } else {
        _loadingMore = true;
      }
    });
    try {
      final res = await widget.service.reviews(
        widget.productId,
        starFilter: _star,
        withPhotos: _photosOnly,
        sort: _sort,
        page: reset ? 0 : _page + 1,
      );
      if (!mounted || gen != _gen) return;
      setState(() {
        if (reset) {
          _items = res.items;
          _page = 0;
        } else {
          final seen = _items.map((r) => r.id).toSet();
          _items = [
            ..._items,
            ...res.items.where((r) => !seen.contains(r.id)),
          ];
          _page++;
        }
        _hasMore = res.hasMore;
        _loading = false;
        _loadingMore = false;
      });
    } catch (_) {
      if (!mounted || gen != _gen) return;
      setState(() {
        _loading = false;
        _loadingMore = false;
        _error = 'تعذر تحميل التقييمات. أعد المحاولة.';
      });
    }
  }

  Future<void> _write() async {
    final posted = await WriteReviewSheet.show(
      context,
      service: widget.service,
      productId: widget.productId,
    );
    if (posted == true && mounted) {
      widget.onProductChanged?.call();
      _load(reset: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    final product = widget.service.byIdSync(widget.productId);
    if (product == null) return const SizedBox.shrink();
    final filtersActive = _star != null || _photosOnly;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ShopSectionHeader(
          'التقييمات',
          icon: Icons.rate_review_rounded,
          trailing: TextButton.icon(
            onPressed: _write,
            icon: const Icon(Icons.edit_rounded, size: 16),
            label: const Text('اكتب تقييمًا'),
          ),
        ),
        Text(
          'يعرض هذا المتجر التجريبي عيّنة من التقييمات المتاحة.',
          style: text.labelSmall,
        ),
        const SizedBox(height: 12),
        RatingSummaryCard(
          product: product,
          selectedStar: _star,
          onStarTap: (star) {
            setState(() => _star = star);
            _load(reset: true);
          },
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              FilterChip(
                label: const Text('بالصور'),
                avatar: const Icon(Icons.photo_library_outlined, size: 16),
                selected: _photosOnly,
                onSelected: (v) {
                  setState(() => _photosOnly = v);
                  _load(reset: true);
                },
              ),
              const SizedBox(width: 8),
              PopupMenuButton<ReviewSort>(
                tooltip: 'ترتيب التقييمات',
                onSelected: (s) {
                  setState(() => _sort = s);
                  _load(reset: true);
                },
                itemBuilder: (_) => [
                  for (final s in ReviewSort.values)
                    PopupMenuItem(
                      value: s,
                      child: Row(
                        children: [
                          if (s == _sort)
                            Icon(Icons.check_rounded, size: 16, color: p.brand)
                          else
                            const SizedBox(width: 16),
                          const SizedBox(width: 8),
                          Text(s.label),
                        ],
                      ),
                    ),
                ],
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: p.surfaceAlt,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: p.outline),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.sort_rounded, size: 16, color: p.inkSecondary),
                      const SizedBox(width: 6),
                      Text(_sort.label,
                          style: text.labelMedium!.copyWith(color: p.ink)),
                      Icon(Icons.arrow_drop_down_rounded,
                          size: 18, color: p.inkTertiary),
                    ],
                  ),
                ),
              ),
              if (filtersActive) ...[
                const SizedBox(width: 8),
                ActionChip(
                  avatar: Icon(Icons.filter_alt_off_rounded,
                      size: 16, color: p.deal),
                  label: const Text('إزالة الفلاتر'),
                  onPressed: () {
                    setState(() {
                      _star = null;
                      _photosOnly = false;
                    });
                    _load(reset: true);
                  },
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 4),
        if (_loading)
          ShopShimmer(
            child: Column(
              children: const [
                _ReviewSkeleton(),
                _ReviewSkeleton(),
                _ReviewSkeleton(),
              ],
            ),
          )
        else if (_error != null)
          ShopErrorState(message: _error!, onRetry: () => _load(reset: true))
        else if (_items.isEmpty)
          ShopEmptyState(
            icon: Icons.reviews_outlined,
            title: 'لا توجد تقييمات مطابقة',
            message: filtersActive
                ? 'جرّب إزالة الفلاتر لعرض كل التقييمات.'
                : 'كن أول من يقيّم هذا المنتج!',
            actionLabel: filtersActive ? 'إزالة الفلاتر' : 'اكتب تقييمًا',
            onAction: filtersActive
                ? () {
                    setState(() {
                      _star = null;
                      _photosOnly = false;
                    });
                    _load(reset: true);
                  }
                : _write,
          )
        else ...[
          for (var i = 0; i < _items.length; i++) ...[
            if (i > 0) Divider(color: p.outline, height: 1),
            ReviewCard(review: _items[i], service: widget.service),
          ],
          if (_hasMore)
            Center(
              child: TextButton.icon(
                onPressed:
                    _loadingMore ? null : () => _load(reset: false),
                icon: _loadingMore
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.expand_more_rounded, size: 18),
                label: Text(_loadingMore
                    ? 'جارٍ التحميل…'
                    : 'عرض المزيد من التقييمات'),
              ),
            ),
        ],
      ],
    );
  }
}

class _ReviewSkeleton extends StatelessWidget {
  const _ReviewSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SkeletonBox(width: 34, height: 34, radius: 17),
              SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonBox(width: 110, height: 12),
                  SizedBox(height: 6),
                  SkeletonBox(width: 80, height: 10),
                ],
              ),
            ],
          ),
          SizedBox(height: 10),
          SkeletonBox(height: 12),
          SizedBox(height: 6),
          FractionallySizedBox(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: 0.7,
            child: SkeletonBox(height: 12),
          ),
        ],
      ),
    );
  }
}

class WriteReviewSheet extends StatelessWidget {
  const WriteReviewSheet({
    super.key,
    required this.service,
    required this.productId,
  });

  final ShopService service;
  final String productId;

  static Future<bool?> show(
    BuildContext context, {
    required ShopService service,
    required String productId,
  }) =>
      ShopSheet.show<bool>(
        context,
        child: WriteReviewSheet(service: service, productId: productId),
      );

  @override
  Widget build(BuildContext context) {
    return _WriteReviewForm(service: service, productId: productId);
  }
}

class _WriteReviewForm extends StatefulWidget {
  const _WriteReviewForm({required this.service, required this.productId});

  final ShopService service;
  final String productId;

  @override
  State<_WriteReviewForm> createState() => _WriteReviewFormState();
}

class _WriteReviewFormState extends State<_WriteReviewForm> {
  int _rating = 0;
  final _name = TextEditingController();
  final _text = TextEditingController();
  bool _busy = false;
  String? _ratingError;
  String? _textError;
  String? _submitError;

  static const _labels = {
    1: 'سيئ',
    2: 'مقبول',
    3: 'جيد',
    4: 'جيد جدًا',
    5: 'ممتاز',
  };

  @override
  void dispose() {
    _name.dispose();
    _text.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final ratingOk = _rating > 0;
    final textOk = _text.text.trim().length >= 10;
    setState(() {
      _ratingError = ratingOk ? null : 'اختر تقييمًا بالنجوم أولًا';
      _textError = textOk ? null : 'اكتب 10 أحرف على الأقل عن تجربتك';
      _submitError = null;
    });
    if (!ratingOk || !textOk) return;

    setState(() => _busy = true);
    try {
      await widget.service.submitReview(
        productId: widget.productId,
        rating: _rating,
        text: _text.text,
        author: _name.text,
      );
      if (!mounted) return;
      ShopHaptics.confirm();
      ShopToast.show(context, 'تم نشر تقييمك — شكرًا لمساهمتك!',
          tone: ShopToastTone.success);
      Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _submitError = 'تعذر نشر التقييم. حاول مجددًا.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    final product = widget.service.byIdSync(widget.productId);
    final maxH = MediaQuery.sizeOf(context).height * 0.88;

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxH),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ShopSheetHandle(),
            const ShopSheetHeader('قيّم هذا المنتج'),
            if (product != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 16, end: 16),
                child: Text(product.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall),
              ),
            const SizedBox(height: 12),
            Center(
              child: RatingInput(
                value: _rating,
                onChanged: (v) => setState(() {
                  _rating = v;
                  _ratingError = null;
                }),
              ),
            ),
            Center(
              child: AnimatedSwitcher(
                duration: ShopMotion.d(context, ShopMotion.micro),
                child: Text(
                  _rating == 0 ? 'اضغط على النجوم للتقييم' : _labels[_rating]!,
                  key: ValueKey(_rating),
                  style: text.labelMedium!.copyWith(
                    color: _rating == 0 ? p.inkTertiary : p.star,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
            if (_ratingError != null) ...[
              const SizedBox(height: 6),
              Center(
                child: Text(_ratingError!,
                    style: text.labelSmall!.copyWith(color: p.danger)),
              ),
            ],
            const SizedBox(height: 14),
            TextField(
              controller: _name,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'اسمك (اختياري)',
                prefixIcon: Icon(Icons.person_outline_rounded, size: 20),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _text,
              maxLines: 4,
              maxLength: 500,
              onChanged: (_) {
                if (_textError != null) setState(() => _textError = null);
              },
              decoration: InputDecoration(
                labelText: 'شاركنا تجربتك',
                hintText: 'الجودة، المقاس، سرعة التوصيل… ما الذي أعجبك أو لم يعجبك؟',
                alignLabelWithHint: true,
                errorText: _textError,
              ),
            ),
            if (_submitError != null) ...[
              const SizedBox(height: 4),
              Text(_submitError!,
                  style: text.labelSmall!.copyWith(color: p.danger)),
            ],
            const SizedBox(height: 10),
            ShopBusyButton(
              label: 'نشر التقييم',
              icon: Icons.send_rounded,
              busy: _busy,
              onPressed: _submit,
            ),
          ],
        ),
      ),
    );
  }
}
