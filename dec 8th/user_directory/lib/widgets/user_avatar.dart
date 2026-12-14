import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class UserAvatar extends StatelessWidget {
  final String imageUrl;
  final double size;

  const UserAvatar({
    super.key,
    required this.imageUrl,
    this.size = 52,
  });

  @override
  Widget build(BuildContext context) {
    return ClipOval(
      child: CachedNetworkImage(
        imageUrl: imageUrl,
        width: size,
        height: size,
        fit: BoxFit.cover,
        placeholder: (context, url) => SizedBox(
          width: size,
          height: size,
          child: const ColoredBox(
            color: Color(0xFFEAEAEA),
            child: Icon(Icons.person, color: Colors.grey),
          ),
        ),
        errorWidget: (context, url, error) => SizedBox(
          width: size,
          height: size,
          child: const ColoredBox(
            color: Color(0xFFEAEAEA),
            child: Icon(Icons.person_off, color: Colors.grey),
          ),
        ),
      ),
    );
  }
}
