/// Settings screen — Aurora UI v4.0 (spec section 13).
///
/// Grouped, scannable navigation built from [SectionedListRow]:
/// Account, Privacy, Notifications, Appearance (Dark / Light / System
/// toggle lives here, wired to the Aurora theme-mode provider),
/// Support, and a final destructive-only section (Log Out, Delete
/// Account) where icon and label both use the error color.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/sectioned_list_row.dart';
import '../../studio/theme/studio_theme_provider.dart';
import '../theme/app_colors.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _isPrivateAccount = false;
  bool _notificationsLikes = true;
  bool _notificationsComments = true;
  bool _notificationsFollows = true;

  @override
  Widget build(BuildContext context) {
    final colors = AuroraColors.of(Theme.of(context).brightness);
    final themeMode = ref.watch(studioThemeModeProvider);

    return Scaffold(
      backgroundColor: SettingsColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Icon(
                      Icons.arrow_back_ios_new,
                      color: SettingsColors.textPrimary,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Settings',
                      style: AuroraTextStyles.titleLarge.copyWith(
                        color: SettingsColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Divider(color: colors.divider, height: 1),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  // ── Account ──
                  SectionedListSection(
                    title: 'Account',
                    rows: [
                      SectionedListRow(
                        icon: Icons.person_outline,
                        label: 'Personal Information',
                        subtitle: 'Name, username, bio, avatar',
                        trailing: SectionedListRow.chevron(context),
                        onTap: () {
                          // TODO: edit profile
                        },
                      ),
                      SectionedListRow(
                        icon: Icons.lock_outline,
                        label: 'Privacy & Security',
                        subtitle: 'Password, two-factor authentication',
                        trailing: SectionedListRow.chevron(context),
                        onTap: () {
                          // TODO: privacy settings
                        },
                      ),
                      SectionedListRow(
                        icon: Icons.visibility_off_outlined,
                        label: 'Private Account',
                        subtitle:
                            'Only approved followers can see your content',
                        trailing: Switch(
                          value: _isPrivateAccount,
                          onChanged: (v) =>
                              setState(() => _isPrivateAccount = v),
                        ),
                      ),
                      SectionedListRow(
                        icon: Icons.block_outlined,
                        label: 'Blocked Accounts',
                        subtitle: 'Manage blocked users',
                        trailing: SectionedListRow.chevron(context),
                        onTap: () {
                          // TODO: blocked list
                        },
                      ),
                      SectionedListRow(
                        icon: Icons.flag_outlined,
                        label: 'Report a Problem',
                        subtitle: 'Report a technical issue or abuse',
                        trailing: SectionedListRow.chevron(context),
                        onTap: () {
                          // TODO: report
                        },
                      ),
                    ],
                  ),

                  // ── Notifications ──
                  SectionedListSection(
                    title: 'Notifications',
                    rows: [
                      SectionedListRow(
                        icon: Icons.favorite_border,
                        label: 'Likes',
                        subtitle: 'When someone likes your content',
                        trailing: Switch(
                          value: _notificationsLikes,
                          onChanged: (v) =>
                              setState(() => _notificationsLikes = v),
                        ),
                      ),
                      SectionedListRow(
                        icon: Icons.chat_bubble_outline,
                        label: 'Comments',
                        subtitle: 'When someone comments on your posts',
                        trailing: Switch(
                          value: _notificationsComments,
                          onChanged: (v) => setState(
                            () => _notificationsComments = v,
                          ),
                        ),
                      ),
                      SectionedListRow(
                        icon: Icons.person_add_outlined,
                        label: 'Follows',
                        subtitle: 'When someone follows you',
                        trailing: Switch(
                          value: _notificationsFollows,
                          onChanged: (v) =>
                              setState(() => _notificationsFollows = v),
                        ),
                      ),
                    ],
                  ),

                  // ── Appearance (Aurora theme mode) ──
                  SectionedListSection(
                    title: 'Appearance',
                    rows: [
                      SectionedListRow(
                        icon: Icons.dark_mode_outlined,
                        label: 'Appearance',
                        subtitle: _themeModeLabel(themeMode),
                        trailing: DropdownButton<ThemeMode>(
                          value: themeMode,
                          underline: const SizedBox.shrink(),
                          style: AuroraTextStyles.caption.copyWith(
                            color: colors.textSecondary,
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: ThemeMode.system,
                              child: Text('System'),
                            ),
                            DropdownMenuItem(
                              value: ThemeMode.dark,
                              child: Text('Dark'),
                            ),
                            DropdownMenuItem(
                              value: ThemeMode.light,
                              child: Text('Light'),
                            ),
                          ],
                          onChanged: (mode) {
                            if (mode == null) return;
                            ref
                                .read(studioThemeModeProvider.notifier)
                                .setMode(mode);
                          },
                        ),
                      ),
                    ],
                  ),

                  // ── Support ──
                  SectionedListSection(
                    title: 'Support',
                    rows: [
                      SectionedListRow(
                        icon: Icons.help_outline,
                        label: 'Help Center',
                        subtitle: 'FAQs and tutorials',
                        trailing: SectionedListRow.chevron(context),
                        onTap: () {},
                      ),
                      SectionedListRow(
                        icon: Icons.info_outline,
                        label: 'About SetRise',
                        subtitle: 'Version 1.0.0, build 2026',
                        trailing: SectionedListRow.chevron(context),
                        onTap: () {},
                      ),
                      SectionedListRow(
                        icon: Icons.rate_review_outlined,
                        label: 'Rate Us',
                        subtitle: 'Leave a review',
                        trailing: SectionedListRow.chevron(context),
                        onTap: () {},
                      ),
                    ],
                  ),

                  // ── Destructive-only section ──
                  // Icon and label both use the error color.
                  SectionedListSection(
                    title: 'Account Actions',
                    rows: [
                      SectionedListRow(
                        icon: Icons.logout,
                        label: 'Log Out',
                        subtitle: 'Sign out of your account',
                        destructive: true,
                        onTap: _showLogoutConfirmation,
                      ),
                      SectionedListRow(
                        icon: Icons.delete_outline,
                        label: 'Delete Account',
                        subtitle:
                            'Permanently remove your account and data',
                        destructive: true,
                        onTap: _showDeleteAccountConfirmation,
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _themeModeLabel(ThemeMode mode) => switch (mode) {
        ThemeMode.dark => 'Dark',
        ThemeMode.light => 'Light',
        ThemeMode.system => 'System',
      };

  void _showLogoutConfirmation() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: SettingsColors.surface,
        title: const Text(
          'Log Out',
          style: TextStyle(color: SettingsColors.textPrimary),
        ),
        content: const Text(
          'Are you sure you want to log out?',
          style: TextStyle(color: SettingsColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Cancel',
              style: TextStyle(color: SettingsColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              // TODO: perform logout
            },
            child: const Text(
              'Log Out',
              style: TextStyle(color: SettingsColors.red),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountConfirmation() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: SettingsColors.surface,
        title: const Text(
          'Delete Account',
          style: TextStyle(color: SettingsColors.red),
        ),
        content: const Text(
          'This will permanently delete your account and all data. This action cannot be undone.',
          style: TextStyle(color: SettingsColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Cancel',
              style: TextStyle(color: SettingsColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              // TODO: delete account
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: SettingsColors.red),
            ),
          ),
        ],
      ),
    );
  }
}
