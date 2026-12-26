import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../controllers/coin_controller.dart';
import 'coin_shop_screen.dart';
import 'withdraw_screen.dart';

class LiveWalletScreen extends StatelessWidget {
  final CoinController coinController;
  const LiveWalletScreen({super.key, required this.coinController});

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.of(context).disableAnimations;
    return Scaffold(
      backgroundColor: LiveColors.bg,
      appBar: AppBar(
        backgroundColor: LiveColors.bg,
        foregroundColor: LiveColors.text,
        title: const Text('المحفظة'),
      ),
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(16), children: [
          Container(
            padding: const EdgeInsets.symmetric(vertical: 36),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF3A3A3C), Color(0xFF151516)],
              ),
            ),
            child: Column(children: [
              const Text('الرصيد التجريبي',
                  style: TextStyle(color: Colors.white70)),
              const SizedBox(height: 8),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: coinController.balance.toDouble()),
                duration: still
                    ? Duration.zero
                    : const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (_, v, __) => Text('${v.round()} 🪙',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 40,
                        fontWeight: FontWeight.w900)),
              ),
            ]),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
                minimumSize: const Size.fromHeight(52)),
            icon: const Icon(Icons.add),
            label: const Text('شحن العملات'),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const CoinShopScreen())),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white24),
                minimumSize: const Size.fromHeight(52)),
            icon: const Icon(Icons.account_balance_outlined),
            label: const Text('سحب الأرباح'),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const WithdrawScreen())),
          ),
          const SizedBox(height: 16),
          const Text(
            'معاينة محلية. الشحن والسحب يحتاجان مزوّد دفع وسيرفر.',
            textAlign: TextAlign.center,
            style: TextStyle(color: LiveColors.text2, fontSize: 12),
          ),
        ]),
      ),
    );
  }
}
