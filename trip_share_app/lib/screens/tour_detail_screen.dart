import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:trip_share_app/models/tour.dart';
import 'package:trip_share_app/screens/booking_details_screen.dart';
import 'package:trip_share_app/services/auth_service.dart';
import 'package:trip_share_app/services/joined_tour_service.dart';
import 'package:trip_share_app/widgets/login_dialog.dart';
import 'package:trip_share_app/screens/booking_screen.dart';
import 'package:trip_share_app/theme/design_system.dart';
import 'package:trip_share_app/widgets/glass.dart';
import 'package:trip_share_app/services/dynamic_link_service.dart';
import 'package:trip_share_app/utils/formatters.dart';

class TourDetailScreen extends StatefulWidget {
  final Tour tour;

  const TourDetailScreen({super.key, required this.tour});

  @override
  State<TourDetailScreen> createState() => _TourDetailScreenState();
}

class _TourDetailScreenState extends State<TourDetailScreen> {
  int _currentPhoto = 0;
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    JoinedTourService().addListener(_onBookingsChanged);
    JoinedTourService().loadBookings();
  }

  @override
  void dispose() {
    JoinedTourService().removeListener(_onBookingsChanged);
    _pageController.dispose();
    super.dispose();
  }

  void _onBookingsChanged() {
    if (mounted) setState(() {});
  }

  List<String> get _allPhotos {
    if (widget.tour.photos.isEmpty) return [widget.tour.imageUrl];
    return widget.tour.photos;
  }

  void _onJoinPressed() async {
    final tour = widget.tour;
    if (!AuthService().isLoggedIn) {
      final loggedIn = await LoginDialog.show(context);
      if (!loggedIn) return;
      await JoinedTourService().loadBookings();
    }
    if (!mounted) return;

    if (JoinedTourService().isJoinedTour(tour)) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => BookingDetailsScreen(tour: tour)),
      );
      return;
    }

    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => BookingScreen(tour: tour)));
  }

  Future<void> _shareTour() async {
    try {
      final message = await DynamicLinkService().getTourShareMessage(
        widget.tour,
      );
      await SharePlus.instance.share(ShareParams(text: message));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not share this tour: $error'),
          backgroundColor: DesignColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tour = widget.tour;
    final photos = _allPhotos;

    return GlassScaffold(
      extendBody: true,
      photoHeader: true,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _buildHeader(photos)),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList.list(children: _buildSections(photos)),
              ),
              // With extendBody, this padding is the height of the action bar.
              SliverToBoxAdapter(
                child: Builder(
                  builder: (context) => SizedBox(
                    height: MediaQuery.paddingOf(context).bottom + 16,
                  ),
                ),
              ),
            ],
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GlassIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: 'Back',
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  GlassIconButton(
                    icon: Icons.ios_share_rounded,
                    tooltip: 'Share tour',
                    onPressed: _shareTour,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(14, 0, 14, 12),
        child: FrostedGlass(
          padding: const EdgeInsets.all(14),
          sigma: 24,
          child: _buildActionBar(tour),
        ),
      ),
    );
  }

  /// Swipeable photos with the title on top.
  Widget _buildHeader(List<String> photos) {
    final tour = widget.tour;
    final host = tour.isCommunityRide && tour.hostName.isNotEmpty
        ? tour.hostName
        : tour.operatorName;

    return Container(
      height: 440,
      margin: const EdgeInsets.only(bottom: 14),
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(34)),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: photos.length,
            onPageChanged: (i) => setState(() => _currentPhoto = i),
            itemBuilder: (context, index) => _photo(photos[index]),
          ),
          const IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(gradient: DesignColors.photoScrim),
            ),
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 26,
            child: IgnorePointer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      _buildStatusBadge(tour.status),
                      if (tour.category.isNotEmpty)
                        GlassPill(label: tour.category, onPhoto: true),
                      if (tour.isPrivate)
                        const GlassPill(
                          label: 'Private',
                          icon: Icons.lock_rounded,
                          onPhoto: true,
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    tour.name,
                    style: const TextStyle(
                      fontSize: 29,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                      letterSpacing: -0.7,
                      height: 1.12,
                    ),
                  ),
                  if (host.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      tour.isCommunityRide
                          ? 'Ride hosted by $host'
                          : 'Operated by $host',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xE6FFFFFF),
                      ),
                    ),
                  ],
                  if (photos.length > 1) ...[
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        for (var i = 0; i < photos.length; i++)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 260),
                            width: _currentPhoto == i ? 22 : 7,
                            height: 7,
                            margin: const EdgeInsets.only(right: 6),
                            decoration: BoxDecoration(
                              color: _currentPhoto == i
                                  ? Colors.white
                                  : const Color(0x80FFFFFF),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _photo(String url) {
    return Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => const ColoredBox(
        color: DesignColors.accent,
        child: Center(
          child: Icon(
            Icons.landscape_rounded,
            size: 48,
            color: Color(0x80FFFFFF),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildSections(List<String> photos) {
    final tour = widget.tour;
    final isIdle = tour.status == TourStatus.idle;
    final deadline = tour.lastJoiningTime;

    return [
      Row(
        children: [
          _buildInfoChip(
            Icons.calendar_month_rounded,
            'Date',
            isIdle ? 'You choose' : _formatDate(tour.startDate),
          ),
          const SizedBox(width: 10),
          _buildInfoChip(
            Icons.event_seat_rounded,
            'Seats left',
            '${tour.remainingSeats} of ${tour.totalSeats}',
          ),
        ],
      ),
      const SizedBox(height: 14),
      _section('Schedule', [
        _buildDetailRow(
          Icons.play_arrow_rounded,
          'Departs',
          tour.startLocation.isEmpty
              ? _formatTime(tour.startDate)
              : '${_formatTime(tour.startDate)} from ${tour.startLocation}',
        ),
        if (tour.endTime.isNotEmpty || tour.endLocation.isNotEmpty)
          _buildDetailRow(
            Icons.flag_rounded,
            'Arrives',
            [
              tour.endTime,
              tour.endLocation,
            ].where((part) => part.isNotEmpty).join(' at '),
          ),
        if (deadline != null)
          _buildDetailRow(
            Icons.hourglass_bottom_rounded,
            'Book by',
            '${_formatTime(deadline)} on ${_formatDate(deadline)}',
          ),
      ]),
      if (tour.isCommunityRide &&
          (tour.vehicleType.isNotEmpty ||
              tour.hasAirConditioning ||
              tour.luggageAvailable))
        _section('Vehicle', [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (tour.vehicleType.isNotEmpty)
                GlassPill(
                  label: tour.vehicleType,
                  icon: Icons.directions_car_filled_rounded,
                ),
              if (tour.hasAirConditioning)
                const GlassPill(
                  label: 'Air conditioned',
                  icon: Icons.ac_unit_rounded,
                ),
              if (tour.luggageAvailable)
                const GlassPill(
                  label: 'Luggage space',
                  icon: Icons.luggage_rounded,
                ),
            ],
          ),
        ]),
      if (tour.description.isNotEmpty)
        _section('About this tour', [
          Text(
            tour.description,
            style: const TextStyle(
              fontSize: 14.5,
              height: 1.6,
              color: DesignColors.textSecondary,
            ),
          ),
        ]),
      if (tour.route.isNotEmpty) _section('Route', [_buildRouteTimeline()]),
      if (tour.whatsIncluded.isNotEmpty)
        _section("What's included", [
          _buildCheckList(
            tour.whatsIncluded,
            Icons.check_circle_rounded,
            DesignColors.success,
          ),
        ]),
      if (tour.tourFeatures.isNotEmpty)
        _section('Highlights', [
          _buildCheckList(
            tour.tourFeatures,
            Icons.auto_awesome_rounded,
            DesignColors.primary,
          ),
        ]),
      if (photos.length > 1)
        _section('Photos', [
          SizedBox(
            height: 84,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: photos.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) => GestureDetector(
                onTap: () => _pageController.animateToPage(
                  index,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                ),
                child: Container(
                  width: 116,
                  foregroundDecoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _currentPhoto == index
                          ? DesignColors.primary
                          : DesignColors.divider,
                      width: _currentPhoto == index ? 2.5 : 1,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: _photo(photos[index]),
                  ),
                ),
              ),
            ),
          ),
        ]),
    ];
  }

  Widget _buildActionBar(Tour tour) {
    if (JoinedTourService().isJoinedTour(tour)) {
      return GlassButton(
        label: 'View or edit my booking',
        icon: Icons.edit_calendar_rounded,
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => BookingDetailsScreen(tour: tour)),
        ),
      );
    }
    if (!tour.canBook) {
      return const GlassButton(
        label: 'Fully booked',
        icon: Icons.lock_rounded,
        onPressed: null,
      );
    }
    return Row(
      children: [
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  formatRupees(tour.fullTourPrice),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
              Text(
                tour.isFixedTourPricing
                    ? 'whole tour · ${formatRupees(tour.currentPassengerPrice)} each now'
                    : 'per person',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: DesignColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        GlassButton(
          label: tour.status == TourStatus.idle ? 'Start Tour' : 'Join Tour',
          onPressed: _onJoinPressed,
        ),
      ],
    );
  }

  Widget _buildStatusBadge(TourStatus status) {
    final (String label, IconData icon) = switch (status) {
      TourStatus.fullBooked => ('Fully booked', Icons.lock_rounded),
      TourStatus.idle => ('Pick your date', Icons.edit_calendar_rounded),
      TourStatus.active => ('Open to join', Icons.bolt_rounded),
    };
    return GlassPill(label: label, icon: icon, onPhoto: true);
  }

  Widget _buildInfoChip(IconData icon, String label, String value) {
    return Expanded(
      child: GlassCard(
        radius: 22,
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            GlassIconTile(icon, size: 38),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 12,
                      color: DesignColors.textSecondary,
                    ),
                  ),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(String title, List<Widget> children) {
    return GlassCard(
      margin: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: AppTypography.subtitle.copyWith(fontSize: 17)),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: DesignColors.primary),
          const SizedBox(width: 12),
          SizedBox(
            width: 70,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                color: DesignColors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRouteTimeline() {
    final stops = widget.tour.route;
    return Column(
      children: List.generate(stops.length, (i) {
        final stop = stops[i];
        final isLast = i == stops.length - 1;
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Vertical elegant gold timeline bar
              SizedBox(
                width: 24,
                child: Column(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: i == 0 || isLast
                            ? DesignColors.primary
                            : DesignColors.surface,
                        border: Border.all(
                          color: DesignColors.primary,
                          width: 2.2,
                        ),
                        shape: BoxShape.circle,
                      ),
                    ),
                    if (!isLast)
                      Expanded(
                        child: Container(
                          width: 2.2,
                          color: DesignColors.primary.withOpacity(0.3),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // Location metadata
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          stop.location,
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: DesignColors.textPrimary,
                          ),
                        ),
                      ),
                      Text(
                        stop.time,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: DesignColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildCheckList(List<String> items, IconData icon, Color iconColor) {
    return Column(
      children: items.map((item) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 18, color: iconColor),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  item,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: DesignColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _formatTime(DateTime date) {
    final hour = date.hour > 12 ? date.hour - 12 : date.hour;
    final period = date.hour >= 12 ? 'PM' : 'AM';
    return '${hour == 0 ? 12 : hour}:${date.minute.toString().padLeft(2, '0')} $period';
  }
}
