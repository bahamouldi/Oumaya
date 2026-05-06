import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme.dart';
import '../../models/service_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/service_provider.dart';

class ServiceFormPage extends StatefulWidget {
  const ServiceFormPage({super.key});

  @override
  State<ServiceFormPage> createState() => _ServiceFormPageState();
}

class _ServiceFormPageState extends State<ServiceFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _durCtrl = TextEditingController();
  final _tagsCtrl = TextEditingController();
  String _selectedCategory = 'cat1';
  bool _isFeatured = false;
  bool _isActive = true;
  ServiceModel? _editing;
  bool _showList = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is ServiceModel && _editing == null) {
      _editing = arg;
      _fillForm(arg);
      _showList = false;
    }
  }

  void _fillForm(ServiceModel s) {
    _nameCtrl.text = s.name;
    _descCtrl.text = s.description;
    _priceCtrl.text = s.price.toStringAsFixed(0);
    _durCtrl.text = s.durationMinutes.toString();
    _tagsCtrl.text = s.tags.join(', ');
    _selectedCategory = s.categoryId;
    _isFeatured = s.isFeatured;
    _isActive = s.isActive;
  }

  void _reset() {
    _editing = null;
    _nameCtrl.clear();
    _descCtrl.clear();
    _priceCtrl.clear();
    _durCtrl.clear();
    _tagsCtrl.clear();
    _selectedCategory = 'cat1';
    _isFeatured = false;
    _isActive = true;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    _durCtrl.dispose();
    _tagsCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    final svcProvider = context.read<ServiceProvider>();
    final tags = _tagsCtrl.text.trim().isEmpty
        ? <String>[]
        : _tagsCtrl.text.split(',').map((t) => t.trim()).where((t) => t.isNotEmpty).toList();

    final service = ServiceModel(
      id: _editing?.id ?? svcProvider.generateServiceId(),
      name: _nameCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      categoryId: _selectedCategory,
      price: double.parse(_priceCtrl.text.trim()),
      durationMinutes: int.parse(_durCtrl.text.trim()),
      providerId: auth.currentUser!.id,
      providerName: auth.currentUser!.name,
      imageUrl: _editing?.imageUrl,
      rating: _editing?.rating ?? 0.0,
      reviewCount: _editing?.reviewCount ?? 0,
      isFeatured: _isFeatured,
      isActive: _isActive,
      createdAt: _editing?.createdAt ?? DateTime.now(),
      tags: tags,
    );

    final ok = await svcProvider.saveService(service);
    if (!mounted) return;
    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Service sauvegardé !'),
          backgroundColor: Colors.green,
        ),
      );
      _reset();
      setState(() => _showList = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final svcProvider = context.watch<ServiceProvider>();
    final auth = context.watch<AuthProvider>();
    final myServices = svcProvider.getServicesByProvider(auth.currentUser?.id ?? '');

    return Scaffold(
      appBar: AppBar(
        title: Text(_showList ? 'Mes services' : (_editing == null ? 'Nouveau service' : 'Modifier le service')),
        actions: [
          if (_showList)
            TextButton.icon(
              onPressed: () => setState(() => _showList = false),
              icon: const Icon(Icons.add, color: Colors.white),
              label: const Text('Nouveau', style: TextStyle(color: Colors.white)),
            ),
          if (!_showList)
            TextButton(
              onPressed: () {
                _reset();
                setState(() => _showList = true);
              },
              child: const Text('Liste', style: TextStyle(color: Colors.white)),
            ),
        ],
      ),
      body: _showList ? _buildList(context, myServices) : _buildForm(context),
    );
  }

  Widget _buildList(BuildContext context, List<ServiceModel> services) {
    if (services.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.miscellaneous_services, size: 64, color: AppTheme.divider),
            const SizedBox(height: 16),
            const Text('Aucun service créé'),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => setState(() => _showList = false),
              icon: const Icon(Icons.add),
              label: const Text('Créer mon premier service'),
            ),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: services.length,
      itemBuilder: (_, i) {
        final s = services[i];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: s.isActive ? AppTheme.primary.withOpacity(0.1) : AppTheme.background,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.miscellaneous_services,
                color: s.isActive ? AppTheme.primary : AppTheme.textSecondary,
                size: 22,
              ),
            ),
            title: Text(s.name, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text('${s.price.toStringAsFixed(0)} € • ${s.durationMinutes} min'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (s.isFeatured) const Icon(Icons.star, color: Colors.amber, size: 18),
                if (!s.isActive)
                  Container(
                    margin: const EdgeInsets.only(left: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.error.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text('Inactif',
                        style: TextStyle(fontSize: 10, color: AppTheme.error)),
                  ),
                PopupMenuButton(
                  itemBuilder: (_) => [
                    const PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit, size: 18), SizedBox(width: 8), Text('Modifier')])),
                    PopupMenuItem(
                      value: 'featured',
                      child: Row(children: [
                        Icon(s.isFeatured ? Icons.star_border : Icons.star, size: 18),
                        const SizedBox(width: 8),
                        Text(s.isFeatured ? 'Retirer vedette' : 'Mettre en vedette'),
                      ]),
                    ),
                    PopupMenuItem(
                      value: 'toggle',
                      child: Row(children: [
                        Icon(s.isActive ? Icons.visibility_off : Icons.visibility, size: 18),
                        const SizedBox(width: 8),
                        Text(s.isActive ? 'Désactiver' : 'Activer'),
                      ]),
                    ),
                    const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete, size: 18, color: AppTheme.error), SizedBox(width: 8), Text('Supprimer', style: TextStyle(color: AppTheme.error))])),
                  ],
                  onSelected: (val) async {
                    if (val == 'edit') {
                      setState(() {
                        _editing = s;
                        _showList = false;
                        _fillForm(s);
                      });
                    } else if (val == 'featured') {
                      await context.read<ServiceProvider>().toggleFeatured(s);
                    } else if (val == 'toggle') {
                      await context.read<ServiceProvider>().saveService(
                          s.copyWith(isActive: !s.isActive));
                    } else if (val == 'delete') {
                      _deleteDialog(context, s);
                    }
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildForm(BuildContext context) {
    final svcProvider = context.watch<ServiceProvider>();
    final categories = svcProvider.categories;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Nom du service *',
                prefixIcon: Icon(Icons.title),
              ),
              validator: (v) => v == null || v.isEmpty ? 'Requis' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _descCtrl,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Description *',
                prefixIcon: Icon(Icons.description_outlined),
                alignLabelWithHint: true,
              ),
              validator: (v) => v == null || v.isEmpty ? 'Requis' : null,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _priceCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Prix (€) *',
                      prefixIcon: Icon(Icons.euro),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Requis';
                      if (double.tryParse(v) == null) return 'Nombre invalide';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _durCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Durée (min) *',
                      prefixIcon: Icon(Icons.timer_outlined),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Requis';
                      if (int.tryParse(v) == null) return 'Entier requis';
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              value: _selectedCategory,
              decoration: const InputDecoration(
                labelText: 'Catégorie *',
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: categories.map((c) => DropdownMenuItem(
                    value: c.id,
                    child: Row(
                      children: [
                        Icon(c.icon, size: 18, color: c.color),
                        const SizedBox(width: 8),
                        Text(c.name),
                      ],
                    ),
                  )).toList(),
              onChanged: (v) => setState(() => _selectedCategory = v ?? 'cat1'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _tagsCtrl,
              decoration: const InputDecoration(
                labelText: 'Tags (séparés par des virgules)',
                prefixIcon: Icon(Icons.label_outline),
                hintText: 'ex: coiffure, femme, styling',
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Column(
                  children: [
                    SwitchListTile(
                      title: const Text('Service actif'),
                      subtitle: const Text('Visible par les clients'),
                      value: _isActive,
                      activeColor: AppTheme.primary,
                      onChanged: (v) => setState(() => _isActive = v),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      title: const Text('Mettre en vedette'),
                      subtitle: const Text('Affiché en priorité sur l\'accueil'),
                      value: _isFeatured,
                      activeColor: Colors.amber,
                      secondary: const Icon(Icons.star, color: Colors.amber),
                      onChanged: (v) => setState(() => _isFeatured = v),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: svcProvider.loading ? null : _save,
                icon: svcProvider.loading
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.save),
                label: Text(_editing == null ? 'Créer le service' : 'Sauvegarder'),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void _deleteDialog(BuildContext context, ServiceModel s) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Supprimer le service ?'),
        content: Text('Supprimer "${s.name}" ? Cette action est irréversible.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Annuler')),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await context.read<ServiceProvider>().deleteService(s.id);
            },
            child: const Text('Supprimer', style: TextStyle(color: AppTheme.error)),
          ),
        ],
      ),
    );
  }
}
