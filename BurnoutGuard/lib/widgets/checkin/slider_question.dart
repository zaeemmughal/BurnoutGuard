// lib/widgets/checkin/slider_question.dart
import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../utils/stress_colors.dart';

class SliderQuestion extends StatelessWidget {
  final String label;
  final double min;
  final double max;
  final int divisions;
  final String leftLabel;
  final String rightLabel;
  final double value;
  final ValueChanged<double> onChanged;
  /// If true, a higher value means BETTER (e.g. sleep quality, self esteem).
  /// Color mapping is reversed so high = green, low = red.
  final bool reverseColor;

  const SliderQuestion({
    super.key,
    required this.label,
    required this.min,
    required this.max,
    required this.divisions,
    required this.leftLabel,
    required this.rightLabel,
    required this.value,
    required this.onChanged,
    this.reverseColor = false,
  });

  Color get _thumbColor {
    final fraction = (value - min) / (max - min);
    return StressColors.forSliderFraction(fraction, reverse: reverseColor);
  }

  String get _displayValue {
    if (value == value.truncateToDouble()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(1);
  }

  @override
  Widget build(BuildContext context) {
    final color = _thumbColor;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Question label
        Text(
          label,
          style: const TextStyle(
            fontFamily: 'Poppins',
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 12),

        // Slider with value pill
        Stack(
          clipBehavior: Clip.none,
          children: [
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: color,
                thumbColor: color,
                overlayColor: color.withOpacity(0.12),
                inactiveTrackColor: AppTheme.inputBorder,
                trackHeight: 4,
                thumbShape:
                    const RoundSliderThumbShape(enabledThumbRadius: 10),
                overlayShape:
                    const RoundSliderOverlayShape(overlayRadius: 20),
              ),
              child: Slider(
                value: value,
                min: min,
                max: max,
                divisions: divisions,
                onChanged: onChanged,
              ),
            ),
          ],
        ),

        // Left / right labels + current value
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              leftLabel,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11,
                color: AppTheme.textSecondary,
              ),
            ),
            // Current value pill
            Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _displayValue,
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
            Text(
              rightLabel,
              style: const TextStyle(
                fontFamily: 'Poppins',
                fontSize: 11,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
