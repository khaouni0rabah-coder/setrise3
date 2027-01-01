import 'package:flutter/material.dart';

import '../controllers/chat_controller.dart';
import '../models/chat_conversation.dart';
import '../theme/chat_motion.dart';
import '../theme/chat_theme.dart';
import '../theme/chat_tokens.dart';
import '../widgets/chat_interactive_controls.dart';
import 'chat_calls_tab_view.dart';
import 'chat_conversation_screen.dart';
import 'chat_inbox_screen.dart';

/// Top-level adaptive SetRise Chat shell.
///
/// - Mobile/narrow widths (< 780px): single-pane navigation with a restrained
///   monochrome bottom bar that hides automatically while the keyboard is open.
/// - Tablet/desktop widths (>= 780px): master-detail split pane retaining the
///   inbox list alongside the active conversation without stretching phone bars.
class ChatShellScreen extends StatefulWidget {
  const ChatShellScreen({
    super.key,
    required this.controller,
  });

  final ChatController controller;

  @override
  State<ChatShellScreen> createState() => _ChatShellScreenState();
}

class _ChatShellScreenState extends State<ChatShellScreen> {
  int _selectedTabIndex = 0;
  String? _mobileOpenConversationId;

  static const List<_ShellTabSpec> _tabs = <_ShellTabSpec>[
    _ShellTabSpec(
      label: 'الرسائل',
      icon: Icons.chat_bubble_outline_rounded,
      activeIcon: Icons.chat_bubble_rounded,
    ),
    _ShellTabSpec(
      label: 'المكالمات',
      icon: Icons.call_outlined,
      activeIcon: Icons.call_rounded,
    ),
    _ShellTabSpec(
      label: 'المظهر',
      icon: Icons.tune_rounded,
      activeIcon: Icons.tune_rounded,
    ),
  ];

  void _openConversation(ChatConversation conversation) {
    if (MediaQuery.sizeOf(context).width >= ChatMetrics.tabletBreakpoint) {
      widget.controller.setActiveConversation(conversation.id);
    } else {
      setState(() {
        _mobileOpenConversationId = conversation.id;
      });
      widget.controller.setActiveConversation(conversation.id);
    }
  }

  void _selectTab(int index) {
    if (_selectedTabIndex == index) return;
    ChatHaptics.selection();
    setState(() => _selectedTabIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (BuildContext context, Widget? _) {
        final theme = widget.controller.chatTheme;
        final palette = theme.palette;
        final isWide = MediaQuery.sizeOf(context).width >=
            ChatMetrics.tabletBreakpoint;
        final keyboardVisible = MediaQuery.viewInsetsOf(context).bottom > 0;

        return ChatThemeScope(
          theme: theme,
          child: Directionality(
            textDirection: widget.controller.locale.languageCode == 'ar'
                ? TextDirection.rtl
                : TextDirection.ltr,
            child: isWide
                ? _buildWideLayout(context, theme)
                : _buildMobileLayout(context, palette, keyboardVisible),
          ),
        );
      },
    );
  }

  Widget _buildMobileLayout(
    BuildContext context,
    ChatPalette palette,
    bool keyboardVisible,
  ) {
    if (_mobileOpenConversationId != null) {
      return ChatConversationScreen(
        controller: widget.controller,
        conversationId: _mobileOpenConversationId!,
        showBackButton: true,
        onBackPressed: () {
          setState(() => _mobileOpenConversationId = null);
          widget.controller.setActiveConversation(null);
        },
      );
    }

    return Scaffold(
      backgroundColor: palette.canvas,
      body: IndexedStack(
        index: _selectedTabIndex,
        children: <Widget>[
          ChatInboxScreen(
            controller: widget.controller,
            onOpenConversation: _openConversation,
          ),
          ChatCallsTabView(
            controller: widget.controller,
            onOpenConversation: _openConversation,
          ),
          _ChatSettingsAndAppearanceTab(controller: widget.controller),
        ],
      ),
      bottomNavigationBar: keyboardVisible
          ? null
          : _MonochromeBottomBar(
              selectedIndex: _selectedTabIndex,
              tabs: _tabs,
              unreadBadgeCount: widget.controller.totalUnreadCount,
              onSelected: _selectTab,
            ),
    );
  }

