import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../providers/tenant_provider.dart';
import '../providers/property_provider.dart';
import '../models/tenant.dart';

class TenantsScreen extends StatelessWidget {
  const TenantsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final tenantProvider = context.watch<TenantProvider>();
    final propertyProvider = context.watch<PropertyProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Locataires'),
      ),
      body: tenantProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : tenantProvider.tenants.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.people_outline,
                        size: 64,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Aucun locataire',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: Colors.grey.shade600,
                            ),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: tenantProvider.tenants.length,
                  itemBuilder: (context, index) {
                    final tenant = tenantProvider.tenants[index];
                    final property = propertyProvider.getPropertyById(tenant.propertyId);
                    final currencyFormat = NumberFormat.currency(symbol: '€', decimalDigits: 0);

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: tenant.isActive
                              ? Theme.of(context).colorScheme.primaryContainer
                              : Colors.grey.shade300,
                          child: Text(
                            tenant.firstName[0],
                            style: TextStyle(
                              color: tenant.isActive
                                  ? Theme.of(context).colorScheme.primary
                                  : Colors.grey.shade600,
                            ),
                          ),
                        ),
                        title: Row(
                          children: [
                            Text(
                              tenant.fullName,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            if (!tenant.isActive) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade300,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'Inactif',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey.shade700,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text(property?.name ?? 'Bien inconnu'),
                            const SizedBox(height: 2),
                            Text(
                              tenant.email,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                        trailing: Text(
                          currencyFormat.format(tenant.totalMonthlyAmount),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        onTap: () {
                        },
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddTenantDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Ajouter un locataire'),
      ),
    );
  }

  void _showAddTenantDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final firstNameController = TextEditingController();
    final lastNameController = TextEditingController();
    final emailController = TextEditingController();
    final phoneController = TextEditingController();
    final rentController = TextEditingController();
    final chargesController = TextEditingController();
    final depositController = TextEditingController();
    final paymentDayController = TextEditingController(text: '1');
    DateTime leaseStartDate = DateTime.now();
    String? selectedPropertyId;

    final propertyProvider = context.read<PropertyProvider>();
    
    if (propertyProvider.properties.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez d\'abord ajouter un bien immobilier')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nouveau locataire'),
        content: SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(
                    labelText: 'Bien loué',
                    border: OutlineInputBorder(),
                  ),
                  items: propertyProvider.properties.map((property) {
                    return DropdownMenuItem(
                      value: property.id,
                      child: Text(property.name),
                    );
                  }).toList(),
                  onChanged: (value) => selectedPropertyId = value,
                  validator: (value) => value == null ? 'Requis' : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: firstNameController,
                        decoration: const InputDecoration(
                          labelText: 'Prénom',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) => value?.isEmpty ?? true ? 'Requis' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: lastNameController,
                        decoration: const InputDecoration(
                          labelText: 'Nom',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) => value?.isEmpty ?? true ? 'Requis' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) => value?.isEmpty ?? true ? 'Requis' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: phoneController,
                  decoration: const InputDecoration(
                    labelText: 'Téléphone (optionnel)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: rentController,
                        decoration: const InputDecoration(
                          labelText: 'Loyer (€)',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                        validator: (value) => value?.isEmpty ?? true ? 'Requis' : null,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: chargesController,
                        decoration: const InputDecoration(
                          labelText: 'Charges (€)',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: depositController,
                  decoration: const InputDecoration(
                    labelText: 'Dépôt de garantie (€)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: paymentDayController,
                  decoration: const InputDecoration(
                    labelText: 'Jour de paiement (1-31)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value?.isEmpty ?? true) return 'Requis';
                    final day = int.tryParse(value!);
                    if (day == null || day < 1 || day > 31) {
                      return 'Entre 1 et 31';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                final tenant = Tenant(
                  id: const Uuid().v4(),
                  propertyId: selectedPropertyId!,
                  firstName: firstNameController.text,
                  lastName: lastNameController.text,
                  email: emailController.text,
                  phone: phoneController.text.isEmpty ? null : phoneController.text,
                  monthlyRent: double.parse(rentController.text),
                  charges: chargesController.text.isEmpty ? null : double.parse(chargesController.text),
                  leaseStartDate: leaseStartDate,
                  paymentDay: int.parse(paymentDayController.text),
                  deposit: depositController.text.isEmpty ? null : double.parse(depositController.text),
                  createdAt: DateTime.now(),
                );
                context.read<TenantProvider>().addTenant(tenant);
                Navigator.pop(context);
              }
            },
            child: const Text('Ajouter'),
          ),
        ],
      ),
    );
  }
}
