import 'package:flutter/material.dart';

/// Avatar mạng có trạng thái tải và fallback, tránh ô trống khi mất kết nối.
class NetworkAvatar extends StatelessWidget {
  const NetworkAvatar({
    super.key,
    required this.url,
    required this.radius,
    this.semanticLabel,
  });

  final String url;
  final double radius;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final size = radius * 2;
    return Semantics(
      image: true,
      label: semanticLabel,
      child: SizedBox.square(
        dimension: size,
        child: ClipOval(
          child: Image.network(
            url,
            width: size,
            height: size,
            fit: BoxFit.cover,
            loadingBuilder: (context, child, progress) =>
                progress == null ? child : _fallback(context),
            errorBuilder: (_, _, _) => _fallback(context),
          ),
        ),
      ),
    );
  }

  Widget _fallback(BuildContext context) {
    return ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Icon(
        Icons.person_outline,
        size: radius,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}
