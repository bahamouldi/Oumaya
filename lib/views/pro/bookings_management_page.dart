import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/theme.dart';
import '../../models/reservation_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';

class BookingsManagementPage extends StatefulWidget {
  const BookingsManagementPage({super.key});

  @override
  State<BookingsManagementPage> createState() => _BookingsManagementPageState();
}

class _BookingsManagementPageState extends State<BookingsManagementPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  String _filter = 'all';

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final booking = context.watch<BookingProvider>();
    final auth = context.watch<AuthProvider>();
    final all = booking.providerReservations;
    final pending = all.where((r) => r.status == 'pending').toList();
    final confirmed = all.where((r) => r.status == 'confirmed').toList();
    final completed = all.where((r) => r.status == 'completed').toList();
    final cancelled = all.where((r) => r.status == 'cancelled').toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Réservations'),
        bottom: TabBar(
          controller: _tabCtrl,
          isScrollable: true,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          tabs: [
            Tab(text: 'Toutes (${all.length})'),
            Tab(text: 'En attente (${pending.length})'),
            Tab(text: 'Confirmées (${confirmed.length})'),
            Tab(text: 'Terminées (${completed.length})'),
          ],
        ),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          if (auth.currentUser != null) {
            booking.loadProviderReservations(auth.currentUser!.id);
          }
        },
        child: TabBarView(
          controller: _tabCtrl,
          children: [
            _List(reservations: all),
            _List(reservations: pending, showActions: true),
            _List(reservations: confirmed, showComplete: true),
            _List(reservations: completed),
          ],
        ),
      ),
    );
  }
}

class _List extends StatelessWidget {
  final List<ReservationModel> reservations;
  final bool showActions;
  final bool showComplete;

  const _List({required this.reservations, this.showActions = false, this.showComplete = false});

  @override
  Widget build(BuildContext context) {
    if (reservations.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_busy, size: 64, color: AppTheme.divider),
            SizedBox(height: 12),
            Text('Aucune réservation', style: TextStyle(color: AppTheme.textSecondary)),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: reservations.length,
      itemBuilder: (_, i) => _ProResCard(
        reservation: reservations[i],
        showActions: showActions,
        showComplete: showComplete,
      ),
    );
  }
}

class _ProResCard extends StatelessWidget {
  final ReservationModel reservation;
  final bool showActions;
  final bool showComplete;

  const _ProResCard({
    required this.reservation,
    this.showActions = false,
    this.showComplete = false,
  });

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('dd MMM yyyy', 'fr_FR');
    final statusColor = _statusColor(reservation.status);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(reservation.serviceName,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      overflow: TextOverflow.ellipsis),
                ),
                _Badge(reservation.status, statusColor),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.person_outline, size: 15, color: AppTheme.textSecondary),
                const SizedBox(width: 6),
                Text(reservation.clientName,
                    style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.calendar_today_outlined, size: 15, color: AppTheme.textSecondary),
                const SizedBox(width: 6),
                Text(
                  '${fmt.format(reservation.date)} • ${reservation.startTime} – ${reservation.endTime}',
                  style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.euro_outlined, size: 15, color: AppTheme.textSecondary),
                const SizedBox(width: 6),
                Text('${reservation.finalPrice.toStringAsFixed(2)} €',
                    style: const TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                if (reservation.couponCode != null) ...[
                  const SizedBox(width: 8),
                  const Icon(Icons.local_offer, size: 12, color: Colors.green),
                  Text(' ${reservation.couponCode}',
                      style: const TextStyle(fontSize: 11, color: Colors.green)),
                ],
              ],
            ),
            if (reservation.notes != null && reservation.notes!.isNotEmpty) ...[
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.note_outlined, size: 15, color: AppTheme.textSecondary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(reservation.notes!,
                        style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                        overflow: TextOverflow.ellipsis),
                  ),
                ],
              ),
            ],
            if (showActions || showComplete) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  if (showActions) ...[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _updateStatus(context, 'cancelled'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.error,
                          side: const BorderSide(color: AppTheme.error),
                        ),
                        child: const Text('Refuser'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _updateStatus(context, 'confirmed'),
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                        child: const Text('Confirmer'),
                      ),
                    ),
                  ],
                  if (showComplete)
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _updateStatus(context, 'completed'),
                        child: const Text('Marquer terminé'),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _updateStatus(BuildContext context, String status) async {
    final ok = await context.read<BookingProvider>().updateStatus(reservation.id, status);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(ok ? 'Statut mis à jour' : context.read<BookingProvider>().error ?? 'Erreur'),
          backgroundColor: ok ? Colors.green : AppTheme.error,
        ),
      );
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'confirmed':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'cancelled':
        return AppTheme.error;
      case 'completed':
        return AppTheme.primary;
      default:
        return AppTheme.textSecondary;
    }
  }
}

class _Badge extends StatelessWidget {
  final String status;
  final Color color;

  const _Badge(this.status, this.color);

  String get _label {
    switch (status) {
      case 'confirmed':
        return 'Confirmé';
      case 'pending':
        return 'En attente';
      case 'cancelled':
        return 'Annulé';
      case 'completed':
        return 'Terminé';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(_label,
          style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}
