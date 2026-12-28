import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:trip_share_app/models/tour.dart';
import 'package:trip_share_app/models/tour_filters.dart';
import 'package:trip_share_app/theme/design_system.dart';
import 'package:trip_share_app/utils/formatters.dart';
import 'package:trip_share_app/widgets/glass.dart';
import 'package:trip_share_app/widgets/journey_type_selector.dart';
import 'package:trip_share_app/widgets/premium_tour_card.dart';
import 'package:trip_share_app/widgets/skeleton_loader.dart';
import 'package:trip_share_app/widgets/tour_filter_sheet.dart';

/// Home tab content: hero, search, categories and the tour cards.
///
/// Takes plain data so it can be rendered without Firebase.
class HomeFeed extends StatefulWidget {
  const HomeFeed({
    super.key,
    required this.tours,
    required this.completedTours,
    required this.greeting,
    required this.userName,
    required this.onOpenTour,
    required this.onShareTour,
    required this.onOpenProfile,
    this.photoUrl = '',
    this.isLoading = false,
    this.hasError = false,
  });

  final List<Tour> tours;
  final int completedTours;
  final String greeting;
  final String userName;
  final String photoUrl;
  final bool isLoading;
  final bool hasError;
  final ValueChanged<Tour> onOpenTour;
  final ValueChanged<Tour> onShareTour;
  final VoidCallback onOpenProfile;

  @override
  State<HomeFeed> createState() => _HomeFeedState();
}

