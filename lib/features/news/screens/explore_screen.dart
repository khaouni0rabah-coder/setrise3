import 'package:flutter/material.dart';
import 'package:setrise/core/theme/aurora.dart';

import '../data/mock_rize_explore.dart';
import '../models/rize_explore_model.dart';
import '../theme/app_colors.dart';

/// Local Explore browser. Search and category selection operate on the
/// available Explore catalogue; a remote discovery API is not connected yet.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String? _selectedCategory;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _setCategory(String category) {
    setState(() {
      _selectedCategory = _selectedCategory == category ? null : category;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = NewsAuroraPalette.of(context);
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final query = _query.trim().toLowerCase();
    final visibleItems = mockExplore.where((item) {
      final matchesQuery = query.isEmpty ||
          item.title.toLowerCase().contains(query) ||
          item.description.toLowerCase().contains(query) ||
          item.category.toLowerCase().contains(query);
      final matchesCategory =
          _selectedCategory == null || item.category == _selectedCategory;
      return matchesQuery && matchesCategory;
    }).toList(growable: false);

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 16, 8),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Go back',
                    onPressed: () => Navigator.maybePop(context),
                    icon: Icon(Icons.arrow_back_rounded, color: colors.textPrimary),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Explore',
                          style: TextStyle(
                            color: colors.textPrimary,
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          'Discover topics and creators',
                          style: TextStyle(
                            color: colors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 12),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _query = value),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Search topics',
                  hintStyle: TextStyle(color: colors.textHint),
                  prefixIcon: Icon(Icons.search_rounded, color: colors.textSecondary),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                          icon: Icon(Icons.close_rounded, color: colors.textSecondary),
                        ),
                  filled: true,
                  fillColor: colors.surface,
                  contentPadding: const EdgeInsets.symmetric(vertical: 13),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: colors.border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: colors.accent, width: 1.4),
                  ),
                ),
                style: TextStyle(color: colors.textPrimary, fontSize: 14),
              ),
            ),
            if (_selectedCategory != null || _query.isNotEmpty)
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${visibleItems.length} ${visibleItems.length == 1 ? 'topic' : 'topics'} found',
                        style: TextStyle(color: colors.textSecondary, fontSize: 12),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _query = '';
                          _selectedCategory = null;
                        });
                      },
                      icon: const Icon(Icons.filter_alt_off_rounded, size: 16),
                      label: const Text('Clear'),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: AnimatedSwitcher(
                duration: reduceMotion ? Duration.zero : AuroraMotion.standard,
                switchInCurve: AuroraMotion.standardCurve,
                switchOutCurve: AuroraMotion.standardCurve,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0, 0.025),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                ),
                child: visibleItems.isEmpty
                    ? _EmptyExploreState(
                        key: ValueKey('empty-$_query-$_selectedCategory'),
                        colors: colors,
                      )
                    : GridView.builder(
                        key: ValueKey('grid-$_query-$_selectedCategory'),
                        padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 20),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.98,
                        ),
                        itemCount: visibleItems.length,
                        itemBuilder: (context, index) => _ExploreCategoryCard(
                          item: visibleItems[index],
                          selected: _selectedCategory == visibleItems[index].category,
                          colors: colors,
                          onTap: () => _setCategory(visibleItems[index].category),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ExploreCategoryCard extends StatelessWidget {
  const _ExploreCategoryCard({
    required this.item,
    required this.selected,
    required this.colors,
    required this.onTap,
  });

  final RizeExploreModel item;
  final bool selected;
  final NewsAuroraPalette colors;
  final VoidCallback onTap;

  IconData get _icon {
    switch (item.category.toLowerCase()) {
      case 'tech':
        return Icons.devices_rounded;
      case 'sports':
        return Icons.sports_soccer_rounded;
      case 'music':
        return Icons.headphones_rounded;
      case 'art':
        return Icons.palette_rounded;
      default:
        return Icons.explore_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: MediaQuery.of(context).disableAnimations
              ? Duration.zero
              : AuroraMotion.micro,
          curve: AuroraMotion.microCurve,
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: selected ? colors.brand.withOpacity(0.08) : colors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? colors.brand : colors.border,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(_icon, color: selected ? colors.brand : colors.accent, size: 27),
                  const Spacer(),
                  if (selected)
                    Icon(Icons.check_circle_rounded, color: colors.brand, size: 18)
                  else
                    Icon(Icons.arrow_outward_rounded,
                        color: colors.textHint, size: 17),
                ],
              ),
              const Spacer(),
              Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: colors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                item.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: colors.textSecondary, fontSize: 12, height: 1.35),
              ),
              const SizedBox(height: 9),
              Text(
                selected ? 'Selected · tap to clear' : item.category,
                style: TextStyle(
                  color: selected ? colors.brand : colors.textHint,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyExploreState extends StatelessWidget {
  const _EmptyExploreState({super.key, required this.colors});

  final NewsAuroraPalette colors;

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 90),
        Icon(Icons.search_off_rounded, size: 44, color: colors.textHint),
        const SizedBox(height: 12),
        Text(
          'No topics found',
          textAlign: TextAlign.center,
          style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 5),
        Text(
          'Try another search or clear the selected category.',
          textAlign: TextAlign.center,
          style: TextStyle(color: colors.textSecondary, fontSize: 12),
        ),
      ],
    );
  }
}
