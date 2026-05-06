import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../../core/theme.dart';
import '../../models/reservation_model.dart';
import '../../providers/booking_provider.dart';
import '../../providers/auth_provider.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final booking = context.watch<BookingProvider>();
    final upcoming = booking.clientReservations
        .where((r) => r.status == 'pending' || r.status == 'confirmed')
        .toList();
    final past = booking.clientReservations
        .where((r) => r.status == 'completed')
        .toList();
    final cancelled = booking.clientReservations
        .where((r) => r.status == 'cancelled')
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes rendez-vous'),
        bottom: TabBar(
          controller: _tabCtrl,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          tabs: [
            Tab(text: 'À venir (${upcoming.length})'),
            Tab(text: 'Passés (${past.length})'),
            Tab(text: 'Annulés (${cancelled.length})'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [
          _ReservationList(reservations: upcoming, showCancel: true),
          _ReservationList(reservations: past, showReview: true),
          _ReservationList(reservations: cancelled),
        ],
      ),
    );
  }
}

class _ReservationList extends StatelessWidget {
  final List<ReservationModel> reservations;
  final bool showCancel;
  final bool showReview;

  const _ReservationList({
    required this.reservations,
    this.showCancel = false,
    this.showReview = false,
  });

  @override
  Widget build(BuildContext context) {
    if (reservations.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.event_busy, size: 64, color: AppTheme.divider),
            const SizedBox(height: 16),
            const Text('Aucun rendez-vous', style: TextStyle(color: AppTheme.textSecondary)),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: () async {
        final auth = context.read<AuthProvider>();
        if (auth.currentUser != null) {
          context.read<BookingProvider>().loadClientReservations(auth.currentUser!.id);
        }
      },
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: reservations.length,
        itemBuilder: (_, i) => _ReservationCard(
          reservation: reservations[i],
          showCancel: showCancel,
          showReview: showReview,
        ),
      ),
    );
  }
}

class _ReservationCard extends StatelessWidget {
  final ReservationModel reservation;
  final bool showCancel;
  final bool showReview;

  const _ReservationCard({
    required this.reservation,
    this.showCancel = false,
    this.showReview = false,
  });

  @override
  Widget build(BuildContext context) {
    final statusColor = _statusColor(reservation.status);
    final fmt = DateFormat('dd MMM yyyy', 'fr_FR');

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
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      overflow: TextOverflow.ellipsis),
                ),
                _StatusBadge(status: reservation.status, color: statusColor),
              ],
            ),
            const SizedBox(height: 8),
            _InfoRow(icon: Icons.person_outline, text: reservation.providerName),
            const SizedBox(height: 4),
            _InfoRow(
              icon: Icons.calendar_today_outlined,
              text: '${fmt.format(reservation.date)} à ${reservation.startTime}',
            ),
            const SizedBox(height: 4),
            _InfoRow(
              icon: Icons.euro_outlined,
              text: reservation.discount > 0
                  ? '${reservation.finalPrice.toStringAsFixed(2)} € (économie: ${reservation.discount.toStringAsFixed(2)} €)'
                  : '${reservation.finalPrice.toStringAsFixed(2)} €',
            ),
            if (reservation.couponCode != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: _InfoRow(
                  icon: Icons.local_offer_outlined,
                  text: 'Code: ${reservation.couponCode}',
                  color: Colors.green,
                ),
              ),

            // Review section
            if (showReview && reservation.clientRating != null) ...[
              const Divider(height: 16),
              Row(
                children: [
                  RatingBarIndicator(
                    rating: reservation.clientRating!,
                    itemBuilder: (_, __) => const Icon(Icons.star, color: Colors.amber),
                    itemCount: 5,
                    itemSize: 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(reservation.clientReview ?? '',
                        style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                        overflow: TextOverflow.ellipsis),
                  ),
                ],
              ),
            ],

            // Actions
            if (showCancel || (showReview && reservation.clientRating == null)) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  if (showCancel)
                    OutlinedButton.icon(
                      onPressed: () => _cancelDialog(context),
                      icon: const Icon(Icons.cancel_outlined, size: 16),
                      label: const Text('Annuler'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.error,
                        side: const BorderSide(color: AppTheme.error),
                      ),
                    ),
                  if (showReview && reservation.clientRating == null) ...[
                    if (showCancel) const SizedBox(width: 8),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _reviewDialog(context),
                        icon: const Icon(Icons.star_outline, size: 16),
                        label: const Text('Laisser un avis'),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _cancelDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Annuler le rendez-vous ?'),
        content: Text(
            'Voulez-vous annuler votre réservation pour ${reservation.serviceName} ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Non'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              final ok = await context.read<BookingProvider>().cancelReservation(reservation.id);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(ok
                        ? 'Réservation annulée'
                        : context.read<BookingProvider>().error ?? 'Erreur'),
                    backgroundColor: ok ? Colors.green : AppTheme.error,
                  ),
                );
              }
            },
            child: const Text('Annuler le RDV', style: TextStyle(color: AppTheme.error)),
          ),
        ],
      ),
    );
  }

  void _reviewDialog(BuildContext context) {
    double rating = 5.0;
    final reviewCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Laisser un avis'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(reservation.serviceName,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              RatingBar.builder(
                initialRating: rating,
                minRating: 1,
                itemCount: 5,
                itemBuilder: (_, __) => const Icon(Icons.star, color: Colors.amber),
                onRatingUpdate: (r) => setS(() => rating = r),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: reviewCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Partagez votre expérience...',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                await context.read<BookingProvider>().addReview(
                      reservationId: reservation.id,
                      rating: rating,
                      review: reviewCtrl.text,
                    );
              },
              child: const Text('Publier'),
            ),
          ],
        ),
      ),
    );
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

class _StatusBadge extends StatelessWidget {
  final String status;
  final Color color;

  const _StatusBadge({required this.status, required this.color});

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
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(_label,
          style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color? color;

  const _InfoRow({required this.icon, required this.text, this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color ?? AppTheme.textSecondary),
        const SizedBox(width: 6),
        Expanded(
          child: Text(text,
              style: TextStyle(
                  fontSize: 13,
                  color: color ?? AppTheme.textSecondary,
                  fontWeight: color != null ? FontWeight.w600 : FontWeight.normal),
              overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}
