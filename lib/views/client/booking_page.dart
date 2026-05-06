import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/theme.dart';
import '../../core/routes.dart';
import '../../models/service_model.dart';
import '../../models/time_slot_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/booking_provider.dart';
import '../../widgets/booking_calendar.dart';

class BookingPage extends StatefulWidget {
  const BookingPage({super.key});

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  late ServiceModel _service;
  DateTime _focusedDay = DateTime.now().add(const Duration(days: 1));
  DateTime? _selectedDay;
  TimeSlotModel? _selectedSlot;
  final _couponCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _paymentMethod = 'cash';
  int _step = 0; // 0=date, 1=slot, 2=confirm

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _service = ModalRoute.of(context)!.settings.arguments as ServiceModel;
  }

  @override
  void dispose() {
    _couponCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _onDaySelected(DateTime day) {
    setState(() {
      _selectedDay = day;
      _focusedDay = day;
      _selectedSlot = null;
      _step = 1;
    });
    context.read<BookingProvider>().loadSlotsForDate(_service.id, day);
  }

  Future<void> _confirmBooking() async {
    final auth = context.read<AuthProvider>();
    final booking = context.read<BookingProvider>();
    if (_selectedSlot == null || auth.currentUser == null) return;

    final ok = await booking.createReservation(
      clientId: auth.currentUser!.id,
      clientName: auth.currentUser!.name,
      service: _service,
      slot: _selectedSlot!,
      paymentMethod: _paymentMethod,
      notes: _notesCtrl.text.trim().isEmpty ? null : _notesCtrl.text.trim(),
    );
    if (!mounted) return;
    if (ok) {
      _showSuccess();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(booking.error ?? 'Erreur'), backgroundColor: AppTheme.error),
      );
    }
  }

  void _showSuccess() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle, color: Colors.green, size: 60),
            ),
            const SizedBox(height: 16),
            const Text('Réservation confirmée !',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              '${_service.name}\n${DateFormat('dd MMM yyyy', 'fr_FR').format(_selectedDay!)}'
              ' à ${_selectedSlot!.startTime}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pushReplacementNamed(context, AppRoutes.clientHome);
              },
              child: const Text('Voir mes réservations'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final booking = context.watch<BookingProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Réserver'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(
            value: (_step + 1) / 3,
            backgroundColor: Colors.white30,
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
          ),
        ),
      ),
      body: Column(
        children: [
          // Step indicator
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                _StepIndicator(index: 0, currentStep: _step, label: 'Date'),
                Expanded(child: Divider(color: _step >= 1 ? AppTheme.primary : AppTheme.divider)),
                _StepIndicator(index: 1, currentStep: _step, label: 'Créneau'),
                Expanded(child: Divider(color: _step >= 2 ? AppTheme.primary : AppTheme.divider)),
                _StepIndicator(index: 2, currentStep: _step, label: 'Confirmer'),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  // Service summary
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: AppTheme.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(Icons.miscellaneous_services, color: AppTheme.primary),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(_service.name,
                                    style: const TextStyle(fontWeight: FontWeight.bold)),
                                Text(_service.providerName,
                                    style: const TextStyle(
                                        color: AppTheme.textSecondary, fontSize: 12)),
                              ],
                            ),
                          ),
                          Text('${_service.price.toStringAsFixed(0)} €',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  color: AppTheme.primary)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Step 0: Calendar
                  const Text('Choisissez une date',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 12),
                  BookingCalendar(
                    focusedDay: _focusedDay,
                    selectedDay: _selectedDay,
                    onDaySelected: _onDaySelected,
                  ),

                  // Step 1+: Time slots
                  if (_selectedDay != null) ...[
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Créneaux disponibles\n${DateFormat('EEEE d MMM', 'fr_FR').format(_selectedDay!)}',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (booking.availableSlots.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(
                          child: Text('Aucun créneau disponible ce jour',
                              style: TextStyle(color: AppTheme.textSecondary)),
                        ),
                      )
                    else
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: booking.availableSlots.map((slot) {
                          final isSelected = _selectedSlot?.id == slot.id;
                          final isAvail = slot.isAvailable;
                          return GestureDetector(
                            onTap: isAvail
                                ? () => setState(() {
                                      _selectedSlot = slot;
                                      _step = 2;
                                    })
                                : null,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              decoration: BoxDecoration(
                                color: !isAvail
                                    ? AppTheme.background
                                    : isSelected
                                        ? AppTheme.primary
                                        : Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: !isAvail
                                      ? AppTheme.divider
                                      : isSelected
                                          ? AppTheme.primary
                                          : AppTheme.divider,
                                ),
                              ),
                              child: Text(
                                slot.startTime,
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: !isAvail
                                      ? AppTheme.textSecondary
                                      : isSelected
                                          ? Colors.white
                                          : AppTheme.textPrimary,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                  ],

                  // Step 2: Confirmation details
                  if (_selectedSlot != null) ...[
                    const SizedBox(height: 24),
                    const Text('Finaliser la réservation',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 12),

                    // Coupon
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _couponCtrl,
                            textCapitalization: TextCapitalization.characters,
                            decoration: const InputDecoration(
                              labelText: 'Code promo',
                              prefixIcon: Icon(Icons.local_offer_outlined),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () {
                            if (_couponCtrl.text.isEmpty) {
                              booking.removeCoupon();
                              return;
                            }
                            final ok = booking.applyCoupon(_couponCtrl.text);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(ok
                                    ? 'Code promo appliqué !'
                                    : booking.error ?? 'Code invalide'),
                                backgroundColor: ok ? Colors.green : AppTheme.error,
                              ),
                            );
                          },
                          child: const Text('Appliquer'),
                        ),
                      ],
                    ),
                    if (booking.appliedCoupon != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Row(
                          children: [
                            const Icon(Icons.check_circle, color: Colors.green, size: 16),
                            const SizedBox(width: 6),
                            Text(
                              '-${booking.appliedCoupon!.calculateDiscount(_service.price).toStringAsFixed(2)} € appliqué',
                              style: const TextStyle(color: Colors.green, fontWeight: FontWeight.w600),
                            ),
                            const Spacer(),
                            GestureDetector(
                              onTap: () {
                                booking.removeCoupon();
                                _couponCtrl.clear();
                              },
                              child: const Icon(Icons.close, size: 16, color: AppTheme.textSecondary),
                            ),
                          ],
                        ),
                      ),

                    const SizedBox(height: 16),

                    // Payment method
                    const Text('Mode de paiement',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _PaymentOption(
                          icon: Icons.money,
                          label: 'Espèces',
                          value: 'cash',
                          selected: _paymentMethod,
                          onTap: (v) => setState(() => _paymentMethod = v),
                        ),
                        const SizedBox(width: 8),
                        _PaymentOption(
                          icon: Icons.credit_card,
                          label: 'Carte',
                          value: 'card',
                          selected: _paymentMethod,
                          onTap: (v) => setState(() => _paymentMethod = v),
                        ),
                        const SizedBox(width: 8),
                        _PaymentOption(
                          icon: Icons.phone_android,
                          label: 'Mobile',
                          value: 'mobile',
                          selected: _paymentMethod,
                          onTap: (v) => setState(() => _paymentMethod = v),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),
                    TextField(
                      controller: _notesCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Notes / informations supplémentaires',
                        prefixIcon: Icon(Icons.note_outlined),
                        alignLabelWithHint: true,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Price summary
                    Card(
                      color: AppTheme.primary.withOpacity(0.05),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            _PriceRow('Prix du service', '${_service.price.toStringAsFixed(2)} €'),
                            if (booking.appliedCoupon != null)
                              _PriceRow(
                                'Réduction (${booking.appliedCoupon!.code})',
                                '-${booking.appliedCoupon!.calculateDiscount(_service.price).toStringAsFixed(2)} €',
                                color: Colors.green,
                              ),
                            const Divider(height: 20),
                            _PriceRow(
                              'Total',
                              '${(_service.price - (booking.appliedCoupon?.calculateDiscount(_service.price) ?? 0)).toStringAsFixed(2)} €',
                              bold: true,
                              color: AppTheme.primary,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 100),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _selectedSlot == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: ElevatedButton(
                  onPressed: booking.loading ? null : _confirmBooking,
                  child: booking.loading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text('Confirmer la réservation'),
                ),
              ),
            ),
    );
  }
}

