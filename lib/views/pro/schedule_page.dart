import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/theme.dart';
import '../../models/service_model.dart';
import '../../models/time_slot_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/service_provider.dart';

class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key});

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  DateTime _weekStart = _getWeekStart(DateTime.now());
  ServiceModel? _selectedService;
  final List<String> _selectedTimes = ['09:00', '10:00', '14:00', '15:00', '16:00'];
  final List<String> _allTimes = [
    '08:00', '09:00', '10:00', '11:00', '12:00',
    '13:00', '14:00', '15:00', '16:00', '17:00', '18:00',
  ];

  static DateTime _getWeekStart(DateTime d) {
    return d.subtract(Duration(days: d.weekday - 1));
  }

  void _prevWeek() => setState(() => _weekStart = _weekStart.subtract(const Duration(days: 7)));
  void _nextWeek() => setState(() => _weekStart = _weekStart.add(const Duration(days: 7)));

  @override
  Widget build(BuildContext context) {
    final svc = context.watch<ServiceProvider>();
    final auth = context.watch<AuthProvider>();
    final myServices = svc.getServicesByProvider(auth.currentUser?.id ?? '');
    if (_selectedService == null && myServices.isNotEmpty) {
      _selectedService = myServices.first;
    }

    final weekEnd = _weekStart.add(const Duration(days: 4));
    final fmt = DateFormat('dd MMM', 'fr_FR');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Planning & Disponibilités'),
      ),
      body: Column(
        children: [
          // Week navigation
          Container(
            color: AppTheme.primary,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left, color: Colors.white),
                  onPressed: _prevWeek,
                ),
                Text(
                  '${fmt.format(_weekStart)} – ${fmt.format(weekEnd)}',
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right, color: Colors.white),
                  onPressed: _nextWeek,
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Service selector
                  const Text('Service',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 8),
                  if (myServices.isEmpty)
                    const Text('Créez d\'abord un service.',
                        style: TextStyle(color: AppTheme.textSecondary))
                  else
                    SizedBox(
                      height: 44,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: myServices.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (_, i) {
                          final s = myServices[i];
                          final selected = _selectedService?.id == s.id;
                          return GestureDetector(
                            onTap: () => setState(() => _selectedService = s),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              decoration: BoxDecoration(
                                color: selected ? AppTheme.primary : Colors.white,
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(
                                    color: selected ? AppTheme.primary : AppTheme.divider),
                              ),
                              child: Text(s.name,
                                  style: TextStyle(
                                      color: selected ? Colors.white : AppTheme.textPrimary,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13)),
                            ),
                          );
                        },
                      ),
                    ),

                  const SizedBox(height: 24),

                  // Time slot selector
                  const Text('Créneaux horaires',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  const Text('Sélectionnez les horaires à générer pour la semaine',
                      style: TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _allTimes.map((t) {
                      final selected = _selectedTimes.contains(t);
                      return GestureDetector(
                        onTap: () => setState(() {
                          if (selected) {
                            _selectedTimes.remove(t);
                          } else {
                            _selectedTimes.add(t);
                          }
                        }),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: selected ? AppTheme.primary : Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                color: selected ? AppTheme.primary : AppTheme.divider),
                          ),
                          child: Text(t,
                              style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: selected ? Colors.white : AppTheme.textPrimary)),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 24),

                  // Week preview
                  const Text('Aperçu de la semaine',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 12),
                  _WeekPreview(weekStart: _weekStart, selectedTimes: _selectedTimes),

                  const SizedBox(height: 24),

                  // Generate button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _selectedService == null || _selectedTimes.isEmpty
                          ? null
                          : () => _generate(context),
                      icon: const Icon(Icons.auto_awesome),
                      label: const Text('Générer les créneaux'),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '${_selectedTimes.length} créneaux × 5 jours = ${_selectedTimes.length * 5} créneaux',
                    style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 32),

                  // Existing slots for selected service
                  if (_selectedService != null) ...[
                    const Text('Créneaux existants (7 prochains jours)',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 12),
                    _ExistingSlots(
                      providerId: auth.currentUser?.id ?? '',
                      serviceId: _selectedService!.id,
                    ),
                  ],
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _generate(BuildContext context) async {
    if (_selectedService == null) return;
    final auth = context.read<AuthProvider>();
    await context.read<ServiceProvider>().generateWeeklySlots(
          serviceId: _selectedService!.id,
          providerId: auth.currentUser!.id,
          weekStart: _weekStart,
          times: List.from(_selectedTimes),
          durationMinutes: _selectedService!.durationMinutes,
        );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${_selectedTimes.length * 5} créneaux générés pour "${_selectedService!.name}"'),
          backgroundColor: Colors.green,
        ),
      );
      setState(() {});
    }
  }
}

