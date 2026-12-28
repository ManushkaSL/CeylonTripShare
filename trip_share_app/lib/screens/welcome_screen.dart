import 'package:flutter/material.dart';
import 'package:trip_share_app/theme/design_system.dart';
import 'package:trip_share_app/widgets/glass.dart';

/// Full-photo first-launch screen, entered by sliding the handle across.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, required this.onEnter});

  final VoidCallback onEnter;

  @override
  Widget build(BuildContext context) {
    return GlassScaffold(
      photoHeader: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/bg.jpg',
            fit: BoxFit.cover,
            alignment: const Alignment(0.36, 0),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(gradient: DesignColors.photoScrim),
          ),
          SafeArea(
            minimum: const EdgeInsets.fromLTRB(24, 24, 24, 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Share the journey.\nSee Sri Lanka.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    height: 1.12,
                    letterSpacing: -1,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Join a tour that is already leaving, or pick your own date '
                  'and split the cost with fellow travellers.',
                  style: TextStyle(
                    color: Color(0xE6FFFFFF),
                    fontSize: 15,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 28),
                SlideToEnter(onEnter: onEnter),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Slide the handle to the end to continue. Tapping also works, so the screen
/// never depends on a drag gesture.
class SlideToEnter extends StatefulWidget {
  const SlideToEnter({super.key, required this.onEnter});

  final VoidCallback onEnter;

  @override
  State<SlideToEnter> createState() => _SlideToEnterState();
}

class _SlideToEnterState extends State<SlideToEnter>
    with SingleTickerProviderStateMixin {
  static const _handle = 54.0;
  late final AnimationController _position = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 300),
  );
  bool _entered = false;

  @override
  void dispose() {
    _position.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    if (_entered) return;
    _entered = true;
    await _position.animateTo(1, curve: Curves.easeOut);
    if (mounted) widget.onEnter();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'Enter the app',
      excludeSemantics: true,
      onTap: _finish,
      child: FrostedGlass(
        radius: BorderRadius.circular(34),
        tint: const Color(0x40FFFFFF),
        padding: const EdgeInsets.all(6),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final travel = constraints.maxWidth - _handle;
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _finish,
              onHorizontalDragUpdate: (details) {
                if (!_entered) _position.value += details.delta.dx / travel;
              },
              onHorizontalDragEnd: (_) {
                if (_entered) return;
                _position.value > 0.6
                    ? _finish()
                    : _position.animateTo(0, curve: Curves.easeOut);
              },
              child: SizedBox(
                height: _handle,
                child: AnimatedBuilder(
                  animation: _position,
                  builder: (context, _) => Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      Center(
                        child: Opacity(
                          opacity: 1 - _position.value,
                          child: const Text(
                            'Slide to Enter',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: travel * _position.value,
                        child: Container(
                          width: _handle,
                          height: _handle,
                          decoration: const BoxDecoration(
                            gradient: DesignColors.primaryGradient,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.arrow_forward_rounded,
                            color: DesignColors.onPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
