import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// One notification, planned for the future.
class Reminder {
  const Reminder({required this.at, required this.title, required this.body});

  final DateTime at;
  final String title;
  final String body;

  Map<String, Object?> toJson() => {
    'at': at.millisecondsSinceEpoch,
    'title': title,
    'body': body,
  };
}

/// When to remind a player of the Daily Challenge.
///
/// A reminder comes in the evening, and only while that day's puzzle is
/// unsolved. A player who stays away hears from the game three evenings in a
/// row and once more a few days later. Then it stays quiet until they return.
abstract final class ReminderPlan {
  static const int hour = 19;
  static const List<int> _offsets = [0, 1, 2, 6];

  /// Times from [now] on, in the phone's time zone. [isDone] tells whether the
  /// puzzle of a moment is already solved: puzzles change at midnight UTC.
  static List<DateTime> times(
    DateTime now, {
    required bool Function(DateTime at) isDone,
  }) {
    final local = now.toLocal();
    DateTime evening(int days) =>
        DateTime(local.year, local.month, local.day + days, hour);
    var first = 0;
    while (!evening(first).isAfter(local) || isDone(evening(first))) {
      first++;
    }
    return [for (final offset in _offsets) evening(first + offset)];
  }
}

/// Shows reminders while the game is closed.
abstract interface class ReminderBackend {
  /// Replaces everything that was planned. [channel] is the name the player
  /// sees in the notification settings of the phone.
  Future<void> plan(String channel, List<Reminder> reminders);

  Future<bool> isAllowed();

  /// Asks the player if needed. Completes with whether reminders can appear.
  Future<bool> requestPermission();

  /// True once after the player opened the game from a reminder.
  Future<bool> takeTap();

  static ReminderBackend? forThisDevice() =>
      Platform.isAndroid ? const AndroidReminders() : null;
}

/// Talks to `Reminders.kt`.
class AndroidReminders implements ReminderBackend {
  const AndroidReminders();

  static const MethodChannel _channel = MethodChannel('gluggle/reminders');

  @override
  Future<void> plan(String channel, List<Reminder> reminders) =>
      _channel.invokeMethod<void>('plan', {
        'channel': channel,
        'plan': jsonEncode(reminders),
      });

  @override
  Future<bool> isAllowed() => _ask('isAllowed');

  @override
  Future<bool> requestPermission() => _ask('requestPermission');

  @override
  Future<bool> takeTap() => _ask('takeTap');

  Future<bool> _ask(String method) async {
    try {
      return await _channel.invokeMethod<bool>(method) ?? false;
    } on PlatformException catch (error) {
      debugPrint('Reminder call $method failed: $error');
      return false;
    }
  }
}
