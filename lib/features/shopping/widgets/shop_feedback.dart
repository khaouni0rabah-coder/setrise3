import 'package:flutter/material.dart';

import '../theme/shop_motion.dart';
import '../theme/shop_palette.dart';

/// بروتوكول التغذية الراجعة الموحّد: توست دلالي، حالات فارغة/خطأ،
/// ترويسات أقسام، زر مشغول بهندسة ثابتة، صفوف إجماليات، وسقالة الشيتات.

enum ShopToastTone { neutral, success, warning, danger }

abstract final class ShopToast {
  static void show(
    BuildContext context,
    String message, {
    ShopToastTone tone = ShopToastTone.neutral,
    String? actionLabel,
    VoidCallback? onAction,
    Duration duration = const Duration(seconds: 4),
  }) {
    final p = context.shop;
    final (Color bg, Color fg, IconData icon) = switch (tone) {
      ShopToastTone.neutral => (p.ink, p.canvas, Icons.info_outline_rounded),
      ShopToastTone.success => (
          p.successDeep,
          Colors.white,
          Icons.check_circle_outline_rounded
        ),
      ShopToastTone.warning => (
          p.warning,
          const Color(0xFF2A1A05),
          Icons.warning_amber_rounded
        ),
      ShopToastTone.danger => (
          p.danger,
          Colors.white,
          Icons.error_outline_rounded
        ),
    };

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(12),
        duration: duration,
        backgroundColor: bg,
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        content: Row(
          children: [
            Icon(icon, size: 20, color: fg),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: TextStyle(fontSize: 14, color: fg, height: 1.4),
              ),
            ),
          ],
        ),
        action: actionLabel != null && onAction != null
            ? SnackBarAction(
                label: actionLabel,
                textColor: fg,
                onPressed: () {
                  messenger.hideCurrentSnackBar();
                  onAction();
                },
              )
            : null,
      ),
    );
  }
}

class ShopEmptyState extends StatelessWidget {
  const ShopEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration:
                  BoxDecoration(color: p.surfaceAlt, shape: BoxShape.circle),
              child: Icon(icon, size: 36, color: p.inkTertiary),
            ),
            const SizedBox(height: 18),
            Text(title,
                textAlign: TextAlign.center,
                style: text.titleSmall!.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text(message,
                textAlign: TextAlign.center,
                style: text.bodySmall!.copyWith(height: 1.6)),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: onAction,
                icon: const Icon(Icons.storefront_rounded, size: 18),
                label: Text(actionLabel!),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class ShopErrorState extends StatelessWidget {
  const ShopErrorState({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration:
                  BoxDecoration(color: p.dangerSoft, shape: BoxShape.circle),
              child: Icon(Icons.wifi_off_rounded, size: 36, color: p.danger),
            ),
            const SizedBox(height: 18),
            Text('حدث خطأ',
                style: text.titleSmall!.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text(message,
                textAlign: TextAlign.center,
                style: text.bodySmall!.copyWith(height: 1.6)),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('إعادة المحاولة'),
            ),
          ],
        ),
      ),
    );
  }
}

class ShopSectionHeader extends StatelessWidget {
  const ShopSectionHeader(this.title, {super.key, this.icon, this.trailing});

  final String title;
  final IconData? icon;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    return Padding(
      padding: const EdgeInsetsDirectional.only(bottom: 8),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 20, color: p.brand),
            const SizedBox(width: 6),
          ],
          Text(title,
              style: Theme.of(context)
                  .textTheme
                  .titleSmall!
                  .copyWith(fontWeight: FontWeight.w800)),
          const Spacer(),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// زر CTA async بهندسة ثابتة: التسمية تبقى في التخطيط، والسبينر يدخل
/// في نفس الخانة المحجوزة. معطّل ⇐ لا نقر ولا haptic. Ink/InkWell يمنحان
/// تركيز لوحة مفاتيح وhover حقيقيين.
class ShopBusyButton extends StatelessWidget {
  const ShopBusyButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.busy = false,
    this.icon,
    this.expanded = true,
    this.height = 48,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool busy;
  final IconData? icon;
  final bool expanded;
  final double height;

  bool get _enabled => onPressed != null && !busy;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final micro = ShopMotion.d(context, ShopMotion.micro);
    final fg = _enabled ? p.onBrand : p.inkDisabled;

    return Semantics(
      button: true,
      enabled: _enabled,
      label: busy ? 'جارٍ التنفيذ…' : label,
      child: ExcludeSemantics(
        child: SizedBox(
          height: height,
          width: expanded ? double.infinity : null,
          child: Material(
            color: Colors.transparent,
            child: Ink(
              decoration: BoxDecoration(
                gradient: _enabled ? p.ctaGradient : null,
                color: _enabled ? null : p.inkDisabled.withOpacity(0.22),
                borderRadius: BorderRadius.circular(14),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap: _enabled ? onPressed : null,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Center(
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        AnimatedOpacity(
                          opacity: busy ? 0 : 1,
                          duration: micro,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (icon != null) ...[
                                Icon(icon, size: 20, color: fg),
                                const SizedBox(width: 8),
                              ],
                              Flexible(
                                child: AnimatedSwitcher(
                                  duration: micro,
                                  child: Text(
                                    label,
                                    key: ValueKey(label),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelLarge!
                                        .copyWith(color: fg),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (busy)
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2.4, color: p.onBrand),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ShopTotalRow extends StatelessWidget {
  const ShopTotalRow(
    this.label,
    this.value, {
    super.key,
    this.emphasis = false,
    this.color,
  });

  final String label;
  final String value;
  final bool emphasis;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final p = context.shop;
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: emphasis
                  ? text.titleSmall!.copyWith(fontWeight: FontWeight.w800)
                  : text.bodySmall,
            ),
          ),
          AnimatedSwitcher(
            duration: ShopMotion.d(context, ShopMotion.micro),
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.4),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            ),
            child: Text(
              value,
              key: ValueKey(value),
              style: (emphasis ? text.titleMedium! : text.bodyMedium!)
                  .copyWith(
                color: color ?? (emphasis ? p.priceColor : p.ink),
                fontWeight: emphasis ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// سقالة الشيت الموحّدة: حواف علوية 24، سطح المتجر، احترام الكيبورد،
/// وعرض أقصى 640 للأجهزة اللوحية.
abstract final class ShopSheet {
  static Future<T?> show<T>(BuildContext context, {required Widget child}) {
    final p = context.shop;
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      constraints: const BoxConstraints(maxWidth: 640),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(sheetContext).bottom),
        child: child,
      ),
    );
  }
}

class ShopSheetHandle extends StatelessWidget {
  const ShopSheetHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 40,
        height: 4,
        margin: const EdgeInsets.only(top: 10, bottom: 4),
        decoration: BoxDecoration(
          color: context.shop.outlineStrong,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

class ShopSheetHeader extends StatelessWidget {
  const ShopSheetHeader(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 16, end: 4, top: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(title,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium!
                    .copyWith(fontWeight: FontWeight.w800)),
          ),
          IconButton(
            tooltip: 'إغلاق',
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close_rounded, size: 22),
          ),
        ],
      ),
    );
  }
}
