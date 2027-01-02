import 'package:flutter/material.dart';

import '../models/market_models.dart';
import '../shop_scope.dart';
import '../theme/shop_motion.dart';
import '../theme/shop_palette.dart';
import '../widgets/shop_feedback.dart';

/// بوابة أول دخول: "نشري ولا نبيع؟" — تُعرض داخل الهيكل حتى يختار
/// المستخدم. وضع setupOnly يُستخدم كمسار مستقل لتفعيل حساب البائع
/// لاحقًا من حسابي/الماركت بليس، ويعود بـ true عند الإنشاء.
class RoleGateScreen extends StatefulWidget {
  const RoleGateScreen({super.key, this.setupOnly = false});

  final bool setupOnly;

  @override
  State<RoleGateScreen> createState() => _RoleGateScreenState();
}

class _RoleGateScreenState extends State<RoleGateScreen> {
  late bool _sellerForm = widget.setupOnly;
  final _name = TextEditingController();
  final _bio = TextEditingController();
  String? _wilaya;
  Map<String, String> _errors = {};

  @override
  void dispose() {
    _name.dispose();
    _bio.dispose();
    super.dispose();
  }

  void _chooseBuyer() {
    ShopHaptics.confirm();
    ShopScope.of(context).market.chooseBuyer();
  }