class _HomeFeedState extends State<HomeFeed>
    with SingleTickerProviderStateMixin {
  final TextEditingController _search = TextEditingController();
  late final AnimationController _fade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    value: 1,
  );
  TourFilters _filters = const TourFilters();
  DateTime? _date;
  int _tab = 0; // 0 = active tours, 1 = idle tours

  @override
  void initState() {
    super.initState();
    _search.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _search.dispose();
    _fade.dispose();
    super.dispose();
  }

  void _onSearchChanged() => setState(() {});

  bool get _isFiltered =>
      _filters.activeCount > 0 ||
      _filters.category != 'All' ||
      _date != null ||
      _search.text.trim().isNotEmpty;

  void _clearAll() {
    _search.clear();
    setState(() {
      _filters = const TourFilters();
      _date = null;
    });
  }

  void _selectTab(int index) {
    if (index == _tab) return;
    setState(() => _tab = index);
    _fade.forward(from: 0);
  }

  Future<void> _openFilters() async {
    final next = await showTourFilterSheet(context, _filters);
    if (next != null && mounted) setState(() => _filters = next);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 5),
    );
    if (date != null && mounted) setState(() => _date = date);
  }

  @override
  Widget build(BuildContext context) {
    final matching = _filters.apply(
      widget.tours,
      query: _search.text,
      date: _date,
    );
    final active =
        matching
            .where(
              (t) =>
                  (t.sourceIdleTourId.isNotEmpty || t.isCommunityRide) &&
                  !t.isPrivate,
            )
            .toList()
          ..sort((a, b) => b.startDate.compareTo(a.startDate));
    final idle =
        matching
            .where((t) => t.sourceIdleTourId.isEmpty && !t.isCommunityRide)
            .toList()
          ..sort((a, b) => a.startDate.compareTo(b.startDate));
    final visible = _tab == 0 ? active : idle;

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
            sliver: SliverToBoxAdapter(child: _buildSearchBar()),
          ),
          SliverToBoxAdapter(child: _buildCategories()),
          SliverToBoxAdapter(child: _buildHeading()),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
            sliver: SliverToBoxAdapter(
              child: JourneyTypeSelector(
                selectedIndex: _tab,
                activeCount: active.length,
                idleCount: idle.length,
                onChanged: _selectTab,
              ),
            ),
          ),
          if (_isFiltered) SliverToBoxAdapter(child: _buildFilterSummary()),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              16,
              0,
              16,
              MediaQuery.paddingOf(context).bottom + 16,
            ),
            sliver: SliverFadeTransition(
              opacity: _fade,
              sliver: _buildTours(visible),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTours(List<Tour> tours) {
    if (widget.isLoading) {
      return SliverList.builder(
        itemCount: 2,
        itemBuilder: (_, _) => const _TourCardSkeleton(),
      );
    }
    if (tours.isEmpty) {
      return SliverToBoxAdapter(
        child: widget.hasError
            ? const GlassMessage(
                icon: Icons.cloud_off_rounded,
                title: 'Tours could not be loaded',
                message:
                    'Check your internet connection and open the app again.',
              )
            : GlassMessage(
                icon: Icons.travel_explore_rounded,
                title: 'No tours found',
                message: _isFiltered
                    ? 'Nothing matches your search and filters.'
                    : 'Check the other tab, or come back later.',
                action: _isFiltered
                    ? OutlinedButton(
                        onPressed: _clearAll,
                        child: const Text('Clear filters'),
                      )
                    : null,
              ),
      );
    }
    return SliverList.builder(
      itemCount: tours.length,
      itemBuilder: (_, index) {
        final tour = tours[index];
        return PremiumTourCard(
          key: ValueKey(tour.id),
          tour: tour,
          onTap: () => widget.onOpenTour(tour),
          onShare: () => widget.onShareTour(tour),
        );
      },
    );
  }

  Widget _buildHeading() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 26, 16, 18),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.userName.isEmpty
                      ? widget.greeting
                      : '${widget.greeting}, ${widget.userName}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: DesignColors.textSecondary,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Your Next Escape',
                  style: TextStyle(
                    fontSize: 29,
                    height: 1.15,
                    letterSpacing: -0.8,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${widget.completedTours}+ tours completed across Sri Lanka',
                  style: const TextStyle(
                    color: DesignColors.textSecondary,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          _buildAvatar(),
        ],
      ),
    );
  }

  Widget _buildAvatar() {
    final fallback = Center(
      child: widget.userName.isEmpty
          ? const Icon(Icons.person_rounded, color: DesignColors.primary)
          : Text(
              widget.userName[0].toUpperCase(),
              style: const TextStyle(
                color: DesignColors.primary,
                fontSize: 19,
                fontWeight: FontWeight.w600,
              ),
            ),
    );
    return Semantics(
      button: true,
      label: 'Open profile',
      excludeSemantics: true,
      child: GestureDetector(
        onTap: widget.onOpenProfile,
        child: Container(
          width: 50,
          height: 50,
          clipBehavior: Clip.antiAlias,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: DesignColors.secondary,
          ),
          child: widget.photoUrl.isEmpty
              ? fallback
              : CachedNetworkImage(
                  imageUrl: widget.photoUrl,
                  fit: BoxFit.cover,
                  errorWidget: (_, _, _) => fallback,
                ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return GlassCard(
      radius: 28,
      padding: const EdgeInsets.fromLTRB(18, 4, 5, 4),
      child: Row(
        children: [
          const Icon(
            Icons.search_rounded,
            color: DesignColors.primary,
            size: 24,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _search,
              textInputAction: TextInputAction.search,
              style: const TextStyle(fontSize: 15),
              decoration: const InputDecoration(
                hintText: 'Search tours or places',
                filled: false,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 12),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
            ),
          ),
          if (_search.text.isNotEmpty)
            IconButton(
              tooltip: 'Clear search',
              onPressed: _search.clear,
              icon: const Icon(Icons.close_rounded, size: 19),
            ),
          _searchAction(
            icon: Icons.calendar_month_rounded,
            tooltip: 'Filter by date',
            active: _date != null,
            onPressed: _pickDate,
          ),
          const SizedBox(width: 4),
          _searchAction(
            icon: Icons.tune_rounded,
            tooltip: 'Filters',
            active: _filters.activeCount > 0,
            onPressed: _openFilters,
          ),
        ],
      ),
    );
  }

  Widget _searchAction({
    required IconData icon,
    required String tooltip,
    required bool active,
    required VoidCallback onPressed,
  }) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: 21),
      style: IconButton.styleFrom(
        fixedSize: const Size.square(44),
        foregroundColor: active
            ? DesignColors.onPrimary
            : DesignColors.textPrimary,
        backgroundColor: active ? DesignColors.primary : Colors.transparent,
      ),
    );
  }

  Widget _buildCategories() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        spacing: 8,
        children: [
          for (final MapEntry(key: name, value: icon) in tourCategories.entries)
            GlassChoice(
              label: name,
              icon: icon,
              selected: _filters.category == name,
              onTap: () =>
                  setState(() => _filters = _filters.copyWith(category: name)),
            ),
        ],
      ),
    );
  }

  Widget _buildFilterSummary() {
    final count = _filters.activeCount;
    final parts = [
      if (_date != null) formatShortDate(_date!),
      if (_filters.category != 'All') _filters.category,
      if (count > 0) '$count ${count == 1 ? 'filter' : 'filters'}',
      if (_search.text.trim().isNotEmpty) '"${_search.text.trim()}"',
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 8, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Showing ${parts.join(' · ')}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: DesignColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ),
          TextButton(onPressed: _clearAll, child: const Text('Clear')),
        ],
      ),
    );
  }
}

class _TourCardSkeleton extends StatelessWidget {
  const _TourCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return const GlassCard(
      margin: EdgeInsets.only(bottom: 20),
      radius: 30,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SkeletonLoader(height: 26, width: 130),
          SizedBox(height: 96),
          SkeletonLoader(height: 24, width: 230),
          SizedBox(height: 28),
          SkeletonLoader(height: 16),
          SizedBox(height: 12),
          SkeletonLoader(height: 16, width: 190),
          SizedBox(height: 26),
          SkeletonLoader(height: 48),
        ],
      ),
    );
  }
}
