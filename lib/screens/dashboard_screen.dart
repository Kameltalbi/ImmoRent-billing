import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/property_provider.dart';
import '../providers/tenant_provider.dart';
import '../providers/payment_provider.dart';
import '../providers/expense_provider.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final propertyProvider = context.watch<PropertyProvider>();
    final tenantProvider = context.watch<TenantProvider>();
    final paymentProvider = context.watch<PaymentProvider>();
    final expenseProvider = context.watch<ExpenseProvider>();

    final currencyFormat = NumberFormat.currency(symbol: '€', decimalDigits: 0);

    return Scaffold(
      appBar: AppBar(
        title: const Text('ImmoRent'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () async {
              await Future.wait([
                propertyProvider.loadProperties(),
                tenantProvider.loadTenants(),
                paymentProvider.loadPayments(),
                expenseProvider.loadExpenses(),
              ]);
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            propertyProvider.loadProperties(),
            tenantProvider.loadTenants(),
            paymentProvider.loadPayments(),
            expenseProvider.loadExpenses(),
          ]);
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Vue d\'ensemble',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),
              
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 1.5,
                children: [
                  _StatCard(
                    title: 'Biens',
                    value: '${propertyProvider.properties.length}',
                    icon: Icons.home,
                    color: Colors.blue,
                  ),
                  _StatCard(
                    title: 'Locataires actifs',
                    value: '${tenantProvider.activeTenants.length}',
                    icon: Icons.people,
                    color: Colors.green,
                  ),
                  _StatCard(
                    title: 'En retard',
                    value: '${paymentProvider.overduePayments.length}',
                    icon: Icons.warning,
                    color: Colors.red,
                  ),
                  _StatCard(
                    title: 'En attente',
                    value: '${paymentProvider.pendingPayments.length}',
                    icon: Icons.pending,
                    color: Colors.orange,
                  ),
                ],
              ),
              
              const SizedBox(height: 24),
              
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Finances',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 16),
                      _FinanceRow(
                        label: 'Loyers en attente',
                        amount: paymentProvider.totalPendingAmount,
                        color: Colors.orange,
                      ),
                      const Divider(),
                      _FinanceRow(
                        label: 'Loyers en retard',
                        amount: paymentProvider.totalOverdueAmount,
                        color: Colors.red,
                      ),
                      const Divider(),
                      _FinanceRow(
                        label: 'Charges totales',
                        amount: expenseProvider.totalExpenses,
                        color: Colors.blue,
                      ),
                      const Divider(),
                      _FinanceRow(
                        label: 'Charges déductibles',
                        amount: expenseProvider.totalDeductibleExpenses,
                        color: Colors.green,
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 24),
              
              if (paymentProvider.overduePayments.isNotEmpty) ...[
                Text(
                  'Paiements en retard',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: paymentProvider.overduePayments.length,
                    separatorBuilder: (context, index) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final payment = paymentProvider.overduePayments[index];
                      final tenant = tenantProvider.getTenantById(payment.tenantId);
                      final property = propertyProvider.getPropertyById(payment.propertyId);
                      
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.red.shade100,
                          child: Icon(Icons.warning, color: Colors.red.shade700),
                        ),
                        title: Text(tenant?.fullName ?? 'Locataire inconnu'),
                        subtitle: Text(property?.name ?? 'Bien inconnu'),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              currencyFormat.format(payment.totalAmount),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.red,
                              ),
                            ),
                            Text(
                              '${payment.daysOverdue}j de retard',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 32, color: color),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _FinanceRow extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;

  const _FinanceRow({
    required this.label,
    required this.amount,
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
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          Text(
            currencyFormat.format(amount),
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
          ),
        ],
      ),
    );
  }
}
