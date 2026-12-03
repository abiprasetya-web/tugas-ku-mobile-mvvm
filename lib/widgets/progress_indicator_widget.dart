// progress_indicator_widget.dart — Bar progres tugas (LinearProgressIndicator
// dengan persentase + label sisa jam kerja).

import 'package:flutter/material.dart';

class ProgressIndicatorWidget extends StatelessWidget {
  final double progress; // 0.0 - 1.0
  final Color color;
  final double remainingHours;

  const ProgressIndicatorWidget({
    super.key,
    required this.progress,
    required this.color,
    required this.remainingHours,
  });

  @override
  Widget build(BuildContext context) {
    final clamped = progress.clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: clamped,
                  minHeight: 8,
                  backgroundColor:
                      Theme.of(context).colorScheme.surfaceContainerHighest,
                  color: color,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text('${(clamped * 100).round()}%',
                style: TextStyle(
                    fontSize: 12, fontWeight: FontWeight.w600, color: color)),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          'Sisa ±${remainingHours.toStringAsFixed(1)} jam kerja',
          style: TextStyle(
            fontSize: 11,
            color: Theme.of(context).colorScheme.outline,
          ),
        ),
      ],
    );
  }
}
