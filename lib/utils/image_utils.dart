import 'package:flutter/material.dart';

ImageProvider<Object> resolveImageProvider(String? path) {
  final imagePath = (path ?? '').trim();
  if (imagePath.isEmpty) {
    return const AssetImage('assets/images/telur.jpg');
  }

  if (imagePath.startsWith('http://') || imagePath.startsWith('https://')) {
    return NetworkImage(imagePath);
  }

  return AssetImage(imagePath);
}