class _StepIndicator extends StatelessWidget {
  final int index;
  final int currentStep;
  final String label;

  const _StepIndicator({required this.index, required this.currentStep, required this.label});

  @override
  Widget build(BuildContext context) {
    final done = currentStep > index;
    final active = currentStep == index;
    return Column(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: done || active ? AppTheme.primary : AppTheme.background,
            shape: BoxShape.circle,
            border: Border.all(
                color: done || active ? AppTheme.primary : AppTheme.divider, width: 2),
          ),
          child: Center(
            child: done
                ? const Icon(Icons.check, size: 16, color: Colors.white)
                : Text('${index + 1}',
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: active ? Colors.white : AppTheme.textSecondary)),
          ),
        ),
        const SizedBox(height: 4),
        Text(label,
            style: TextStyle(
                fontSize: 10,
                color: done || active ? AppTheme.primary : AppTheme.textSecondary,
                fontWeight: done || active ? FontWeight.w600 : FontWeight.normal)),
      ],
    );
  }
}

class _PaymentOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String selected;
  final ValueChanged<String> onTap;

  const _PaymentOption({
    required this.icon,
    required this.label,
    required this.value,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = selected == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => onTap(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? AppTheme.primary.withOpacity(0.1) : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
                color: isSelected ? AppTheme.primary : AppTheme.divider,
                width: isSelected ? 2 : 1),
          ),
          child: Column(
            children: [
              Icon(icon, color: isSelected ? AppTheme.primary : AppTheme.textSecondary),
              const SizedBox(height: 4),
              Text(label,
                  style: TextStyle(
                      fontSize: 11,
                      color: isSelected ? AppTheme.primary : AppTheme.textSecondary,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
            ],
          ),
        ),
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  final String label;
  final String value;
  final bool bold;
  final Color? color;

  const _PriceRow(this.label, this.value, {this.bold = false, this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  fontWeight: bold ? FontWeight.bold : FontWeight.normal,
                  color: AppTheme.textSecondary)),
          Text(value,
              style: TextStyle(
                  fontWeight: bold ? FontWeight.bold : FontWeight.normal,
                  color: color ?? AppTheme.textPrimary,
                  fontSize: bold ? 16 : 14)),
        ],
      ),
    );
  }
}
