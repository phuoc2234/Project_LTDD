import 'dart:convert';

import 'package:flutter/material.dart';

/// Hiển thị ảnh từ URL hoặc asset (dùng chung cho tour / tin tức).
class CoverImage extends StatelessWidget {
  final String src;
  final double? height;
  final double? width;
  final BoxFit fit;
  final String fallbackAsset;

  const CoverImage({
    super.key,
    required this.src,
    this.height,
    this.width,
    this.fit = BoxFit.cover,
    this.fallbackAsset = 'assets/images/Mask Group 4.png',
  });

  @override
  Widget build(BuildContext context) {
    final t = src.trim();
    if (t.startsWith('data:image/')) {
      try {
        final encoded = t.substring(t.indexOf(',') + 1);
        final bytes = base64Decode(encoded);
        return Image.memory(
          bytes,
          height: height,
          width: width,
          fit: fit,
          errorBuilder: (_, __, ___) => Image.asset(
            fallbackAsset,
            height: height,
            width: width,
            fit: fit,
          ),
        );
      } catch (_) {
        return Image.asset(
          fallbackAsset,
          height: height,
          width: width,
          fit: fit,
        );
      }
    }
    if (t.startsWith('http://') || t.startsWith('https://')) {
      return Image.network(
        t,
        height: height,
        width: width,
        fit: fit,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return SizedBox(
            height: height,
            width: width,
            child: const Center(child: CircularProgressIndicator()),
          );
        },
        errorBuilder: (_, __, ___) => Image.asset(
          fallbackAsset,
          height: height,
          width: width,
          fit: fit,
        ),
      );
    }
    return Image.asset(
      t.isEmpty ? fallbackAsset : t,
      height: height,
      width: width,
      fit: fit,
      errorBuilder: (_, __, ___) => Image.asset(
        fallbackAsset,
        height: height,
        width: width,
        fit: fit,
      ),
    );
  }
}
