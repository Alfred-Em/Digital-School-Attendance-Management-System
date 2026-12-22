// Presentation layer: a reusable compact card for live dashboard metrics.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Shows one key attendance metric with an icon and explanatory label.
class KpiCard extends StatelessWidget {
  /// Creates a dashboard metric card.
  const KpiCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    super.key,
  });

  /// Name of the metric, such as Present today.
  final String title;

  /// Already-derived display value for the metric.
  final String value;

  /// Icon that helps users recognize the metric quickly.
  final IconData icon;

  /// Accent color used for the icon and its soft background.
  final Color color;

  /// Builds a responsive card that can shrink safely in a grid.
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 19,
              backgroundColor: color.withValues(alpha: 0.12),
              child: Icon(icon, size: 20, color: color),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
