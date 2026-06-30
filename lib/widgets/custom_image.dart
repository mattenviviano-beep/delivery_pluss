import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:delivery_plus/main.dart';
class CustomImage extends StatelessWidget {
  const CustomImage({
    super.key,
    required this.image,
  });

  final String image;

  @override
  Widget build(BuildContext context) {
    final cacheKey = normalizeCacheKey(image);

    return CachedNetworkImage(

      cacheKey: cacheKey,
      imageUrl: image,
      cacheManager: customCacheManager, // أو مرّر CacheManager مخصّص
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      placeholder: (context, url) => const Center(
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
      errorWidget: (context, url, error) => const Center(
        child: Icon(Icons.error, color: Colors.red, size: 40),
      ),
    );
  }
}
String normalizeCacheKey(String url) {
  try {
    final uri = Uri.parse(url);
    return uri.replace(query: '').toString(); // يَزيل الـ query params
  } catch (e) {
    return url;
  }
}