class _WeekPreview extends StatelessWidget {
  final DateTime weekStart;
  final List<String> selectedTimes;

  const _WeekPreview({required this.weekStart, required this.selectedTimes});

  @override
  Widget build(BuildContext context) {
    final days = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven'];
    final fmt = DateFormat('dd/MM');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: days.asMap().entries.map((e) {
                final date = weekStart.add(Duration(days: e.key));
                return Expanded(
                  child: Column(
                    children: [
                      Text(e.value,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 12)),
                      Text(fmt.format(date),
                          style: const TextStyle(
                              color: AppTheme.textSecondary, fontSize: 10)),
                    ],
                  ),
                );
              }).toList(),
            ),
            const Divider(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(5, (i) {
                return Expanded(
                  child: Column(
                    children: selectedTimes
                        .take(4)
                        .map((t) => Container(
                              margin: const EdgeInsets.only(bottom: 4, left: 1, right: 1),
                              padding: const EdgeInsets.symmetric(vertical: 3),
                              decoration: BoxDecoration(
                                color: AppTheme.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Center(
                                child: Text(t,
                                    style: const TextStyle(
                                        fontSize: 9, color: AppTheme.primary)),
                              ),
                            ))
                        .toList(),
                  ),
                );
              }),
            ),
            if (selectedTimes.length > 4)
              Text('+ ${selectedTimes.length - 4} autres créneaux par jour',
                  style: const TextStyle(
                      fontSize: 11, color: AppTheme.textSecondary)),
          ],
        ),
      ),
    );
  }
}

class _ExistingSlots extends StatelessWidget {
  final String providerId;
  final String serviceId;

  const _ExistingSlots({required this.providerId, required this.serviceId});

  @override
  Widget build(BuildContext context) {
    final svc = context.watch<ServiceProvider>();
    final now = DateTime.now();
    final slots = svc
        .getSlotsForProvider(providerId)
        .where((s) =>
            s.serviceId == serviceId &&
            s.date.isAfter(now.subtract(const Duration(days: 1))))
        .take(20)
        .toList();

    if (slots.isEmpty) {
      return const Text('Aucun créneau existant.',
          style: TextStyle(color: AppTheme.textSecondary));
    }

    final grouped = <String, List<TimeSlotModel>>{};
    for (final s in slots) {
      final key = DateFormat('EEEE dd MMM', 'fr_FR').format(s.date);
      grouped.putIfAbsent(key, () => []).add(s);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: grouped.entries.map((e) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Text(e.key,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: e.value.map((s) {
                final isAvail = s.isAvailable;
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isAvail
                        ? Colors.green.withOpacity(0.1)
                        : AppTheme.error.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                        color: isAvail
                            ? Colors.green.withOpacity(0.3)
                            : AppTheme.error.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                          isAvail ? Icons.check_circle_outline : Icons.cancel_outlined,
                          size: 12,
                          color: isAvail ? Colors.green : AppTheme.error),
                      const SizedBox(width: 4),
                      Text(s.startTime,
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isAvail ? Colors.green : AppTheme.error)),
                    ],
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
          ],
        );
      }).toList(),
    );
  }
}
