import 'dart:typed_data';
import 'package:flutter/material.dart';

class PosterSample {
  final String label;
  final String title;
  final String desc;
  final String imageUrl;
  const PosterSample(this.label, this.title, this.desc, this.imageUrl);
}

const List<PosterSample> kPosterSamples = [
  PosterSample(
    'Tech & Cloud Platform',
    'Next-Gen Enterprise Cloud & AI',
    'Accelerate digital transformation with instant scalability, high security, and intelligent automations.',
    'https://images.unsplash.com/photo-1519389950473-47ba0277781c?w=800&q=80',
  ),
  PosterSample(
    'Consumer Tech & Audio',
    'Spatial Sound Wireless Headphones',
    'Studio acoustics, active hybrid noise cancellation, and up to 40 hours battery life. 25% Off Today.',
    'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=800&q=80',
  ),
  PosterSample(
    'Fashion & Luxury Apparel',
    'Autumn / Winter Designer Collection',
    'Discover signature handcrafted garments made with sustainable fabrics. Free worldwide shipping.',
    'https://images.unsplash.com/photo-1441986300917-64674bd600d8?w=800&q=80',
  ),
  PosterSample(
    'Fintech & Wealth Banking',
    'Zero-Fee Global Investing Platform',
    'Automate smart portfolio investments across global equities, index funds, and crypto with 0% commission.',
    'https://images.unsplash.com/photo-1559526324-4b87b5e36e44?w=800&q=80',
  ),
  PosterSample(
    'Travel & Resort Getaways',
    'Private Island Luxury Villa Retreats',
    'Enjoy private beaches, infinity ocean pools, and 5-star chef dining. Book your dream getaway today.',
    'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=800&q=80',
  ),
  PosterSample(
    'Custom (Blank Form)',
    '',
    '',
    '',
  ),
];

class AdBannerLivePreviewWidget extends StatelessWidget {
  final int width;
  final int height;
  final String title;
  final String description;
  final String imageUrl;
  final Uint8List? imageBytes;
  final String ctaText;
  final double maxWidth;
  final double maxHeight;

  const AdBannerLivePreviewWidget({
    super.key,
    required this.width,
    required this.height,
    required this.title,
    required this.description,
    required this.imageUrl,
    this.imageBytes,
    this.ctaText = 'Learn More',
    this.maxWidth = 420,
    this.maxHeight = 360,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveWidth = width > 0 ? width : 300;
    final effectiveHeight = height > 0 ? height : 250;
    final isHorizontal = effectiveWidth > effectiveHeight * 2.2;
    final isVertical = effectiveHeight > effectiveWidth * 1.8;

    Widget imageWidget;
    if (imageBytes != null && imageBytes!.isNotEmpty) {
      imageWidget = Image.memory(imageBytes!, fit: BoxFit.cover);
    } else if (imageUrl.trim().isNotEmpty) {
      imageWidget = Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (ctx, err, stack) => Container(
          color: const Color(0xFF1E293B),
          child: const Center(child: Icon(Icons.broken_image, color: Colors.white54)),
        ),
      );
    } else {
      imageWidget = Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF1E3A8A), Color(0xFF2563EB)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Text(
            title.isNotEmpty ? title.substring(0, 1).toUpperCase() : 'AD',
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ),
      );
    }

    Widget bannerContent;
    if (isHorizontal) {
      bannerContent = Container(
        width: effectiveWidth.toDouble(),
        height: effectiveHeight.toDouble(),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFCBD5E1)),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                width: (effectiveHeight - 16).toDouble().clamp(40, 74),
                height: (effectiveHeight - 16).toDouble().clamp(40, 74),
                child: imageWidget,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title.isNotEmpty ? title : 'Headline goes here',
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description.isNotEmpty ? description : 'Engaging description for your ad copy...',
                    style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2563EB),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    ctaText,
                    style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 4),
                const Text('Ads by Vistara', style: TextStyle(fontSize: 9, color: Color(0xFF94A3B8))),
              ],
            ),
          ],
        ),
      );
    } else if (isVertical) {
      bannerContent = Container(
        width: effectiveWidth.toDouble(),
        height: effectiveHeight.toDouble(),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFCBD5E1)),
          borderRadius: BorderRadius.circular(8),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            Expanded(
              flex: 55,
              child: SizedBox(width: double.infinity, child: imageWidget),
            ),
            Expanded(
              flex: 45,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title.isNotEmpty ? title : 'Poster Headline',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF0F172A)),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          description.isNotEmpty ? description : 'Promotional text describing features & special discount.',
                          style: const TextStyle(fontSize: 11, color: Color(0xFF64748B), height: 1.3),
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFF2563EB),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            ctaText,
                            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text('Ads by Vistara', style: TextStyle(fontSize: 9, color: Color(0xFF94A3B8))),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    } else {
      // Rectangle / Square
      bannerContent = Container(
        width: effectiveWidth.toDouble(),
        height: effectiveHeight.toDouble(),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFCBD5E1)),
          borderRadius: BorderRadius.circular(8),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            Expanded(
              flex: 56,
              child: SizedBox(width: double.infinity, child: imageWidget),
            ),
            Expanded(
              flex: 44,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title.isNotEmpty ? title : 'Offer Headline',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A)),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          description.isNotEmpty ? description : 'Special offer description and details.',
                          style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Ads by Vistara', style: TextStyle(fontSize: 9, color: Color(0xFF94A3B8))),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2563EB),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            ctaText,
                            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      constraints: BoxConstraints(maxWidth: maxWidth, maxHeight: maxHeight),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.all(12),
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: bannerContent,
        ),
      ),
    );
  }
}
