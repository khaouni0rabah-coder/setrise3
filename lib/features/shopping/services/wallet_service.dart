import 'dart:collection';

import 'package:flutter/foundation.dart';

import '../controllers/checkout_controller.dart';
import '../models/commerce_models.dart';
import '../models/wallet_models.dart';
import 'cart_service.dart';
import 'market_service.dart';

/// محفظة SetRise — دفتر حركات واحد = مصدر الحقيقة الوحيد للرصيد.
/// كل عملية (شحن/دفع/استرداد/أرباح/سحب/تسوية) تُقيد فورًا وتُشعر.
/// تراقب CheckoutController: الطلبات المؤكدة تسوّي أرباح البائع المحلي
/// (ناقص العمولة)، والطلبات الملغية تسترد دفع المحفظة وتَعكس الأرباح.
/// مدفوعات البطاقة التجريبية لا تمر بالمحفظة — لا خلق أموال من لا شيء.
class WalletService extends ChangeNotifier {
  WalletService(this._cart) {
    _balance = WalletConstants.openingBalance;
    _lifetimeTopup = WalletConstants.openingBalance;
    _txns.add(WalletTxn(
      id: 'w_open',
      kind: WalletTxnKind.topup,
      amount: WalletConstants.openingBalance,
      balanceAfter: _balance,
      title: 'رصيد افتتاحي تجريبي',
      note: 'رصيد هدية عند إنشاء المحفظة — بيانات محلية بالكامل.',
      createdAt: DateTime.now().subtract(const Duration(days: 2)),
      methodLabel: 'هدية ترحيب',
    ));
  }

  final CartService _cart;
  CheckoutController? _checkout;
  MarketService? _market;

  final List<WalletTxn> _txns = [];
  final Set<String> _seenOrders = {};
  final Set<String> _settledCancels = {};
  final Map<String, double> _orderEarnings = {};

  double _balance = 0;
  double _earnedAvailable = 0; // أرباح غير مسحوبة (تُخصم عند السحب/العكس)
  double _lifetimeTopup = 0;
  double _lifetimeSpent = 0;
  double _lifetimeEarnings = 0;
  double _lifetimeCommission = 0;
  double _lifetimeWithdrawn = 0;
  bool _disposed = false;

