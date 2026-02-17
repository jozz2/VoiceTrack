import 'package:flutter/material.dart';
import '../services/tracking_service.dart';

class ControlButtons extends StatelessWidget {
  final TrackingState state;
  final VoidCallback onStart;
  final VoidCallback onPause;
  final VoidCallback onResume;
  final VoidCallback onStop;
  final VoidCallback onReset;

  const ControlButtons({
    super.key,
    required this.state,
    required this.onStart,
    required this.onPause,
    required this.onResume,
    required this.onStop,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return switch (state) {
      TrackingState.idle => _buildIdleButtons(),
      TrackingState.tracking => _buildTrackingButtons(),
      TrackingState.paused => _buildPausedButtons(),
    };
  }

  Widget _buildIdleButtons() {
    return _PrimaryButton(
      label: 'Štart',
      icon: Icons.play_arrow_rounded,
      color: const Color(0xFF00C853),
      onPressed: onStart,
      large: true,
    );
  }

  Widget _buildTrackingButtons() {
    return Row(
      children: [
        Expanded(
          child: _PrimaryButton(
            label: 'Pauza',
            icon: Icons.pause_rounded,
            color: const Color(0xFFFF9800),
            onPressed: onPause,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _PrimaryButton(
            label: 'Stop',
            icon: Icons.stop_rounded,
            color: const Color(0xFFEF5350),
            onPressed: onStop,
          ),
        ),
      ],
    );
  }

  Widget _buildPausedButtons() {
    return Row(
      children: [
        Expanded(
          child: _PrimaryButton(
            label: 'Pokračovať',
            icon: Icons.play_arrow_rounded,
            color: const Color(0xFF00C853),
            onPressed: onResume,
          ),
        ),
        const SizedBox(width: 12),
        _IconButton(
          icon: Icons.restart_alt_rounded,
          color: Colors.white38,
          onPressed: onReset,
        ),
      ],
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;
  final bool large;

  const _PrimaryButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onPressed,
    this.large = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: large ? 70 : 60,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: large ? 28 : 22),
        label: Text(
          label,
          style: TextStyle(
            fontSize: large ? 18 : 15,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}

class _IconButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  const _IconButton({
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60,
      width: 60,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF2A2A2A),
          foregroundColor: color,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          padding: EdgeInsets.zero,
        ),
        child: Icon(icon, size: 26, color: color),
      ),
    );
  }
}
