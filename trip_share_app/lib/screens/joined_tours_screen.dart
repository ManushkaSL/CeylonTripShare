import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:trip_share_app/screens/booking_details_screen.dart';
import 'package:trip_share_app/screens/chat_screen.dart';
import 'package:trip_share_app/services/auth_service.dart';
import 'package:trip_share_app/services/dynamic_link_service.dart';
import 'package:trip_share_app/services/joined_tour_service.dart';
import 'package:trip_share_app/theme/design_system.dart';
import 'package:trip_share_app/widgets/cached_tour_image.dart';
import 'package:trip_share_app/widgets/glass.dart';

class JoinedToursScreen extends StatefulWidget {
  const JoinedToursScreen({super.key});

  @override
  State<JoinedToursScreen> createState() => _JoinedToursScreenState();
}

class _JoinedToursScreenState extends State<JoinedToursScreen> {
  @override
  void initState() {
    super.initState();
    JoinedTourService().addListener(_onUpdate);
  }

  @override
  void dispose() {
    JoinedTourService().removeListener(_onUpdate);
    super.dispose();
  }

  void _onUpdate() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      appBar: AppBar(
        title: const Text(
          'My Bookings',
          style: TextStyle(
            color: DesignColors.textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
      ),
      body: const JoinedToursBody(),
    );
  }
}

/// Body-only widget for embedding in HomeScreen nav tabs
class JoinedToursBody extends StatefulWidget {
  const JoinedToursBody({super.key});

  @override
  State<JoinedToursBody> createState() => _JoinedToursBodyState();
}

class _JoinedToursBodyState extends State<JoinedToursBody> {
  @override
  void initState() {
    super.initState();
    AuthService().addListener(_onAuthChanged);
    // Load bookings once to populate cache
    JoinedTourService().loadBookings();
  }

  @override
  void dispose() {
    AuthService().removeListener(_onAuthChanged);
    super.dispose();
  }

  void _onAuthChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final userId = AuthService().userId;
    return StreamBuilder<List<JoinedTour>>(
      key: ValueKey(userId),
      stream: userId.isEmpty
          ? Stream.value(const <JoinedTour>[])
          : JoinedTourService().streamBookings(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: DesignColors.primary),
          );
        }

        final joined = snapshot.data ?? [];

        return joined.isEmpty
            ? const GlassMessage(
                icon: Icons.luggage_rounded,
                title: 'No bookings yet',
                message:
                    'Book a tour from the home screen and it will appear here.',
              )
            : ListView.builder(
                physics: const ClampingScrollPhysics(),
                padding: const EdgeInsets.all(16),
                itemCount: joined.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: EdgeInsets.only(
                      bottom: index < joined.length - 1 ? 12 : 0,
                    ),
                    child: _JoinedTourCard(joinedTour: joined[index]),
                  );
                },
              );
      },
    );
  }
}

class _JoinedTourCard extends StatelessWidget {
  final JoinedTour joinedTour;

  const _JoinedTourCard({required this.joinedTour});

  @override
  Widget build(BuildContext context) {
    final tour = joinedTour.tour;
    final isLive = joinedTour.isLiveLocationAvailable;

    return GlassCard(
      onTap: () => _openBooking(context),
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: SizedBox(
                  width: 92,
                  height: 112,
                  child: CachedTourImage(imageUrl: tour.imageUrl),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GlassPill(
                      label: isLive ? 'Journey in progress' : 'Not started yet',
                      icon: isLive
                          ? Icons.navigation_rounded
                          : Icons.schedule_rounded,
                      color: isLive
                          ? DesignColors.success
                          : DesignColors.primary,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      tour.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 17,
                        height: 1.2,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _fact(
                      Icons.calendar_month_rounded,
                      '${_formatDate(tour.startDate)}, ${_formatTime(tour.startDate)}',
                    ),
                    _fact(
                      Icons.people_rounded,
                      '${joinedTour.persons} ${joinedTour.persons == 1 ? 'person' : 'people'} booked',
                    ),
                    _fact(
                      Icons.event_seat_rounded,
                      tour.remainingSeats > 0
                          ? '${tour.remainingSeats} seats left'
                          : 'Fully booked',
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _action(
                Icons.receipt_long_rounded,
                'View',
                () => _openBooking(context),
              ),
              const SizedBox(width: 8),
              _action(
                Icons.chat_bubble_rounded,
                'Chat',
                () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => ChatScreen(tour: tour)),
                ),
              ),
              const SizedBox(width: 8),
              _action(
                Icons.ios_share_rounded,
                'Share',
                () => _shareBooking(context),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _fact(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 15, color: DesignColors.primary),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                color: DesignColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _action(IconData icon, String label, VoidCallback onPressed) {
    return Expanded(
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 17, color: DesignColors.primary),
        label: Text(label),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 6),
        ),
      ),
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
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  void _openBooking(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BookingDetailsScreen(tour: joinedTour.tour),
      ),
    );
  }

  Future<void> _shareBooking(BuildContext context) async {
    try {
      final message = await DynamicLinkService().getTourShareMessage(
        joinedTour.tour,
      );
      await SharePlus.instance.share(
        ShareParams(
          text:
              'My booking: ${joinedTour.tour.name}\n'
              'Date: ${_formatDate(joinedTour.tour.startDate)} at '
              '${_formatTime(joinedTour.tour.startDate)}\n\n'
              '$message',
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to share booking: $e'),
          backgroundColor: DesignColors.error,
        ),
      );
    }
  }

  String _formatTime(DateTime date) {
    final h = date.hour > 12 ? date.hour - 12 : date.hour;
    final amPm = date.hour >= 12 ? 'PM' : 'AM';
    return '${h == 0 ? 12 : h}:${date.minute.toString().padLeft(2, '0')} $amPm';
  }
}