  Widget _buildWideLayout(BuildContext context, ChatThemeData theme) {
    final palette = theme.palette;
    final activeId = widget.controller.activeConversationId ??
        (widget.controller.visibleConversations.isNotEmpty
            ? widget.controller.visibleConversations.first.id
            : null);

    return Scaffold(
      backgroundColor: palette.canvas,
      body: SafeArea(
        child: Row(
          children: <Widget>[
            _MonochromeSideRail(
              selectedIndex: _selectedTabIndex,
              tabs: _tabs,
              unreadBadgeCount: widget.controller.totalUnreadCount,
              onSelected: _selectTab,
            ),
            Container(
              width: ChatMetrics.tabletMasterPaneWidth,
              decoration: BoxDecoration(
                border: BorderDirectional(
                  end: BorderSide(color: palette.outlineSubtle),
                ),
              ),
              child: IndexedStack(
                index: _selectedTabIndex,
                children: <Widget>[
                  ChatInboxScreen(
                    controller: widget.controller,
                    embeddedInSplitPane: true,
                    onOpenConversation: _openConversation,
                  ),
                  ChatCallsTabView(
                    controller: widget.controller,
                    onOpenConversation: _openConversation,
                  ),
                  _ChatSettingsAndAppearanceTab(controller: widget.controller),
                ],
              ),
            ),
            Expanded(
              child: activeId != null
                  ? ChatConversationScreen(
                      controller: widget.controller,
                      conversationId: activeId,
                      showBackButton: false,
                    )
                  : Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            Icons.forum_outlined,
                            size: 40,
                            color: palette.textTertiary,
                          ),
                          const SizedBox(height: ChatSpacing.sm),
                          Text(
                            'اختر محادثة للبدء',
                            style: ChatTypography.sectionTitle.copyWith(
                              color: palette.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShellTabSpec {
  const _ShellTabSpec({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
}

class _MonochromeBottomBar extends StatelessWidget {
  const _MonochromeBottomBar({
    required this.selectedIndex,
    required this.tabs,
    required this.unreadBadgeCount,
    required this.onSelected,
  });

  final int selectedIndex;
  final List<_ShellTabSpec> tabs;
  final int unreadBadgeCount;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    final reduced = ChatMotion.isReducedMotion(context);

    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        border: Border(top: BorderSide(color: palette.outlineSubtle)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            children: List<Widget>.generate(tabs.length, (int index) {
              final spec = tabs[index];
              final active = index == selectedIndex;
              return Expanded(
                child: Semantics(
                  button: true,
                  selected: active,
                  label: spec.label,
                  child: InkWell(
                    onTap: () => onSelected(index),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        AnimatedContainer(
                          duration: reduced ? Duration.zero : ChatMotion.micro,
                          width: 36,
                          height: 28,
                          decoration: BoxDecoration(
                            color: active
                                ? palette.selectedOverlay
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(ChatRadii.pill),
                          ),
                          alignment: Alignment.center,
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: Stack(
                              clipBehavior: Clip.none,
                              alignment: Alignment.center,
                              children: <Widget>[
                                Icon(
                                  active ? spec.activeIcon : spec.icon,
                                  size: 22,
                                  color: active
                                      ? palette.textPrimary
                                      : palette.textTertiary,
                                ),
                                if (index == 0 && unreadBadgeCount > 0)
                                  PositionedDirectional(
                                    top: -4,
                                    end: -8,
                                    child: Container(
                                      constraints: const BoxConstraints(
                                        minWidth: 16,
                                        minHeight: 16,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: palette.unreadBadgeBg,
                                        borderRadius: BorderRadius.circular(
                                          ChatRadii.pill,
                                        ),
                                        border: Border.all(
                                          color: palette.surface,
                                          width: 1.4,
                                        ),
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        unreadBadgeCount > 99
                                            ? '99+'
                                            : '$unreadBadgeCount',
                                        style: ChatTypography.counter.copyWith(
                                          color: palette.unreadBadgeFg,
                                          fontSize: 9.5,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          spec.label,
                          style: ChatTypography.counter.copyWith(
                            fontSize: 11,
                            color: active
                                ? palette.textPrimary
                                : palette.textTertiary,
                            fontWeight:
                                active ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _MonochromeSideRail extends StatelessWidget {
  const _MonochromeSideRail({
    required this.selectedIndex,
    required this.tabs,
    required this.unreadBadgeCount,
    required this.onSelected,
  });

  final int selectedIndex;
  final List<_ShellTabSpec> tabs;
  final int unreadBadgeCount;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    return Container(
      width: 72,
      decoration: BoxDecoration(
        color: palette.surface,
        border: BorderDirectional(
          end: BorderSide(color: palette.outlineSubtle),
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: ChatSpacing.md),
      child: Column(
        children: <Widget>[
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: palette.actionPrimary,
              borderRadius: BorderRadius.circular(ChatRadii.control),
            ),
            alignment: Alignment.center,
            child: Text(
              'SR',
              style: ChatTypography.button.copyWith(
                color: palette.onActionPrimary,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
              ),
            ),
          ),
          const SizedBox(height: ChatSpacing.lg),
          for (var i = 0; i < tabs.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: ChatSpacing.xs),
              child: ChatIconButton(
                icon: tabs[i].icon,
                activeIcon: tabs[i].activeIcon,
                tooltip: tabs[i].label,
                isActive: i == selectedIndex,
                badgeCount: i == 0 ? unreadBadgeCount : 0,
                backgroundColor: i == selectedIndex
                    ? palette.selectedOverlay
                    : Colors.transparent,
                onPressed: () => onSelected(i),
              ),
            ),
        ],
      ),
    );
  }
}

/// Settings, Appearance, Wallpaper & RTL/LTR verification surface.
class _ChatSettingsAndAppearanceTab extends StatelessWidget {
  const _ChatSettingsAndAppearanceTab({required this.controller});

  final ChatController controller;

  @override
  Widget build(BuildContext context) {
    final theme = ChatThemeData.of(context);
    final palette = theme.palette;

    return Scaffold(
      backgroundColor: palette.canvas,
      appBar: AppBar(
        backgroundColor: palette.canvas,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'المظهر والإعدادات',
          style: ChatTypography.screenTitle.copyWith(color: palette.textPrimary),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(ChatSpacing.md),
        children: <Widget>[
          _SettingsSection(
            title: 'نمط الرسائل والتجربة',
            palette: palette,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SegmentedButton<ChatLayoutStyle>(
                  segments: const <ButtonSegment<ChatLayoutStyle>>[
                    ButtonSegment<ChatLayoutStyle>(
                      value: ChatLayoutStyle.telegram,
                      label: Text('تيليجرام'),
                      icon: Icon(Icons.forum_outlined, size: 18),
                    ),
                    ButtonSegment<ChatLayoutStyle>(
                      value: ChatLayoutStyle.instagramDirect,
                      label: Text('إنستقرام دايركت'),
                      icon: Icon(Icons.chat_bubble_outline_rounded, size: 18),
                    ),
                  ],
                  selected: <ChatLayoutStyle>{controller.layoutStyle},
                  onSelectionChanged: (Set<ChatLayoutStyle> next) {
                    ChatHaptics.selection();
                    controller.setLayoutStyle(next.first);
                  },
                ),
                const SizedBox(height: ChatSpacing.sm),
                Text(
                  controller.layoutStyle == ChatLayoutStyle.telegram
                      ? 'فقاعات تيليجرام الغنية مع مجلدات، رسائل مثبتة، ألبومات ذكية، وقنوات رسمية.'
                      : 'فقاعات Instagram Direct المسطحة والنظيفة مع شريط الملاحظات السريعة والضغط المزدوج للتفاعل.',
                  style: ChatTypography.metadata.copyWith(
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: ChatSpacing.md),
          _SettingsSection(
            title: 'السمة اللغوية والاتجاه (RTL / LTR)',
            palette: palette,
            child: SegmentedButton<String>(
              segments: const <ButtonSegment<String>>[
                ButtonSegment<String>(
                  value: 'ar',
                  label: Text('العربية (RTL)'),
                ),
                ButtonSegment<String>(
                  value: 'en',
                  label: Text('English (LTR)'),
                ),
              ],
              selected: <String>{controller.locale.languageCode},
              onSelectionChanged: (Set<String> next) {
                ChatHaptics.selection();
                controller.setLocale(Locale(next.first));
              },
            ),
          ),
          const SizedBox(height: ChatSpacing.md),
          _SettingsSection(
            title: 'السمة اللونية الأحادية',
            palette: palette,
            child: SegmentedButton<ThemeMode>(
              segments: const <ButtonSegment<ThemeMode>>[
                ButtonSegment<ThemeMode>(
                  value: ThemeMode.dark,
                  label: Text('Obsidian Dark'),
                  icon: Icon(Icons.dark_mode_outlined, size: 18),
                ),
                ButtonSegment<ThemeMode>(
                  value: ThemeMode.light,
                  label: Text('Editorial Light'),
                  icon: Icon(Icons.light_mode_outlined, size: 18),
                ),
              ],
              selected: <ThemeMode>{controller.themeMode},
              onSelectionChanged: (Set<ThemeMode> next) {
                ChatHaptics.selection();
                controller.setThemeMode(next.first);
              },
            ),
          ),
          const SizedBox(height: ChatSpacing.md),
          _SettingsSection(
            title: 'خلفية المحادثة',
            palette: palette,
            child: Wrap(
              spacing: ChatSpacing.xs,
              runSpacing: ChatSpacing.xs,
              children: ChatWallpaperStyle.values.map((ChatWallpaperStyle wp) {
                final selected = controller.wallpaperStyle == wp;
                final label = switch (wp) {
                  ChatWallpaperStyle.pureCanvas => 'صافي',
                  ChatWallpaperStyle.graphiteMesh => 'غرافيت ناعم',
                  ChatWallpaperStyle.architecturalGrid => 'شبكة هندسية',
                  ChatWallpaperStyle.editorialPaper => 'ورق تحريري',
                };
                return ChoiceChip(
                  label: Text(label),
                  selected: selected,
                  onSelected: (_) {
                    ChatHaptics.selection();
                    controller.setWallpaperStyle(wp);
                  },
                );
              }).toList(growable: false),
            ),
          ),
          const SizedBox(height: ChatSpacing.md),
          _SettingsSection(
            title: 'حالة طبقة البيانات والخدمات',
            palette: palette,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _StatusLine(
                  label: 'المستودع المحلي (InMemoryChatRepository)',
                  value: controller.isInitialized ? 'متصل محلياً' : 'قيد التهيئة',
                  ok: controller.isInitialized,
                ),
                const SizedBox(height: 6),
                _StatusLine(
                  label: 'التزامن اللحظي (LocalChatRealtimeService)',
                  value: controller.realtimeService.isConnected
                      ? 'نشط (محلي)'
                      : 'غير متصل',
                  ok: controller.realtimeService.isConnected,
                ),
                const SizedBox(height: 6),
                _StatusLine(
                  label: 'منسّق الوسائط الأحادي (ChatMediaService)',
                  value: 'جاهز لصوت وفيديو الرسائل',
                  ok: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({
    required this.title,
    required this.palette,
    required this.child,
  });

  final String title;
  final ChatPalette palette;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          title,
          style: ChatTypography.metadata.copyWith(
            color: palette.textSecondary,
          ),
        ),
        const SizedBox(height: ChatSpacing.xs),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(ChatSpacing.md),
          decoration: BoxDecoration(
            color: palette.surface,
            borderRadius: BorderRadius.circular(ChatRadii.control),
            border: Border.all(color: palette.outlineSubtle),
          ),
          child: child,
        ),
      ],
    );
  }
}

class _StatusLine extends StatelessWidget {
  const _StatusLine({
    required this.label,
    required this.value,
    required this.ok,
  });

  final String label;
  final String value;
  final bool ok;

  @override
  Widget build(BuildContext context) {
    final palette = ChatThemeData.of(context).palette;
    return Row(
      children: <Widget>[
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: ok ? palette.statusOnline : palette.statusWarning,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: ChatSpacing.xs),
        Expanded(
          child: Text(
            label,
            style: ChatTypography.secondaryBody.copyWith(
              color: palette.textPrimary,
            ),
          ),
        ),
        Text(
          value,
          style: ChatTypography.counter.copyWith(
            color: palette.textSecondary,
          ),
        ),
      ],
    );
  }
}
