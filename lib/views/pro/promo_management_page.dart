import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/theme.dart';
import '../../models/coupon_model.dart';
import '../../providers/service_provider.dart';

class PromoManagementPage extends StatefulWidget {
  const PromoManagementPage({super.key});

  @override
  State<PromoManagementPage> createState() => _PromoManagementPageState();
}

class _PromoManagementPageState extends State<PromoManagementPage> {
  bool _showForm = false;
  CouponModel? _editing;

  @override
  Widget build(BuildContext context) {
    final svcProvider = context.watch<ServiceProvider>();
    final coupons = svcProvider.getCoupons();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des promotions'),
        actions: [
          TextButton.icon(
            onPressed: () => setState(() {
              _editing = null;
              _showForm = !_showForm;
            }),
            icon: Icon(_showForm ? Icons.list : Icons.add, color: Colors.white),
            label: Text(_showForm ? 'Liste' : 'Nouveau', style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: _showForm ? _CouponForm(editing: _editing, onSaved: () => setState(() => _showForm = false)) : _CouponList(coupons: coupons, onEdit: (c) => setState(() {
        _editing = c;
        _showForm = true;
      })),
    );
  }
}

class _CouponList extends StatelessWidget {
  final List<CouponModel> coupons;
  final ValueChanged<CouponModel> onEdit;

  const _CouponList({required this.coupons, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    if (coupons.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.local_offer_off, size: 64, color: AppTheme.divider),
            SizedBox(height: 16),
            Text('Aucune promotion créée', style: TextStyle(color: AppTheme.textSecondary)),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: coupons.length,
      itemBuilder: (_, i) {
        final c = coupons[i];
        final expiry = DateFormat('dd/MM/yyyy').format(c.expiresAt);
        final isValid = c.isValid;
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
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: isValid ? AppTheme.primary : AppTheme.background,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(c.code,
                          style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                              letterSpacing: 1.5,
                              color: isValid ? Colors.white : AppTheme.textSecondary)),
                    ),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: (isValid ? Colors.green : AppTheme.error).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            isValid ? 'Actif' : 'Expiré/Inactif',
                            style: TextStyle(
                                color: isValid ? Colors.green : AppTheme.error,
                                fontSize: 12,
                                fontWeight: FontWeight.w600),
                          ),
                        ),
                        const SizedBox(width: 4),
                        PopupMenuButton(
                          itemBuilder: (_) => [
                            const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit, size: 18), SizedBox(width: 8), Text('Modifier')])),
                            PopupMenuItem(
                              value: 'toggle',
                              child: Row(children: [
                                Icon(c.isActive ? Icons.visibility_off : Icons.visibility, size: 18),
                                const SizedBox(width: 8),
                                Text(c.isActive ? 'Désactiver' : 'Activer'),
                              ]),
                            ),
                            const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete, size: 18, color: AppTheme.error), SizedBox(width: 8), Text('Supprimer', style: TextStyle(color: AppTheme.error))])),
                          ],
                          onSelected: (val) async {
                            if (val == 'edit') {
                              onEdit(c);
                            } else if (val == 'toggle') {
                              await context.read<ServiceProvider>().saveCoupon(c.copyWith(isActive: !c.isActive));
                            } else if (val == 'delete') {
                              await context.read<ServiceProvider>().deleteCoupon(c.id);
                            }
                          },
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(c.description,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 12,
                  children: [
                    _Chip('-${c.discountPercent.toStringAsFixed(0)}%', Icons.percent),
                    _Chip('Exp: $expiry', Icons.calendar_today_outlined),
                    _Chip('${c.usageCount}/${c.usageLimit} utilisations', Icons.people_outline),
                    if (c.minOrderAmount != null)
                      _Chip('Min: ${c.minOrderAmount!.toStringAsFixed(0)}€', Icons.shopping_cart_outlined),
                    if (c.maxDiscountAmount != null)
                      _Chip('Max: -${c.maxDiscountAmount!.toStringAsFixed(0)}€', Icons.money_off),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final IconData icon;

  const _Chip(this.label, this.icon);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: AppTheme.textSecondary),
        const SizedBox(width: 3),
        Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary)),
      ],
    );
  }
}

