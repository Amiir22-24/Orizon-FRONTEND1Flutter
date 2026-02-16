// lib/features/property_details/widgets/property_gallery.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../core/models/property.dart';

class PropertyGallery extends StatefulWidget {
  final Property property;

  const PropertyGallery({super.key, required this.property});

  @override
  State<PropertyGallery> createState() => _PropertyGalleryState();
}

class _PropertyGalleryState extends State<PropertyGallery> {
  int _currentIndex = 0;
  late PageController _pageController;
  Timer? _autoScrollTimer;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _startAutoScroll();
  }

  @override
  void dispose() {
    _autoScrollTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _startAutoScroll() {
    final allPhotos = [widget.property.mainPhotoUrl, ...widget.property.photos];
    if (allPhotos.length > 1) {
      _autoScrollTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
        if (mounted) {
          final nextIndex = (_currentIndex + 1) % allPhotos.length;
          _pageController.animateToPage(
            nextIndex,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final photos = widget.property.photos;
    if (photos.isEmpty) {
      if (widget.property.mainPhotoUrl.isNotEmpty) {
        return CachedNetworkImage(
          imageUrl: widget.property.mainPhotoUrl,
          fit: BoxFit.cover,
          placeholder: (context, url) => Container(
            color: Colors.grey[300],
            child: const Center(child: CircularProgressIndicator()),
          ),
          errorWidget: (context, url, error) => Container(
            color: Colors.grey[300],
            child: const Icon(Icons.image, size: 50),
          ),
        );
      } else {
        return Container(
          color: Colors.grey[300],
          child: const Icon(Icons.image, size: 50),
        );
      }
    }

    final allPhotos = [widget.property.mainPhotoUrl, ...photos];

    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          controller: _pageController,
          onPageChanged: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          itemCount: allPhotos.length,
          itemBuilder: (context, index) {
            return CachedNetworkImage(
              imageUrl: allPhotos[index],
              fit: BoxFit.cover,
              placeholder: (context, url) => Container(
                color: Colors.grey[300],
                child: const Center(child: CircularProgressIndicator()),
              ),
              errorWidget: (context, url, error) => Container(
                color: Colors.grey[300],
                child: const Icon(Icons.image, size: 50),
              ),
            );
          },
        ),
        
        // Dots indicator
        Positioned(
          bottom: 16,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              allPhotos.length,
              (index) => Container(
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: _currentIndex == index ? 10 : 8,
                height: _currentIndex == index ? 10 : 8,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _currentIndex == index
                      ? Colors.white
                      : Colors.white.withValues(alpha: 0.5 * 255),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}



