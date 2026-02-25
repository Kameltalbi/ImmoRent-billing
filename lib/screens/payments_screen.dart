import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import '../providers/payment_provider.dart';
import '../providers/tenant_provider.dart';
import '../providers/property_provider.dart';
import '../models/payment.dart';
import '../services/pdf_service.dart';

class PaymentsScreen extends StatelessWidget {
  const PaymentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final paymentProvider = context.watch<PaymentProvider>();
    final tenantProvider = context.watch<TenantProvider>();
    final propertyProvider = context.watch<PropertyProvider>();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Paiements'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'En attente'),
              Tab(text: 'En retard'),
              Tab(text: 'Payés'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _PaymentList(
              payments: paymentProvider.pendingPayments,
              tenantProvider: tenantProvider,
              propertyProvider: propertyProvider,
              emptyMessage: 'Aucun paiement en attente',
            ),
            _PaymentList(
              payments: paymentProvider.overduePayments,
              tenantProvider: tenantProvider,
              propertyProvider: propertyProvider,
              emptyMessage: 'Aucun paiement en retard',
              isOverdue: true,
            ),
            _PaymentList(
              payments: paymentProvider.paidPayments,
              tenantProvider: tenantProvider,
              propertyProvider: propertyProvider,
              emptyMessage: 'Aucun paiement enregistré',
              isPaid: true,
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _showAddPaymentDialog(context),
          icon: const Icon(Icons.add),
          label: const Text('Nouveau paiement'),
        ),
      ),
    );
  }

  void _showAddPaymentDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final amountController = TextEditingController();
    final chargesController = TextEditingController();
    DateTime dueDate = DateTime.now();
    String? selectedTenantId;

    final tenantProvider = context.read<TenantProvider>();
    
    if (tenantProvider.activeTenants.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez d\'abord ajouter un locataire actif')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Nouveau paiement'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      labelText: 'Locataire',
                      border: OutlineInputBorder(),
                    ),
                    items: tenantProvider.activeTenants.map((tenant) {
                      return DropdownMenuItem(
                        value: tenant.id,
                        child: Text(tenant.fullName),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedTenantId = value;
                        if (value != null) {
                          final tenant = tenantProvider.getTenantById(value);
                          if (tenant != null) {
                            amountController.text = tenant.monthlyRent.toString();
                            chargesController.text = (tenant.charges ?? 0).toString();
                          }
                        }
                      });
                    },
                    validator: (value) => value == null ? 'Requis' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: amountController,
                    decoration: const InputDecoration(
                      labelText: 'Montant du loyer (€)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) => value?.isEmpty ?? true ? 'Requis' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: chargesController,
                    decoration: const InputDecoration(
                      labelText: 'Charges (€)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Date d\'échéance'),
                    subtitle: Text(DateFormat('dd/MM/yyyy').format(dueDate)),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: dueDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2030),
                      );
                      if (picked != null) {
                        setState(() => dueDate = picked);
                      }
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
                  final tenant = tenantProvider.getTenantById(selectedTenantId!);
                  final payment = Payment(
                    id: const Uuid().v4(),
                    tenantId: selectedTenantId!,
                    propertyId: tenant!.propertyId,
                    dueDate: dueDate,
                    amount: double.parse(amountController.text),
                    chargesAmount: chargesController.text.isEmpty ? null : double.parse(chargesController.text),
                    status: PaymentStatus.pending,
                    createdAt: DateTime.now(),
                  );
                  context.read<PaymentProvider>().addPayment(payment);
                  Navigator.pop(context);
                }
              },
              child: const Text('Ajouter'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentList extends StatelessWidget {
  final List<Payment> payments;
  final TenantProvider tenantProvider;
  final PropertyProvider propertyProvider;
  final String emptyMessage;
  final bool isOverdue;
  final bool isPaid;

  const _PaymentList({
    required this.payments,
    required this.tenantProvider,
    required this.propertyProvider,
    required this.emptyMessage,
    this.isOverdue = false,
    this.isPaid = false,
  });

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: '€', decimalDigits: 2);

    if (payments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.payment_outlined,
              size: 64,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 16),
            Text(
              emptyMessage,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: Colors.grey.shade600,
                  ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: payments.length,
      itemBuilder: (context, index) {
        final payment = payments[index];
        final tenant = tenantProvider.getTenantById(payment.tenantId);
        final property = propertyProvider.getPropertyById(payment.propertyId);

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: isOverdue
                  ? Colors.red.shade100
                  : isPaid
                      ? Colors.green.shade100
                      : Colors.orange.shade100,
              child: Icon(
                isOverdue
                    ? Icons.warning
                    : isPaid
                        ? Icons.check
                        : Icons.schedule,
                color: isOverdue
                    ? Colors.red.shade700
                    : isPaid
                        ? Colors.green.shade700
                        : Colors.orange.shade700,
              ),
            ),
            title: Text(
              tenant?.fullName ?? 'Locataire inconnu',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text(property?.name ?? 'Bien inconnu'),
                const SizedBox(height: 2),
                Text(
                  'Échéance: ${DateFormat('dd/MM/yyyy').format(payment.dueDate)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (isOverdue)
                  Text(
                    '${payment.daysOverdue} jours de retard',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.red.shade700,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                if (isPaid && payment.paidDate != null)
                  Text(
                    'Payé le ${DateFormat('dd/MM/yyyy').format(payment.paidDate!)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.green.shade700,
                    ),
                  ),
              ],
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  currencyFormat.format(payment.totalAmount),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: isOverdue ? Colors.red : null,
                  ),
                ),
                if (!isPaid)
                  TextButton(
                    onPressed: () => _showMarkAsPaidDialog(context, payment),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 0),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text('Marquer payé', style: TextStyle(fontSize: 11)),
                  ),
              ],
            ),
            onTap: () => _showPaymentDetails(context, payment, tenant, property),
          ),
        );
      },
    );
  }

  void _showMarkAsPaidDialog(BuildContext context, Payment payment) {
    PaymentMethod selectedMethod = PaymentMethod.bankTransfer;
    final referenceController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Marquer comme payé'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<PaymentMethod>(
                value: selectedMethod,
                decoration: const InputDecoration(
                  labelText: 'Mode de paiement',
                  border: OutlineInputBorder(),
                ),
                items: PaymentMethod.values.map((method) {
                  return DropdownMenuItem(
                    value: method,
                    child: Text(_getPaymentMethodLabel(method)),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => selectedMethod = value);
                  }
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: referenceController,
                decoration: const InputDecoration(
                  labelText: 'Référence (optionnel)',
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
            FilledButton(
              onPressed: () {
                context.read<PaymentProvider>().markAsPaid(
                      payment.id,
                      selectedMethod,
                      reference: referenceController.text.isEmpty ? null : referenceController.text,
                    );
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Paiement marqué comme payé')),
                );
              },
              child: const Text('Confirmer'),
            ),
          ],
        ),
      ),
    );
  }

  void _showPaymentDetails(BuildContext context, Payment payment, tenant, property) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Détails du paiement'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _DetailRow('Locataire', tenant?.fullName ?? 'Inconnu'),
            _DetailRow('Bien', property?.name ?? 'Inconnu'),
            _DetailRow('Loyer', '${payment.amount.toStringAsFixed(2)} €'),
            if (payment.chargesAmount != null)
              _DetailRow('Charges', '${payment.chargesAmount!.toStringAsFixed(2)} €'),
            _DetailRow('Total', '${payment.totalAmount.toStringAsFixed(2)} €'),
            _DetailRow('Échéance', DateFormat('dd/MM/yyyy').format(payment.dueDate)),
            if (payment.paidDate != null)
              _DetailRow('Date de paiement', DateFormat('dd/MM/yyyy').format(payment.paidDate!)),
            if (payment.method != null)
              _DetailRow('Mode de paiement', _getPaymentMethodLabel(payment.method!)),
            if (payment.reference != null)
              _DetailRow('Référence', payment.reference!),
          ],
        ),
        actions: [
          if (payment.status == PaymentStatus.paid) ...[
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                try {
                  final pdfFile = await PdfService.generateRentReceipt(
                    payment: payment,
                    tenant: tenant!,
                    property: property!,
                  );
                  await PdfService.shareReceipt(pdfFile);
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Erreur: $e')),
                  );
                }
              },
              child: const Text('Générer quittance'),
            ),
          ],
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  String _getPaymentMethodLabel(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.bankTransfer:
        return 'Virement bancaire';
      case PaymentMethod.check:
        return 'Chèque';
      case PaymentMethod.cash:
        return 'Espèces';
      case PaymentMethod.card:
        return 'Carte bancaire';
      case PaymentMethod.other:
        return 'Autre';
    }
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
          Text(value),
        ],
      ),
    );
  }
}
