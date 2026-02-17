import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/tracking_service.dart';
import '../services/voice_service.dart';
import '../services/settings_service.dart';
import '../widgets/stat_card.dart';
import '../widgets/control_buttons.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final voice = context.read<VoiceService>();
      await voice.init();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer3<TrackingService, VoiceService, SettingsService>(
      builder: (context, tracking, voice, settings, _) {
        // Kontroluj oznámenia pri každom update
        if (tracking.state == TrackingState.tracking) {
          voice.checkAndAnnounce(tracking, settings);
        }

        return Scaffold(
          backgroundColor: const Color(0xFF0A0A0A),
          appBar: AppBar(
            backgroundColor: const Color(0xFF0A0A0A),
            elevation: 0,
            title: Row(
              children: [
                const Icon(Icons.directions_run, color: Color(0xFF00C853), size: 28),
                const SizedBox(width: 10),
                const Text(
                  'Sport Tracker',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                // Indikátor stavu
                _StatusBadge(state: tracking.state),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.settings, color: Colors.white70),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                // Čas - veľký uprostred
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1A1A),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: tracking.state == TrackingState.tracking
                            ? const Color(0xFF00C853).withOpacity(0.5)
                            : Colors.transparent,
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          tracking.elapsedTimeString,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 56,
                            fontWeight: FontWeight.w200,
                            letterSpacing: 4,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          tracking.state == TrackingState.idle
                              ? 'Pripravený'
                              : tracking.state == TrackingState.paused
                                  ? 'Pozastavené'
                                  : 'Prebieha',
                          style: TextStyle(
                            color: tracking.state == TrackingState.tracking
                                ? const Color(0xFF00C853)
                                : Colors.white38,
                            fontSize: 14,
                            letterSpacing: 2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Stats grid
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: GridView.count(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.4,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        StatCard(
                          label: 'Vzdialenosť',
                          value: _formatDistance(tracking.totalDistance),
                          unit: tracking.totalDistance >= 1000 ? 'km' : 'm',
                          icon: Icons.route,
                          color: const Color(0xFF00C853),
                        ),
                        StatCard(
                          label: 'Rýchlosť',
                          value: tracking.currentSpeedKmh.toStringAsFixed(1),
                          unit: 'km/h',
                          icon: Icons.speed,
                          color: const Color(0xFF2196F3),
                        ),
                        StatCard(
                          label: 'Priem. rýchlosť',
                          value: tracking.averageSpeedKmh.toStringAsFixed(1),
                          unit: 'km/h',
                          icon: Icons.trending_up,
                          color: const Color(0xFFFF9800),
                        ),
                        StatCard(
                          label: 'Tempo',
                          value: tracking.averagePaceString,
                          unit: 'min/km',
                          icon: Icons.timer,
                          color: const Color(0xFF9C27B0),
                        ),
                        StatCard(
                          label: 'Výška',
                          value: tracking.currentAltitude.toStringAsFixed(0),
                          unit: 'm n.m.',
                          icon: Icons.terrain,
                          color: const Color(0xFF00BCD4),
                        ),
                        StatCard(
                          label: 'Body GPS',
                          value: tracking.points.length.toString(),
                          unit: 'bodov',
                          icon: Icons.gps_fixed,
                          color: const Color(0xFFE91E63),
                        ),
                      ],
                    ),
                  ),
                ),

                // Tlačidlo okamžitého oznámenia
                if (tracking.state == TrackingState.tracking)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    child: SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => voice.announceNow(tracking, settings),
                        icon: const Icon(Icons.volume_up, size: 20),
                        label: const Text('Oznámiť teraz'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white70,
                          side: const BorderSide(color: Colors.white24),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ),

                // Ovládacie tlačidlá
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: ControlButtons(
                    state: tracking.state,
                    onStart: () {
                      voice.reset();
                      tracking.startTracking();
                    },
                    onPause: tracking.pauseTracking,
                    onResume: tracking.resumeTracking,
                    onStop: () {
                      tracking.stopTracking();
                      voice.stop();
                    },
                    onReset: () {
                      tracking.resetTracking();
                      voice.reset();
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatDistance(double meters) {
    if (meters >= 1000) {
      return (meters / 1000).toStringAsFixed(2);
    }
    return meters.toStringAsFixed(0);
  }
}

class _StatusBadge extends StatelessWidget {
  final TrackingState state;
  const _StatusBadge({required this.state});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;
    switch (state) {
      case TrackingState.tracking:
        color = const Color(0xFF00C853);
        label = '● LIVE';
        break;
      case TrackingState.paused:
        color = Colors.orange;
        label = '⏸ PAUSA';
        break;
      case TrackingState.idle:
        color = Colors.white38;
        label = '○ STOP';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
      ),
    );
  }
}
