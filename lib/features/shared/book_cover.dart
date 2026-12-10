import 'package:flutter/material.dart';

import '../../core/env.dart';

class BookCover extends StatelessWidget {
  final String url;
  final double width, height;
  const BookCover(this.url, {super.key, this.width = 64, this.height = 88});
  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: width,
      height: height,
      color: Theme.of(context).colorScheme.secondaryContainer,
      child: const Icon(Icons.auto_stories),
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: url.isEmpty || Env.useFakes
          ? fallback
          : Image.network(
              url,
              width: width,
              height: height,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => fallback,
            ),
    );
  }
}
