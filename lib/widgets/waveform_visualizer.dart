import 'package:flutter/material.dart';
import '../screens/settings_screen.dart';

class WaveformVisualizer extends StatelessWidget {
  final List<double> amplitudes;
  final bool compact;
  final double height;

  const WaveformVisualizer({
    super.key,
    required this.amplitudes,
    this.compact = false,
    this.height = 40,
  });

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColorsProvider.of(context);
    return Container(
      padding: EdgeInsets.all(compact ? 8 : 12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(compact ? 8 : 12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x99000000),
            offset: Offset(0, 2),
            blurRadius: 4,
            spreadRadius: -1,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: amplitudes.map((amplitude) {
          return _WaveformBar(
            amplitude: amplitude,
            height: height,
            isHighlighted: amplitude > 0.6,
          );
        }).toList(),
      ),
    );
  }
}

class _WaveformBar extends StatelessWidget {
  final double amplitude;
  final double height;
  final bool isHighlighted;

  const _WaveformBar({
    required this.amplitude,
    required this.height,
    required this.isHighlighted,
  });

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColorsProvider.of(context);
    final Color barColor = isHighlighted
        ? colors.primary
        : colors.primary.withAlpha((amplitude * 255).toInt());

    return Expanded(
      child: Container(
        height: height * amplitude.clamp(0.1, 1.0),
        margin: const EdgeInsets.symmetric(horizontal: 1),
        decoration: BoxDecoration(
          color: barColor,
          borderRadius: BorderRadius.circular(1),
          boxShadow: isHighlighted
              ? [
                  BoxShadow(
                    color: colors.primary.withAlpha(77),
                    blurRadius: 12,
                    spreadRadius: -4,
                  ),
                ]
              : null,
        ),
      ),
    );
  }
}

class CompactWaveformVisualizer extends StatelessWidget {
  final List<double> amplitudes;

  const CompactWaveformVisualizer({super.key, required this.amplitudes});

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColorsProvider.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: amplitudes.map((amplitude) {
          return Container(
            width: 4,
            height: 24 * amplitude.clamp(0.1, 1.0),
            decoration: BoxDecoration(
              color: amplitude > 0.5
                  ? colors.primary
                  : colors.primary.withAlpha(77),
              borderRadius: BorderRadius.circular(1),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class MiniWaveformVisualizer extends StatelessWidget {
  final List<double> amplitudes;

  const MiniWaveformVisualizer({super.key, required this.amplitudes});

  @override
  Widget build(BuildContext context) {
    final colors = ThemeColorsProvider.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: amplitudes.map((amplitude) {
          return Expanded(
            child: Container(
              height: 24 * amplitude.clamp(0.1, 1.0),
              margin: const EdgeInsets.symmetric(horizontal: 1),
              decoration: BoxDecoration(
                color: colors.primary.withAlpha((amplitude * 255).toInt()),
                borderRadius: BorderRadius.circular(1),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
