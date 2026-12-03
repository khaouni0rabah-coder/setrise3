import 'package:flutter/material.dart';
import 'package:setrise/core/theme/aurora.dart';
import '../theme/app_colors.dart';

class VipLevel {
  final String name;
  final int requiredCoins;
  final Color badgeColor;
  final String badgeIcon;
  final List<String> perks;

  VipLevel({
    required this.name,
    required this.requiredCoins,
    required this.badgeColor,
    required this.badgeIcon,
    required this.perks,
  });
}

// تم تعريفه كـ بشكل صحيح
List<VipLevel> vipLevels = [
  VipLevel(
      name: 'VIP',
      requiredCoins: 100,
      badgeColor: AuroraColors.dark.warning,
      badgeIcon: '⭐',
      perks: ['شارة VIP', 'دخول الغرف المميزة', 'رموز تعبيرية حصرية']),
  VipLevel(
      name: 'Gold VIP',
      requiredCoins: 500,
      badgeColor: AuroraColors.dark.warning,
      badgeIcon: '🌟',
      perks: ['كل مزايا VIP', 'أولوية في الدردشة', 'هدية يومية مجانية']),
  VipLevel(
      name: 'Diamond VIP',
      requiredCoins: 2000,
      badgeColor: AuroraColors.dark.secondary,
      badgeIcon: '💎',
      perks: ['كل مزايا Gold', 'مدير في الغرف', 'خصم 20% على الهدايا']),
  VipLevel(
      name: 'Legend',
      requiredCoins: 10000,
      badgeColor: AuroraColors.dark.error,
      badgeIcon: '👑',
      perks: ['كل المزايا', 'غرفة خاصة', 'مدير عام', 'ربح من البثوث']),
];
