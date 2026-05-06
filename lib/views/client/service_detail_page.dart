import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../../core/theme.dart';
import '../../core/routes.dart';
import '../../models/service_model.dart';

class ServiceDetailPage extends StatelessWidget {
  const ServiceDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final service = ModalRoute.of(context)!.settings.arguments as ServiceModel;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(service.name,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              background: Container(
                color: _categoryColor(service.categoryId),
                child: Icon(_categoryIcon(service.categoryId),
                    size: 80, color: Colors.white30),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(service.name,
                                style: const TextStyle(
                                    fontSize: 22, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Text('par ${service.providerName}',
                                style: const TextStyle(
                                    color: AppTheme.textSecondary, fontSize: 14)),
                          ],
                        ),
                      ),
                      if (service.isFeatured)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.accent.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppTheme.accent.withOpacity(0.3)),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.star, color: AppTheme.accent, size: 14),
                              SizedBox(width: 4),
                              Text('En vedette',
                                  style: TextStyle(color: AppTheme.accent, fontSize: 12)),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Rating
                  Row(
                    children: [
                      RatingBarIndicator(
                        rating: service.rating,
                        itemBuilder: (_, __) =>
                            const Icon(Icons.star, color: Colors.amber),
                        itemCount: 5,
                        itemSize: 20,
                      ),
                      const SizedBox(width: 8),
                      Text('${service.rating.toStringAsFixed(1)} (${service.reviewCount} avis)',
                          style: const TextStyle(color: AppTheme.textSecondary)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Info chips
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _InfoChip(icon: Icons.euro, label: '${service.price.toStringAsFixed(0)} €'),
                      _InfoChip(icon: Icons.timer_outlined, label: '${service.durationMinutes} min'),
                      ...service.tags.map((t) => _InfoChip(icon: Icons.label_outline, label: t)),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text('Description',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(service.description,
                      style: const TextStyle(
                          fontSize: 15, height: 1.5, color: AppTheme.textSecondary)),
                  const SizedBox(height: 24),
                  const Text('Prestataire',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor: AppTheme.primary,
                            child: Text(service.providerName[0].toUpperCase(),
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(service.providerName,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold, fontSize: 16)),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(Icons.star, color: Colors.amber, size: 14),
                                    Text(' ${service.rating.toStringAsFixed(1)} • ${service.reviewCount} avis',
                                        style: const TextStyle(
                                            color: AppTheme.textSecondary, fontSize: 12)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Prix', style: TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
                  Text('${service.price.toStringAsFixed(0)} €',
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold, color: AppTheme.primary)),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () =>
                      Navigator.pushNamed(context, AppRoutes.booking, arguments: service),
                  icon: const Icon(Icons.calendar_month),
                  label: const Text('Réserver'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _categoryColor(String catId) {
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
    return colors[catId] ?? AppTheme.primary;
  }

  IconData _categoryIcon(String catId) {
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
    return icons[catId] ?? Icons.miscellaneous_services;
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.divider),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppTheme.primary),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(fontSize: 13, color: AppTheme.textPrimary)),
        ],
      ),
    );
  }
}
