import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/expense_provider.dart';
import '../providers/property_provider.dart';
import '../models/expense.dart';

class ExpensesScreen extends StatelessWidget {
  const ExpensesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final expenseProvider = context.watch<ExpenseProvider>();
    final propertyProvider = context.watch<PropertyProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Charges et Dépenses'),
      ),
      body: expenseProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Card(
                  margin: const EdgeInsets.all(16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _SummaryRow(
                          label: 'Total des charges',
                          value: expenseProvider.totalExpenses,
                          color: Colors.blue,
                        ),
                        const Divider(),
                        _SummaryRow(
                          label: 'Charges déductibles',
                          value: expenseProvider.totalDeductibleExpenses,
                          color: Colors.green,
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: expenseProvider.expenses.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.receipt_long_outlined,
                                size: 64,
                                color: Colors.grey.shade400,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Aucune charge enregistrée',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                      color: Colors.grey.shade600,
                                    ),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: expenseProvider.expenses.length,
                          itemBuilder: (context, index) {
                            final expense = expenseProvider.expenses[index];
                            final property = propertyProvider.getPropertyById(expense.propertyId);
                            final currencyFormat = NumberFormat.currency(symbol: '€', decimalDigits: 2);

                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: _getCategoryColor(expense.category).withOpacity(0.2),
                                  child: Icon(
                                    _getCategoryIcon(expense.category),
                                    color: _getCategoryColor(expense.category),
                                  ),
                                ),
                                title: Text(
                                  expense.description,
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 4),
                                    Text(property?.name ?? 'Bien inconnu'),
                                    const SizedBox(height: 2),
                                    Text(
                                      DateFormat('dd/MM/yyyy').format(expense.date),
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                                    const SizedBox(height: 2),
                                    Row(
                                      children: [
                                        if (expense.isDeductible)
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: Colors.green.shade100,
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              'Déductible',
                                              style: TextStyle(
                                                fontSize: 10,
                                                color: Colors.green.shade700,
                                              ),
                                            ),
                                          ),
                                        if (expense.chargeableToTenant) ...[
                                          const SizedBox(width: 4),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            decoration: BoxDecoration(
                                              color: Colors.blue.shade100,
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              'Refacturable',
                                              style: TextStyle(
                                                fontSize: 10,
                                                color: Colors.blue.shade700,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ],
                                ),
                                trailing: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      currencyFormat.format(expense.amount),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    if (expense.documentPath != null)
                                      Icon(
                                        Icons.attach_file,
                                        size: 16,
                                        color: Colors.grey.shade600,
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddExpenseDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Ajouter une charge'),
      ),
    );
  }

  Color _getCategoryColor(ExpenseCategory category) {
    switch (category) {
      case ExpenseCategory.maintenance:
        return Colors.blue;
      case ExpenseCategory.repairs:
        return Colors.orange;
      case ExpenseCategory.insurance:
        return Colors.purple;
      case ExpenseCategory.propertyTax:
        return Colors.red;
      case ExpenseCategory.utilities:
        return Colors.cyan;
      case ExpenseCategory.management:
        return Colors.teal;
      case ExpenseCategory.legal:
        return Colors.indigo;
      case ExpenseCategory.improvements:
        return Colors.green;
      case ExpenseCategory.other:
        return Colors.grey;
    }
  }

  IconData _getCategoryIcon(ExpenseCategory category) {
    switch (category) {
      case ExpenseCategory.maintenance:
        return Icons.build;
      case ExpenseCategory.repairs:
        return Icons.handyman;
      case ExpenseCategory.insurance:
        return Icons.shield;
      case ExpenseCategory.propertyTax:
        return Icons.account_balance;
      case ExpenseCategory.utilities:
        return Icons.water_drop;
      case ExpenseCategory.management:
        return Icons.business;
      case ExpenseCategory.legal:
        return Icons.gavel;
      case ExpenseCategory.improvements:
        return Icons.upgrade;
      case ExpenseCategory.other:
        return Icons.receipt;
    }
  }

  void _showAddExpenseDialog(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final descriptionController = TextEditingController();
    final amountController = TextEditingController();
    final invoiceNumberController = TextEditingController();
    final supplierController = TextEditingController();
    final notesController = TextEditingController();
    DateTime expenseDate = DateTime.now();
    String? selectedPropertyId;
    ExpenseCategory selectedCategory = ExpenseCategory.maintenance;
    bool isDeductible = true;
    bool chargeableToTenant = false;
    String? documentPath;

    final propertyProvider = context.read<PropertyProvider>();
    
    if (propertyProvider.properties.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez d\'abord ajouter un bien immobilier')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Nouvelle charge'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(
                      labelText: 'Bien',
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
                  TextFormField(
                    controller: descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) => value?.isEmpty ?? true ? 'Requis' : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<ExpenseCategory>(
                    value: selectedCategory,
                    decoration: const InputDecoration(
                      labelText: 'Catégorie',
                      border: OutlineInputBorder(),
                    ),
                    items: ExpenseCategory.values.map((category) {
                      return DropdownMenuItem(
                        value: category,
                        child: Text(_getCategoryLabel(category)),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => selectedCategory = value);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: amountController,
                    decoration: const InputDecoration(
                      labelText: 'Montant (€)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) => value?.isEmpty ?? true ? 'Requis' : null,
                  ),
                  const SizedBox(height: 12),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Date'),
                    subtitle: Text(DateFormat('dd/MM/yyyy').format(expenseDate)),
                    trailing: const Icon(Icons.calendar_today),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: expenseDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null) {
                        setState(() => expenseDate = picked);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: invoiceNumberController,
                    decoration: const InputDecoration(
                      labelText: 'Numéro de facture (optionnel)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: supplierController,
                    decoration: const InputDecoration(
                      labelText: 'Fournisseur (optionnel)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Déductible fiscalement'),
                    value: isDeductible,
                    onChanged: (value) => setState(() => isDeductible = value),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Refacturable au locataire'),
                    value: chargeableToTenant,
                    onChanged: (value) => setState(() => chargeableToTenant = value),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final ImagePicker picker = ImagePicker();
                      final XFile? image = await picker.pickImage(source: ImageSource.camera);
                      if (image != null) {
                        setState(() => documentPath = image.path);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Document scanné')),
                        );
                      }
                    },
                    icon: const Icon(Icons.camera_alt),
                    label: Text(documentPath != null ? 'Document scanné' : 'Scanner un document'),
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
                  final expense = Expense(
                    id: const Uuid().v4(),
                    propertyId: selectedPropertyId!,
                    description: descriptionController.text,
                    amount: double.parse(amountController.text),
                    category: selectedCategory,
                    date: expenseDate,
                    invoiceNumber: invoiceNumberController.text.isEmpty ? null : invoiceNumberController.text,
                    supplier: supplierController.text.isEmpty ? null : supplierController.text,
                    documentPath: documentPath,
                    isDeductible: isDeductible,
                    chargeableToTenant: chargeableToTenant,
                    createdAt: DateTime.now(),
                  );
                  context.read<ExpenseProvider>().addExpense(expense);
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

  String _getCategoryLabel(ExpenseCategory category) {
    switch (category) {
      case ExpenseCategory.maintenance:
        return 'Entretien';
      case ExpenseCategory.repairs:
        return 'Réparations';
      case ExpenseCategory.insurance:
        return 'Assurance';
      case ExpenseCategory.propertyTax:
        return 'Taxe foncière';
      case ExpenseCategory.utilities:
        return 'Charges locatives';
      case ExpenseCategory.management:
        return 'Gestion';
      case ExpenseCategory.legal:
        return 'Frais juridiques';
      case ExpenseCategory.improvements:
        return 'Améliorations';
      case ExpenseCategory.other:
        return 'Autre';
    }
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final double value;
  final Color color;

  const _SummaryRow({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: '€', decimalDigits: 2);
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Text(
            currencyFormat.format(value),
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
          ),
        ],
      ),
    );
  }
}
