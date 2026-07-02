import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'image_source.dart';

/// Decode network images at display resolution, not full source size.
int imageCacheDimension(double logicalSize, BuildContext context) {
  if (!logicalSize.isFinite || logicalSize <= 0) return 56;
  final dpr = MediaQuery.devicePixelRatioOf(context);
  return (logicalSize * dpr).round();
}

Future<void> precacheImageSources(
  BuildContext context,
  Iterable<String> sources,
) async {
  for (final source in sources) {
    if (!context.mounted) return;
    if (isAssetImage(source)) {
      await precacheImage(AssetImage(source), context);
    } else {
      await precacheImage(CachedNetworkImageProvider(source), context);
    }
  }
}
