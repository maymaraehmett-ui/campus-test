import 'package:flutter/material.dart';

import '../app.dart';

class CampusBrand extends StatelessWidget {
  const CampusBrand({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: campusLavender,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.school_rounded, color: campusPurple),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            'Campus',
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(color: campusInk, fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}