  void _createSeller() {
    final errors = <String, String>{};
    if (_name.text.trim().length < 3) {
      errors['name'] = 'أدخل اسمًا ظاهرًا (3 أحرف على الأقل)';
    }
    if (_wilaya == null) errors['wilaya'] = 'اختر ولايتك';
    setState(() => _errors = errors);
    if (errors.isNotEmpty) return;

    ShopHaptics.confirm();
    ShopScope.of(context).market.createSellerProfile(
      displayName: _name.text,
      wilaya: _wilaya!,
      bio: _bio.text,
    );
    if (widget.setupOnly) {
      Navigator.pop(context, true);
      ShopToast.show(context, 'تم تفعيل حساب البائع — انشر أول إعلان!',
          tone: ShopToastTone.success);
    } else {
      ShopToast.show(context, 'أهلًا بك كبائع في سوق SetRise',
          tone: ShopToastTone.success);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;

    final header = Column(
      children: [
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            gradient: p.ctaGradient,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Icon(Icons.storefront_rounded, size: 32, color: p.onBrand),
        ),
        const SizedBox(height: 14),
        Text('سوق SetRise',
            style: text.headlineSmall!.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 6),
        Text(
          widget.setupOnly
              ? 'فعّل حساب البائع وابدأ النشر'
              : 'سوق واحد فيه 4 عوالم — كيف تحب تبدأ؟',
          textAlign: TextAlign.center,
          style: text.bodyMedium!.copyWith(color: p.inkSecondary),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: p.infoSoft,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.science_outlined, size: 15, color: p.info),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  'نسخة تجريبية ببيانات محلية — لا دفع ولا شحن حقيقي.',
                  style: text.labelSmall!.copyWith(color: p.ink),
                ),
              ),
            ],
          ),
        ),
      ],
    );

    final worlds = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (final w in const [
          (Icons.shopping_bag_rounded, 'متجر'),
          (Icons.sell_rounded, 'ماركت'),
          (Icons.home_work_rounded, 'سكن'),
          (Icons.restaurant_rounded, 'طعام'),
        ])
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Column(
              children: [
                Icon(w.$1, size: 20, color: p.inkTertiary),
                const SizedBox(height: 3),
                Text(w.$2, style: text.labelSmall),
              ],
            ),
          ),
      ],
    );

    Widget choiceCard({
      required IconData icon,
      required String title,
      required String subtitle,
      required Gradient gradient,
      required VoidCallback onTap,
      Widget? extra,
    }) =>
        Material(
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: Ink(
            decoration: BoxDecoration(gradient: gradient),
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(icon, size: 30, color: Colors.white),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(title,
                              style: text.titleLarge!.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800)),
                        ),
                        const Icon(Icons.arrow_back_rounded,
                            color: Colors.white, size: 22),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(subtitle,
                        style: text.bodySmall!.copyWith(
                            color: Colors.white.withOpacity(0.92),
                            height: 1.5)),
                    if (extra != null) ...[
                      const SizedBox(height: 12),
                      extra,
                    ],
                  ],
                ),
              ),
            ),
          ),
        );

    final choices = Column(
      children: [
        choiceCard(
          icon: Icons.storefront_rounded,
          title: 'نشري',
          subtitle: 'تصفح واشترِ: منتجات جديدة، مستعمل، سكن، وطعام — '
              'بسلة ومحفظة وطلبات وحدة.',
          gradient: p.ctaGradient,
          onTap: _chooseBuyer,
        ),
        const SizedBox(height: 12),
        choiceCard(
          icon: Icons.sell_rounded,
          title: 'نبيع',
          subtitle: 'انشر إعلانك في الماركت بليس، حدد السعر، '
              'واستقبل عروض السعر من المشترين.',
          gradient: p.trustGradient,
          onTap: () {
            ShopHaptics.select();
            setState(() => _sellerForm = true);
          },
        ),
        const SizedBox(height: 16),
        worlds,
        const SizedBox(height: 12),
        Text('تقدر تبدّل الدور في أي وقت من «حسابي».',
            style: text.labelSmall),
      ],
    );

    final form = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!widget.setupOnly)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              onPressed: () => setState(() => _sellerForm = false),
              icon: const Icon(Icons.arrow_forward_rounded, size: 18),
              label: const Text('رجوع للاختيار'),
            ),
          ),
        TextField(
          controller: _name,
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(
            labelText: 'الاسم الظاهر للمشترين',
            hintText: 'مثال: أمين ب. أو اسم متجرك',
            errorText: _errors['name'],
            prefixIcon: const Icon(Icons.badge_outlined, size: 20),
          ),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: _wilaya,
          decoration: InputDecoration(
            labelText: 'الولاية',
            errorText: _errors['wilaya'],
            prefixIcon: const Icon(Icons.location_on_outlined, size: 20),
          ),
          items: [
            for (final w in kWilayas)
              DropdownMenuItem(value: w, child: Text(w)),
          ],
          onChanged: (v) => setState(() {
            _wilaya = v;
            _errors.remove('wilaya');
          }),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _bio,
          maxLines: 2,
          maxLength: 120,
          decoration: const InputDecoration(
            labelText: 'نبذة قصيرة (اختياري)',
            hintText: 'ماذا تبيع؟ وكيف تسلّم؟',
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: 8),
        ShopBusyButton(
          label: 'أنشئ حساب البائع وابدأ',
          icon: Icons.rocket_launch_rounded,
          onPressed: _createSeller,
        ),
        const SizedBox(height: 10),
        Center(
          child: Text(
            'حساب واحد — تقدر تشري وتبيع معًا، والتبديل من حسابي.',
            style: text.labelSmall,
          ),
        ),
      ],
    );

    final body = SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Column(
            children: [
              header,
              const SizedBox(height: 24),
              AnimatedSize(
                duration: ShopMotion.d(context, ShopMotion.standard),
                curve: ShopMotion.enter,
                alignment: Alignment.topCenter,
                child: AnimatedSwitcher(
                  duration: ShopMotion.d(context, ShopMotion.standard),
                  child: _sellerForm
                      ? form
                      : SizedBox(
                          key: const ValueKey('choices'),
                          width: double.infinity,
                          child: choices,
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (widget.setupOnly) {
      return Scaffold(
        appBar: AppBar(title: const Text('تفعيل حساب البائع')),
        body: SafeArea(child: body),
      );
    }
    return SafeArea(child: body);
  }
}
