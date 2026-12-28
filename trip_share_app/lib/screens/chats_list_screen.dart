import 'package:flutter/material.dart';

import 'package:trip_share_app/services/auth_service.dart';
import 'package:trip_share_app/services/joined_tour_service.dart';
import 'package:trip_share_app/theme/design_system.dart';
import 'package:trip_share_app/widgets/cached_tour_image.dart';
import 'package:trip_share_app/widgets/glass.dart';
import 'package:trip_share_app/widgets/login_dialog.dart';
import 'package:trip_share_app/screens/chat_screen.dart';

class ChatsListScreen extends StatefulWidget {
  const ChatsListScreen({super.key});

  @override
  State<ChatsListScreen> createState() => _ChatsListScreenState();
}

class _ChatsListScreenState extends State<ChatsListScreen> {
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
          'Chats',
          style: TextStyle(
            color: DesignColors.textPrimary,
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
      ),
      body: const ChatsListBody(),
    );
  }
}

/// Body-only widget for embedding in HomeScreen nav tabs
class ChatsListBody extends StatefulWidget {
  const ChatsListBody({super.key});

  @override
  State<ChatsListBody> createState() => _ChatsListBodyState();
}

class _ChatsListBodyState extends State<ChatsListBody> {
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
    JoinedTourService().addListener(_onUpdate);
    _authService.addListener(_onUpdate);
  }

  @override
  void dispose() {
    JoinedTourService().removeListener(_onUpdate);
    _authService.removeListener(_onUpdate);
    super.dispose();
  }

  void _onUpdate() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (!_authService.isLoggedIn) {
      return GlassMessage(
        icon: Icons.lock_outline_rounded,
        title: 'Login required',
        message: 'Sign in to view your chats.',
        action: GlassButton(
          label: 'Sign In',
          onPressed: () => LoginDialog.show(context),
        ),
      );
    }

    final allChats = JoinedTourService().toursWithChats;

    // Deduplicate chats by tour ID
    final uniqueChats = <String, JoinedTour>{};
    for (final chat in allChats) {
      uniqueChats[chat.tour.id] = chat;
    }

    // Show all chats (both available and unavailable)
    final chats = uniqueChats.values.toList();

    return chats.isEmpty
        ? const GlassMessage(
            icon: Icons.forum_rounded,
            title: 'No chats yet',
            message: 'Join a tour to chat with its passengers.',
          )
        : ListView(
            physics: const ClampingScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              const Text('Your tour groups', style: AppTypography.subtitle),
              const SizedBox(height: 10),
              for (final jt in chats) _buildChatTile(context, jt),
            ],
          );
  }

  Widget _buildChatTile(BuildContext context, JoinedTour jt) {
    final tour = jt.tour;

    return GlassCard(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      radius: 22,
      onTap: () => Navigator.of(
        context,
      ).push(MaterialPageRoute(builder: (_) => ChatScreen(tour: tour))),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: SizedBox.square(
              dimension: 56,
              child: CachedTourImage(imageUrl: tour.imageUrl),
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tour.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                FutureBuilder<int>(
                  future: JoinedTourService().getPassengerCountForTour(tour.id),
                  builder: (context, snapshot) {
                    final count = snapshot.data ?? 0;
                    return Text(
                      '${_formatTourDate(tour.startDate)} · $count '
                      '${count == 1 ? 'passenger' : 'passengers'}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: DesignColors.textSecondary,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: DesignColors.textSecondary,
          ),
        ],
      ),
    );
  }

  String _formatTourDate(DateTime date) {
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
}
