import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../models/service_model.dart';
import '../core/theme.dart';

class ServiceCard extends StatelessWidget {
  final ServiceModel service;
  final VoidCallback onTap;
  final bool compact;

  const ServiceCard({
    super.key,
    required this.service,
    required this.onTap,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    if (compact) return _buildCompact(context);
    return _buildFull(context);
  }

  Widget _buildFull(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildImage(),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (service.isFeatured)
                    Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppTheme.accent.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text('★ En vedette',
                          style: TextStyle(
                              fontSize: 11, color: AppTheme.accent, fontWeight: FontWeight.w600)),
                    ),
                  Text(service.name,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textPrimary),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Text(service.providerName,
                      style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      RatingBarIndicator(
                        rating: service.rating,
                        itemBuilder: (_, __) =>
                            const Icon(Icons.star, color: Colors.amber),
                        itemCount: 5,
                        itemSize: 14,
                      ),
                      const SizedBox(width: 4),
                      Text('(${service.reviewCount})',
                          style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${service.price.toStringAsFixed(0)} €',
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primary)),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.background,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text('${service.durationMinutes} min',
                            style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompact(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: _buildImageWidget(60, 60),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(service.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.textPrimary),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    Text(service.providerName,
                        style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 14),
                        Text(' ${service.rating.toStringAsFixed(1)} • ${service.durationMinutes} min',
                            style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
                      ],
                    ),
                  ],
                ),
              ),
              Text('${service.price.toStringAsFixed(0)} €',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.primary)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImage() {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: _buildImageWidget(double.infinity, double.infinity),
    );
  }

  Widget _buildImageWidget(double width, double height) {
    return Container(
      width: width,
      height: height,
      color: _categoryColor(),
      child: Icon(_categoryIcon(), size: 40, color: Colors.white70),
    );
  }

  Color _categoryColor() {
    final colors = {
      'cat1': const Color(0xFF9C27B0),
      'cat2': const Color(0xFFFF5722),
      'cat3': const Color(0xFF2196F3),
      'cat4': const Color(0xFFE91E63),
      'cat5': const Color(0xFF4CAF50),
      'cat6': const Color(0xFF795548),
      'cat7': const Color(0xFF00BCD4),
      'cat8': const Color(0xFF8BC34A),
    };
    return colors[service.categoryId] ?? AppTheme.primary;
  }

  IconData _categoryIcon() {
    final icons = {
      'cat1': Icons.content_cut,
      'cat2': Icons.build,
      'cat3': Icons.school,
      'cat4': Icons.spa,
      'cat5': Icons.fitness_center,
      'cat6': Icons.home_repair_service,
      'cat7': Icons.health_and_safety,
      'cat8': Icons.pets,
    };
    return icons[service.categoryId] ?? Icons.miscellaneous_services;
  }
}
