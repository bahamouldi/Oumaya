import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../core/theme.dart';
import '../../core/routes.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../providers/service_provider.dart';
import '../../widgets/stat_card.dart';
import 'bookings_management_page.dart';
import 'schedule_page.dart';

class DashboardPro extends StatefulWidget {
  const DashboardPro({super.key});

  @override
  State<DashboardPro> createState() => _DashboardProState();
}

class _DashboardProState extends State<DashboardPro> {
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ServiceProvider>().load();
      final auth = context.read<AuthProvider>();
      if (auth.currentUser != null) {
        context.read<BookingProvider>().loadProviderReservations(auth.currentUser!.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final pages = [
      _OverviewTab(providerId: auth.currentUser?.id ?? ''),
      const BookingsManagementPage(),
      const SchedulePage(),
    ];

    return Scaffold(
      body: IndexedStack(index: _tabIndex, children: pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIndex,
        onTap: (i) => setState(() => _tabIndex = i),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard_outlined), activeIcon: Icon(Icons.dashboard), label: 'Tableau de bord'),
          BottomNavigationBarItem(icon: Icon(Icons.book_online_outlined), activeIcon: Icon(Icons.book_online), label: 'Réservations'),
          BottomNavigationBarItem(icon: Icon(Icons.schedule_outlined), activeIcon: Icon(Icons.schedule), label: 'Planning'),
        ],
      ),
    );
  }
}

class _OverviewTab extends StatelessWidget {
  final String providerId;
  const _OverviewTab({required this.providerId});

  @override
  Widget build(BuildContext context) {
    final booking = context.watch<BookingProvider>();
    final svc = context.watch<ServiceProvider>();
    final auth = context.watch<AuthProvider>();
    final stats = booking.getDashboardStats(providerId);

    final monthlyRevenue = (stats['monthlyRevenue'] as Map<String, double>? ?? {});
    final months = monthlyRevenue.keys.toList();
    final revenues = monthlyRevenue.values.toList();
    final maxRevenue = revenues.isEmpty ? 1.0 : revenues.reduce((a, b) => a > b ? a : b);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Bonjour, ${auth.currentUser?.name.split(' ').first ?? ''}!',
                style: const TextStyle(fontSize: 13, color: Colors.white70)),
            const Text('Espace Professionnel',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(context),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, AppRoutes.serviceForm),
        icon: const Icon(Icons.add),
        label: const Text('Nouveau service'),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          svc.load();
          booking.loadProviderReservations(providerId);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Stats grid
              GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.5,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  StatCard(
                    title: 'Aujourd\'hui',
                    value: '${stats['todayReservations']}',
                    subtitle: 'réservations',
                    icon: Icons.today,
                    color: AppTheme.primary,
                  ),
                  StatCard(
                    title: 'Ce mois',
                    value: '${stats['monthReservations']}',
                    subtitle: 'réservations',
                    icon: Icons.calendar_month,
                    color: AppTheme.secondary,
                  ),
                  StatCard(
                    title: 'Revenu mensuel',
                    value: '${(stats['monthRevenue'] as double).toStringAsFixed(0)} €',
                    subtitle: 'ce mois',
                    icon: Icons.euro,
                    color: Colors.green,
                  ),
                  StatCard(
                    title: 'En attente',
                    value: '${stats['pendingCount']}',
                    subtitle: 'à confirmer',
                    icon: Icons.pending_actions,
                    color: Colors.orange,
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Revenue chart
              const Text('Revenus mensuels',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: SizedBox(
                    height: 200,
                    child: revenues.isEmpty
                        ? const Center(child: Text('Pas encore de données'))
                        : BarChart(
                            BarChartData(
                              maxY: maxRevenue * 1.2,
                              barGroups: revenues.asMap().entries.map((e) {
                                return BarChartGroupData(
                                  x: e.key,
                                  barRods: [
                                    BarChartRodData(
                                      toY: e.value,
                                      color: AppTheme.primary,
                                      width: 20,
                                      borderRadius: const BorderRadius.vertical(
                                          top: Radius.circular(4)),
                                    ),
                                  ],
                                );
                              }).toList(),
                              titlesData: FlTitlesData(
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    getTitlesWidget: (v, _) {
                                      final i = v.toInt();
                                      if (i < 0 || i >= months.length) return const Text('');
                                      return Text(months[i].split('/')[0],
                                          style: const TextStyle(fontSize: 10));
                                    },
                                  ),
                                ),
                                leftTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    reservedSize: 40,
                                    getTitlesWidget: (v, _) => Text(
                                        '${v.toStringAsFixed(0)}€',
                                        style: const TextStyle(fontSize: 10)),
                                  ),
                                ),
                                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                              ),
                              gridData: const FlGridData(show: true),
                              borderData: FlBorderData(show: false),
                            ),
                          ),
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // My services
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Mes services',
                      style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                  TextButton(
                    onPressed: () => Navigator.pushNamed(context, AppRoutes.serviceForm),
                    child: const Text('Gérer'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ...svc.getServicesByProvider(providerId).take(3).map((s) => Card(
                    child: ListTile(
                      leading: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppTheme.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.miscellaneous_services,
                            color: AppTheme.primary, size: 20),
                      ),
                      title: Text(s.name,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text('${s.price.toStringAsFixed(0)} € • ${s.durationMinutes} min'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (s.isFeatured)
                            const Icon(Icons.star, color: Colors.amber, size: 16),
                          const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
                        ],
                      ),
                      onTap: () =>
                          Navigator.pushNamed(context, AppRoutes.serviceForm, arguments: s),
                    ),
                  )),

              const SizedBox(height: 24),

              // Quick actions
              const Text('Actions rapides',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _QuickAction(
                      icon: Icons.manage_accounts,
                      label: 'Gérer services',
                      color: AppTheme.primary,
                      onTap: () => Navigator.pushNamed(context, AppRoutes.serviceForm),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _QuickAction(
                      icon: Icons.local_offer,
                      label: 'Promotions',
                      color: AppTheme.accent,
                      onTap: () => Navigator.pushNamed(context, AppRoutes.promoManagement),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }

  void _logout(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Déconnexion'),
        content: const Text('Voulez-vous vraiment vous déconnecter ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await context.read<AuthProvider>().logout();
              if (context.mounted) {
                Navigator.pushReplacementNamed(context, AppRoutes.login);
              }
            },
            child: const Text('Déconnecter', style: TextStyle(color: AppTheme.error)),
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Icon(icon, color: color),
            const SizedBox(width: 8),
            Expanded(
              child: Text(label,
                  style: TextStyle(fontWeight: FontWeight.w600, color: color)),
            ),
          ],
        ),
      ),
    );
  }
}
