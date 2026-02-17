import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/settings_service.dart';
import '../services/voice_service.dart';
import '../services/tracking_service.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsService>();
    final voice = context.read<VoiceService>();
    final tracking = context.read<TrackingService>();

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0A0A),
        title: const Text('Nastavenia', style: TextStyle(color: Colors.white)),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // ── Čo oznamovať ──────────────────────────────
          _SectionHeader(title: '🔊 Čo oznamovať hlasom'),
          _SettingsCard(
            children: [
              _ToggleTile(
                title: 'Vzdialenosť',
                subtitle: 'Ubehnutá vzdialenosť v km/m',
                icon: Icons.route,
                value: settings.announceDistance,
                onChanged: settings.setAnnounceDistance,
              ),
              const Divider(color: Colors.white12, height: 1),
              _ToggleTile(
                title: 'Aktuálna rýchlosť',
                subtitle: 'Momentálna rýchlosť v km/h',
                icon: Icons.speed,
                value: settings.announceCurrentSpeed,
                onChanged: settings.setAnnounceCurrentSpeed,
              ),
              const Divider(color: Colors.white12, height: 1),
              _ToggleTile(
                title: 'Priemerná rýchlosť',
                subtitle: 'Priemer od štartu v km/h',
                icon: Icons.trending_up,
                value: settings.announceAverageSpeed,
                onChanged: settings.setAnnounceAverageSpeed,
              ),
              const Divider(color: Colors.white12, height: 1),
              _ToggleTile(
                title: 'Tempo',
                subtitle: 'min/km – pre beh a cyklistiku',
                icon: Icons.timer,
                value: settings.announcePace,
                onChanged: settings.setAnnouncePace,
              ),
              const Divider(color: Colors.white12, height: 1),
              _ToggleTile(
                title: 'Výška nad morom',
                subtitle: 'Aktuálna nadmorská výška',
                icon: Icons.terrain,
                value: settings.announceAltitude,
                onChanged: settings.setAnnounceAltitude,
              ),
              const Divider(color: Colors.white12, height: 1),
              _ToggleTile(
                title: 'Čas',
                subtitle: 'Uplynulý čas aktivity',
                icon: Icons.access_time,
                value: settings.announceTime,
                onChanged: settings.setAnnounceTime,
              ),
            ],
          ),

          const SizedBox(height: 20),

          // ── Intervaly ────────────────────────────────
          _SectionHeader(title: '⏱ Intervaly oznamovania'),
          _SettingsCard(
            children: [
              // Vzdialenostný interval
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.route, size: 20, color: Color(0xFF00C853)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Každých X kilometrov',
                                  style: TextStyle(color: Colors.white, fontSize: 15)),
                              Text(
                                settings.distanceIntervalKm == 0
                                    ? 'Vypnuté'
                                    : 'Každých ${settings.distanceIntervalKm.toStringAsFixed(1)} km',
                                style: const TextStyle(color: Colors.white54, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Slider(
                      value: settings.distanceIntervalKm,
                      min: 0.0,
                      max: 10.0,
                      divisions: 20,
                      activeColor: const Color(0xFF00C853),
                      inactiveColor: Colors.white12,
                      label: settings.distanceIntervalKm == 0
                          ? 'Off'
                          : '${settings.distanceIntervalKm.toStringAsFixed(1)} km',
                      onChanged: (v) => settings.setDistanceIntervalKm(
                          double.parse(v.toStringAsFixed(1))),
                    ),
                  ],
                ),
              ),

              const Divider(color: Colors.white12, height: 1),

              // Časový interval
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.access_time, size: 20, color: Color(0xFFFF9800)),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Každých X minút',
                                  style: TextStyle(color: Colors.white, fontSize: 15)),
                              Text(
                                settings.timeIntervalMinutes == 0
                                    ? 'Vypnuté'
                                    : 'Každých ${settings.timeIntervalMinutes} min',
                                style: const TextStyle(color: Colors.white54, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Slider(
                      value: settings.timeIntervalMinutes.toDouble(),
                      min: 0,
                      max: 30,
                      divisions: 10,
                      activeColor: const Color(0xFFFF9800),
                      inactiveColor: Colors.white12,
                      label: settings.timeIntervalMinutes == 0
                          ? 'Off'
                          : '${settings.timeIntervalMinutes} min',
                      onChanged: (v) => settings.setTimeIntervalMinutes(v.round()),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // ── Test hlasu ───────────────────────────────
          _SectionHeader(title: '🧪 Test'),
          _SettingsCard(
            children: [
              ListTile(
                leading: const Icon(Icons.volume_up, color: Color(0xFF2196F3)),
                title: const Text('Testovať hlas', style: TextStyle(color: Colors.white)),
                subtitle: const Text('Prehrá ukážkové oznámenie',
                    style: TextStyle(color: Colors.white54, fontSize: 12)),
                trailing: const Icon(Icons.play_arrow, color: Colors.white38),
                onTap: () => voice.testSpeech(),
              ),
              const Divider(color: Colors.white12, height: 1),
              ListTile(
                leading: const Icon(Icons.mic, color: Color(0xFF00C853)),
                title: const Text('Oznámiť aktuálne štatistiky',
                    style: TextStyle(color: Colors.white)),
                subtitle: const Text('Prečíta aktuálne hodnoty',
                    style: TextStyle(color: Colors.white54, fontSize: 12)),
                trailing: const Icon(Icons.play_arrow, color: Colors.white38),
                onTap: () => voice.announceNow(tracking, settings),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // ── Info ─────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1A),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.white12),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('💡 Tip', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)),
                SizedBox(height: 6),
                Text(
                  'Pre slovenský hlas je potrebný slovenský TTS engine v nastaveniach Androidu '
                  '(Nastavenia → Zjednodušenie prístupu → Text to Speech → Google TTS Engine). '
                  'Ak nie je k dispozícii, používa sa anglický hlas.',
                  style: TextStyle(color: Colors.white38, fontSize: 12, height: 1.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white54,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final List<Widget> children;
  const _SettingsCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(children: children),
    );
  }
}

class _ToggleTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool value;
  final Future<void> Function(bool) onChanged;

  const _ToggleTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      secondary: Icon(icon, size: 22, color: value ? const Color(0xFF00C853) : Colors.white38),
      title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 15)),
      subtitle: Text(subtitle, style: const TextStyle(color: Colors.white54, fontSize: 12)),
      value: value,
      activeColor: const Color(0xFF00C853),
      onChanged: (v) => onChanged(v),
    );
  }
}
