// Presentation layer: reusable section title that establishes consistent screen hierarchy.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Displays a heading and optional supporting text for a content section.
class SectionHeading extends StatelessWidget {
  /// Creates a section heading.
  const SectionHeading({required this.title, this.subtitle, super.key});

  /// Main heading displayed above the content.
  final String title;

  /// Optional explanation displayed under the heading.
  final String? subtitle;

  /// Builds the title and supporting text with a consistent type scale.
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(
            subtitle!,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
