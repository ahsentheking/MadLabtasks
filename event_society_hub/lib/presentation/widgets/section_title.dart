
import 'package:flutter/material.dart';

class SectionTitle extends StatelessWidget {
  const SectionTitle({
    super.key,
    required this.title,
    this.trailing,
  });

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 12,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: Theme.of(context)
                .textTheme.titleLarge
                ?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          if (trailing != null)
            Text(
              trailing!,
              style: const TextStyle(
                color: Colors.blue,
              ),
            ),
        ],
      ),
    );
  }
}