  void bind({
    required CheckoutController checkout,
    required MarketService market,
  }) {
    _checkout = checkout;
    _market = market;
    checkout.addListener(_onOrdersChanged);
    _onOrdersChanged();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  // ── قراءة ──
  double get balance => _balance;
  List<WalletTxn> get txns => UnmodifiableListView(_txns);
  double get lifetimeTopup => _lifetimeTopup;
  double get lifetimeSpent => _lifetimeSpent;
  double get lifetimeEarnings => _lifetimeEarnings;
  double get lifetimeCommission => _lifetimeCommission;
  double get lifetimeWithdrawn => _lifetimeWithdrawn;

  bool get isSeller => _market?.isSellerEnabled ?? false;

  /// القابل للسحب = الأرباح غير المسحوبة، محدودًا بالرصيد الفعلي.
  double get withdrawable {
    final w = _earnedAvailable < _balance ? _earnedAvailable : _balance;
    return w < 0 ? 0 : w;
  }

  String _newId() =>
      'w${DateTime.now().microsecondsSinceEpoch % 1000000000}';

  void _add(WalletTxn txn) {
    _txns.insert(0, txn);
  }

  // ── شحن ──
  TopupResult topUp(double amount, {required String methodLabel}) {
    if (amount < WalletConstants.minTopup) return TopupResult.belowMin;
    if (amount > WalletConstants.maxTopup) return TopupResult.aboveMax;
    _balance += amount;
    _lifetimeTopup += amount;
    _add(WalletTxn(
      id: _newId(),
      kind: WalletTxnKind.topup,
      amount: amount,
      balanceAfter: _balance,
      title: 'شحن المحفظة',
      note: 'شحن تجريبي محلي — لم يُخصم أي مبلغ حقيقي.',
      createdAt: DateTime.now(),
      methodLabel: methodLabel,
    ));
    _notify();
    return TopupResult.success;
  }

  // ── دفع طلب (يُستدعى من CheckoutController فقط) ──
  bool pay(double amount, {required String orderId}) {
    if (amount > _balance) return false;
    _balance -= amount;
    _lifetimeSpent += amount;
    _add(WalletTxn(
      id: _newId(),
      kind: WalletTxnKind.payment,
      amount: -amount,
      balanceAfter: _balance,
      title: 'دفع الطلب $orderId',
      note: 'دفع تجريبي من رصيد المحفظة.',
      referenceId: orderId,
      createdAt: DateTime.now(),
      methodLabel: 'محفظة SetRise',
    ));
    _notify();
    return true;
  }

  void _refund(double amount, {required String orderId}) {
    _balance += amount;
    _lifetimeSpent -= amount;
    _add(WalletTxn(
      id: _newId(),
      kind: WalletTxnKind.refund,
      amount: amount,
      balanceAfter: _balance,
      title: 'استرداد الطلب $orderId',
      note: 'أُلغي الطلب فأُعيد المبلغ كاملًا إلى المحفظة.',
      referenceId: orderId,
      createdAt: DateTime.now(),
      methodLabel: 'محفظة SetRise',
    ));
  }

  // ── أرباح البائع المحلي (تسوية تجريبية عند تأكيد الطلب) ──
  void _creditEarning({
    required double gross,
    required String orderId,
    required String listingTitle,
  }) {
    final commission = gross * WalletConstants.commissionRate;
    final net = gross - commission;
    _balance += net;
    _earnedAvailable += net;
    _lifetimeEarnings += net;
    _lifetimeCommission += commission;
    _orderEarnings[orderId] = (_orderEarnings[orderId] ?? 0) + net;
    _add(WalletTxn(
      id: _newId(),
      kind: WalletTxnKind.earning,
      amount: net,
      balanceAfter: _balance,
      title: 'بيع: $listingTitle',
      note: 'تسوية تجريبية عند تأكيد الطلب — العمولة 5% خُصمت قبل القيد.',
      referenceId: orderId,
      gross: gross,
      commission: commission,
      createdAt: DateTime.now(),
      methodLabel: 'ماركت بليس',
    ));
  }

  // ── سحب الأرباح ──
  WithdrawResult withdraw(double amount, {required String methodLabel}) {
    if (!isSeller) return WithdrawResult.notSeller;
    if (amount < WalletConstants.minWithdraw) return WithdrawResult.belowMin;
    if (amount > withdrawable) return WithdrawResult.exceedsAvailable;
    _balance -= amount;
    _earnedAvailable -= amount;
    _lifetimeWithdrawn += amount;
    _add(WalletTxn(
      id: _newId(),
      kind: WalletTxnKind.withdrawal,
      amount: -amount,
      balanceAfter: _balance,
      title: 'سحب أرباح البائع',
      note: 'تحويل تجريبي محلي — لا تحويل مالي حقيقي. رسوم السحب: مجانًا.',
      createdAt: DateTime.now(),
      methodLabel: methodLabel,
    ));
    _notify();
    return WithdrawResult.success;
  }

  // ── مراقبة الطلبات: تسوية الأرباح + الاسترداد/العكس عند الإلغاء ──
  void _onOrdersChanged() {
    final checkout = _checkout;
    final market = _market;
    if (checkout == null || market == null || _disposed) return;
    var changed = false;
    final myId = market.mySellerProfile?.id;

    for (final order in checkout.orders) {
      if (_seenOrders.add(order.id)) {
        if (myId != null) {
          for (final line in order.lines) {
            if (!line.productId.startsWith('mk_')) continue;
            final listing = market.byId(line.productId.substring(3));
            if (listing == null || listing.sellerId != myId) continue;
            _creditEarning(
              gross: line.unitPrice * line.quantity,
              orderId: order.id,
              listingTitle: listing.title,
            );
            changed = true;
          }
        }
      }

      if (order.status == OrderStatus.cancelled &&
          _settledCancels.add(order.id)) {
        // استرداد دفع المحفظة فقط — البطاقة التجريبية لا تمر بالمحفظة.
        if (order.paid && order.paymentMethod == PaymentMethod.wallet) {
          _refund(order.total, orderId: order.id);
          changed = true;
        }
        // عكس أرباح هذا الطلب إن كانت لي (بحد الرصيد المتاح).
        final earned = _orderEarnings[order.id] ?? 0;
        if (earned > 0) {
          final claw = earned < _balance ? earned : _balance;
          if (claw > 0) {
            _balance -= claw;
            _lifetimeEarnings -= claw;
            final reduceEarned =
                earned < _earnedAvailable ? earned : _earnedAvailable;
            _earnedAvailable -= reduceEarned;
            _add(WalletTxn(
              id: _newId(),
              kind: WalletTxnKind.adjustment,
              amount: -claw,
              balanceAfter: _balance,
              title: 'عكس أرباح الطلب ${order.id}',
              note: 'أُلغي الطلب فاستُردت تسوية الأرباح التجريبية.',
              referenceId: order.id,
              createdAt: DateTime.now(),
            ));
          }
          _orderEarnings[order.id] = 0;
          changed = true;
        }
      }
    }
    if (changed) _notify();
  }

  /// يُستخدم في واجهة السلة/الدفع لعرض ملاءة الرصيد قبل التأكيد.
  bool canAffordCart() => _cart.totals.total <= _balance;

  @override
  void dispose() {
    _disposed = true;
    _checkout?.removeListener(_onOrdersChanged);
    super.dispose();
  }
}
