// common/shared/blurred_backdrop_image.dart
import 'dart:ui';

import 'package:material_ui/material_ui.dart';

class BlurredBackdropImage extends StatelessWidget {
  const BlurredBackdropImage({
    super.key,
    required this.imageUrl,
    this.aspectRatio = 16 / 10,
    this.blurSigma = 20,
  });

  final String? imageUrl;
  final double aspectRatio;
  final double blurSigma;

  @override
  Widget build(BuildContext context) {
    final placeholder = ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
    );

    return AspectRatio(
      aspectRatio: aspectRatio,
      child: imageUrl == null
          ? placeholder
          : ClipRect(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // Lapisan belakang: blur, memenuhi seluruh area
                  ImageFiltered(
                    imageFilter: ImageFilter.blur(
                      sigmaX: blurSigma,
                      sigmaY: blurSigma,
                      tileMode: TileMode.clamp,
                    ),
                    child: Image.network(
                      imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => placeholder,
                    ),
                  ),
                  // Peredup tipis supaya gambar depan lebih menonjol
                  ColoredBox(color: Colors.black.withValues(alpha: 0.15)),
                  // Lapisan depan: tajam, utuh tanpa terpotong
                  Image.network(
                    imageUrl!,
                    fit: BoxFit.contain,
                    errorBuilder: (_, _, _) => const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
    );
  }
}