class _CouponForm extends StatefulWidget {
  final CouponModel? editing;
  final VoidCallback onSaved;

  const _CouponForm({this.editing, required this.onSaved});

  @override
  State<_CouponForm> createState() => _CouponFormState();
}

class _CouponFormState extends State<_CouponForm> {
  final _formKey = GlobalKey<FormState>();
  final _codeCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _discountCtrl = TextEditingController();
  final _maxCtrl = TextEditingController();
  final _minCtrl = TextEditingController();
  final _limitCtrl = TextEditingController();
  DateTime _expiresAt = DateTime.now().add(const Duration(days: 30));

  @override
  void initState() {
    super.initState();
    if (widget.editing != null) {
      final c = widget.editing!;
      _codeCtrl.text = c.code;
      _descCtrl.text = c.description;
      _discountCtrl.text = c.discountPercent.toStringAsFixed(0);
      _maxCtrl.text = c.maxDiscountAmount?.toStringAsFixed(0) ?? '';
      _minCtrl.text = c.minOrderAmount?.toStringAsFixed(0) ?? '';
      _limitCtrl.text = c.usageLimit.toString();
      _expiresAt = c.expiresAt;
    } else {
      _limitCtrl.text = '100';
    }
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    _descCtrl.dispose();
    _discountCtrl.dispose();
    _maxCtrl.dispose();
    _minCtrl.dispose();
    _limitCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final svcProvider = context.read<ServiceProvider>();
    final coupon = CouponModel(
      id: widget.editing?.id ?? svcProvider.generateCouponId(),
      code: _codeCtrl.text.trim().toUpperCase(),
      description: _descCtrl.text.trim(),
      discountPercent: double.parse(_discountCtrl.text.trim()),
      maxDiscountAmount: _maxCtrl.text.trim().isEmpty ? null : double.tryParse(_maxCtrl.text.trim()),
      minOrderAmount: _minCtrl.text.trim().isEmpty ? null : double.tryParse(_minCtrl.text.trim()),
      expiresAt: _expiresAt,
      usageLimit: int.tryParse(_limitCtrl.text.trim()) ?? 100,
      usageCount: widget.editing?.usageCount ?? 0,
    );
    final ok = await svcProvider.saveCoupon(coupon);
    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Promotion sauvegardée!'), backgroundColor: Colors.green));
      widget.onSaved();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _codeCtrl,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                  labelText: 'Code promo *', prefixIcon: Icon(Icons.local_offer_outlined)),
              validator: (v) => v == null || v.isEmpty ? 'Requis' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _descCtrl,
              decoration: const InputDecoration(
                  labelText: 'Description *', prefixIcon: Icon(Icons.description_outlined)),
              validator: (v) => v == null || v.isEmpty ? 'Requis' : null,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _discountCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: 'Réduction (%) *', prefixIcon: Icon(Icons.percent)),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Requis';
                      final d = double.tryParse(v);
                      if (d == null || d <= 0 || d > 100) return '1-100%';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _limitCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: 'Limite d\'usage', prefixIcon: Icon(Icons.people_outline)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _minCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: 'Montant min (€)', prefixIcon: Icon(Icons.euro)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _maxCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: 'Réduction max (€)', prefixIcon: Icon(Icons.money_off)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Card(
              child: ListTile(
                leading: const Icon(Icons.calendar_today_outlined, color: AppTheme.primary),
                title: const Text('Date d\'expiration'),
                subtitle: Text(DateFormat('dd/MM/yyyy').format(_expiresAt)),
                trailing: const Icon(Icons.chevron_right, color: AppTheme.textSecondary),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _expiresAt,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                  );
                  if (picked != null) setState(() => _expiresAt = picked);
                },
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save),
                label: Text(widget.editing == null ? 'Créer la promotion' : 'Sauvegarder'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
