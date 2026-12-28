import 'dart:async';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:trip_share_app/models/tour.dart';
import 'package:trip_share_app/screens/chats_list_screen.dart';
import 'package:trip_share_app/screens/community_rides_screen.dart';
import 'package:trip_share_app/screens/joined_tours_screen.dart';
import 'package:trip_share_app/screens/profile_screen.dart';
import 'package:trip_share_app/screens/tour_detail_screen.dart';
import 'package:trip_share_app/services/app_stats_service.dart';
import 'package:trip_share_app/services/auth_service.dart';
import 'package:trip_share_app/services/dynamic_link_service.dart';
import 'package:trip_share_app/services/joined_tour_service.dart';
import 'package:trip_share_app/services/tour_service.dart';
import 'package:trip_share_app/theme/design_system.dart';
import 'package:trip_share_app/widgets/custom_bottom_nav.dart';
import 'package:trip_share_app/widgets/glass.dart';
import 'package:trip_share_app/widgets/home_feed.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _titles = [
    'Home',
    'Chats',
    'Offer a Ride',
    'My Bookings',
    'Profile',
  ];

  int _selectedIndex = 0;
  final JoinedTourService _joinedTourService = JoinedTourService();
  final _auth = AuthService();
  late final Stream<List<Tour>> _toursStream;
  late final Stream<int> _completedTourCountStream;
  Timer? _greetingTimer;

  @override
  void initState() {
    super.initState();
    _toursStream = TourService().streamTours();
    _completedTourCountStream = AppStatsService().watchCompletedTourCount();
    _joinedTourService.addListener(_onBookingUpdate);
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) _joinedTourService.loadBookings();
    });
    _scheduleGreetingRefresh();
  }

  @override
  void dispose() {
    _joinedTourService.removeListener(_onBookingUpdate);
    _greetingTimer?.cancel();
    super.dispose();
  }

  void _onBookingUpdate() {
    if (mounted) setState(() {});
  }

  Future<void> _shareTour(Tour tour) async {
    try {
      final message = await DynamicLinkService().getTourShareMessage(tour);
      await SharePlus.instance.share(ShareParams(text: message));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to share tour: $e'),
          backgroundColor: DesignColors.error,
        ),
      );
    }
  }

  void _openTour(Tour tour) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => TourDetailScreen(tour: tour)));
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) return 'Good morning';
    if (hour >= 12 && hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  /// Rebuilds when the greeting next changes (05:00, 12:00 or 17:00).
  void _scheduleGreetingRefresh() {
    _greetingTimer?.cancel();
    final now = DateTime.now();
    final nextHour = [
      5,
      12,
      17,
    ].firstWhere((hour) => now.hour < hour, orElse: () => 24 + 5);
    final next = DateTime(now.year, now.month, now.day, nextHour);
    _greetingTimer = Timer(
      next.difference(now) + const Duration(seconds: 1),
      () {
        if (!mounted) return;
        setState(() {});
        _scheduleGreetingRefresh();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      extendBody: true,
      appBar: _selectedIndex == 0
          ? null
          : AppBar(title: Text(_titles[_selectedIndex])),
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _buildHomeContent(),
          // The home feed scrolls under the floating navigation; the other
          // tabs stop above it so their inputs and buttons stay reachable.
          for (final tab in const [
            ChatsListBody(),
            CommunityRidesBody(),
            JoinedToursBody(),
            ProfileBody(),
          ])
            SafeArea(top: false, child: tab),
        ],
      ),
      bottomNavigationBar: CustomBottomNav(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        onCenterTap: () => setState(() => _selectedIndex = 2),
      ),
    );
  }

  Widget _buildHomeContent() {
    return StreamBuilder<int>(
      stream: _completedTourCountStream,
      initialData: AppStatsService.completedTourSeed,
      builder: (context, stats) => StreamBuilder<List<Tour>>(
        stream: _toursStream,
        builder: (context, snapshot) => HomeFeed(
          tours: snapshot.data ?? const [],
          isLoading: snapshot.connectionState == ConnectionState.waiting,
          hasError: snapshot.hasError,
          completedTours: stats.data ?? AppStatsService.completedTourSeed,
          greeting: _getGreeting(),
          userName: _auth.userName,
          photoUrl: _auth.photoUrl,
          onOpenTour: _openTour,
          onShareTour: _shareTour,
          onOpenProfile: () => setState(() => _selectedIndex = 4),
        ),
      ),
    );
  }
}
