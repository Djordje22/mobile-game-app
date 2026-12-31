import 'dart:async';
import 'dart:math' as math;

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

enum Sfx {
  pour1('pour1', voices: 2),
  pour2('pour2', voices: 2),
  pour3('pour3', voices: 2),
  pour4('pour4', voices: 2),
  complete('complete', voices: 2),
  win('win'),
  tap('tap', voices: 3),
  invalid('invalid', voices: 2),
  coin('coin');

  const Sfx(this.file, {this.voices = 1});

  final String file;

  /// How many copies can overlap.
  final int voices;

  /// Pour sound that matches the number of units moved.
  static Sfx pour(int units) => switch (units) {
    <= 1 => pour1,
    2 => pour2,
    3 => pour3,
    _ => pour4,
  };
}

/// Plays short effects through preloaded low-latency players.
///
/// Sound is decoration: every failure is logged and swallowed so that it can
/// never interrupt the game.
class AudioService {
  AudioService({this.enabled = true});

  bool enabled;
  final Map<Sfx, List<AudioPlayer>> _players = {};
  final Map<Sfx, int> _next = {};
  final math.Random _random = math.Random();

  Future<void> load() async {
    try {
      await AudioPlayer.global.setAudioContext(
        AudioContext(
          // Do not take audio focus, so the player's own music keeps playing.
          android: const AudioContextAndroid(
            contentType: AndroidContentType.sonification,
            usageType: AndroidUsageType.game,
            audioFocus: AndroidAudioFocus.none,
          ),
          iOS: AudioContextIOS(category: AVAudioSessionCategory.ambient),
        ),
      );
      for (final sfx in Sfx.values) {
        final players = <AudioPlayer>[];
        for (var i = 0; i < sfx.voices; i++) {
          final player = AudioPlayer();
          await player.setPlayerMode(PlayerMode.lowLatency);
          await player.setReleaseMode(ReleaseMode.stop);
          await player.setSource(AssetSource('audio/${sfx.file}.wav'));
          players.add(player);
        }
        _players[sfx] = players;
      }
    } on Object catch (error) {
      debugPrint('Audio is unavailable: $error');
    }
  }

  void play(Sfx sfx, {double volume = 1, double pitchSpread = 0}) {
    if (!enabled) return;
    final players = _players[sfx];
    if (players == null) return;
    final index = _next[sfx] ?? 0;
    _next[sfx] = (index + 1) % players.length;
    final rate = 1 + (_random.nextDouble() * 2 - 1) * pitchSpread;
    unawaited(_start(players[index], volume, rate));
  }

  Future<void> _start(AudioPlayer player, double volume, double rate) async {
    try {
      await player.stop();
      await player.setVolume(volume);
      await player.setPlaybackRate(rate);
      await player.resume();
    } on Object catch (error) {
      debugPrint('Could not play a sound: $error');
    }
  }
}
