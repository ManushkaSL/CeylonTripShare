import 'package:hive_flutter/hive_flutter.dart';

/// Remembers whether the first-launch welcome screen has been shown.
///
/// Call [init] after Hive is initialised. Without it, the screen is skipped.
class WelcomeService {
  WelcomeService._();

  static const _seenKey = 'welcomeSeen';
  static Box<bool>? _box;

  static Future<void> init() async {
    _box = await Hive.openBox<bool>('app_prefs');
  }

  static bool get shouldShow => _box != null && !(_box!.get(_seenKey) ?? false);

  static Future<void> markSeen() async => _box?.put(_seenKey, true);
}
