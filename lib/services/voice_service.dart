import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'settings_service.dart';
import 'tracking_service.dart';

class VoiceService extends ChangeNotifier {
  final FlutterTts _tts = FlutterTts();
  bool _initialized = false;
  bool _isSpeaking = false;

  // Tracking last announced distance milestone
  double _lastAnnouncedKm = 0.0;

  // Timer pre pravidelné časové oznámenia
  Timer? _periodicTimer;
  int _lastAnnouncedMinute = 0;

  bool get isSpeaking => _isSpeaking;

  Future<void> init() async {
    if (_initialized) return;

    await _tts.setLanguage('sk-SK'); // Slovenčina - fallback na en-US ak nie je
    await _tts.setSpeechRate(0.45);
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);

    // Fallback na angličtinu ak SK nie je dostupná
    final languages = await _tts.getLanguages as List;
    if (!languages.any((l) => l.toString().startsWith('sk'))) {
      await _tts.setLanguage('en-US');
    }

    _tts.setStartHandler(() {
      _isSpeaking = true;
      notifyListeners();
    });
    _tts.setCompletionHandler(() {
      _isSpeaking = false;
      notifyListeners();
    });
    _tts.setErrorHandler((msg) {
      _isSpeaking = false;
      notifyListeners();
    });

    _initialized = true;
  }

  Future<void> speak(String text) async {
    if (!_initialized) await init();
    await _tts.stop();
    await _tts.speak(text);
  }

  Future<void> stop() async {
    await _tts.stop();
    _isSpeaking = false;
    notifyListeners();
  }

  /// Hlavná metóda – volaná po každej aktualizácii GPS
  void checkAndAnnounce(TrackingService tracking, SettingsService settings) {
    if (tracking.state != TrackingState.tracking) return;

    // 1. Kilometre - podľa nastaveného intervalu
    final distKm = tracking.totalDistance / 1000.0;
    final kmInterval = settings.distanceIntervalKm;
    if (kmInterval > 0) {
      final nextMilestone = (_lastAnnouncedKm + kmInterval);
      if (distKm >= nextMilestone) {
        _lastAnnouncedKm = (distKm / kmInterval).floor() * kmInterval;
        _announceStats(tracking, settings);
        return;
      }
    }

    // 2. Časový interval
    final elapsedMin = tracking.elapsedTime.inMinutes;
    final timeInterval = settings.timeIntervalMinutes;
    if (timeInterval > 0 && elapsedMin > 0 && elapsedMin > _lastAnnouncedMinute) {
      if (elapsedMin % timeInterval == 0) {
        _lastAnnouncedMinute = elapsedMin;
        _announceStats(tracking, settings);
      }
    }
  }

  void _announceStats(TrackingService tracking, SettingsService settings) {
    final parts = <String>[];

    if (settings.announceDistance) {
      final km = tracking.totalDistance / 1000.0;
      if (km < 1.0) {
        parts.add('${(km * 1000).toStringAsFixed(0)} metrov');
      } else {
        parts.add('${km.toStringAsFixed(2).replaceAll('.', ' celých ')} kilometra');
      }
    }

    if (settings.announceCurrentSpeed) {
      final speed = tracking.currentSpeedKmh;
      parts.add('Rýchlosť ${speed.toStringAsFixed(1).replaceAll('.', ' celých ')} kilometrov za hodinu');
    }

    if (settings.announceAverageSpeed) {
      final avg = tracking.averageSpeedKmh;
      parts.add('Priemerná rýchlosť ${avg.toStringAsFixed(1).replaceAll('.', ' celých ')} kilometrov za hodinu');
    }

    if (settings.announcePace) {
      parts.add('Tempo ${tracking.averagePaceString} minút na kilometer');
    }

    if (settings.announceAltitude) {
      final alt = tracking.currentAltitude;
      parts.add('Výška ${alt.toStringAsFixed(0)} metrov nad morom');
    }

    if (settings.announceTime) {
      parts.add('Čas ${tracking.elapsedTimeString}');
    }

    if (parts.isNotEmpty) {
      speak(parts.join('. '));
    }
  }

  /// Manuálna okamžitá správa
  void announceNow(TrackingService tracking, SettingsService settings) {
    _announceStats(tracking, settings);
  }

  /// Reset po zastavení
  void reset() {
    _lastAnnouncedKm = 0.0;
    _lastAnnouncedMinute = 0;
    _periodicTimer?.cancel();
  }

  Future<void> testSpeech() async {
    await speak('Test hlasového oznámenia. Bežíte päť kilometrov rýchlosťou desať celých päť kilometrov za hodinu.');
  }

  @override
  void dispose() {
    _periodicTimer?.cancel();
    _tts.stop();
    super.dispose();
  }
}
