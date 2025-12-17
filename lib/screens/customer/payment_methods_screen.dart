import 'package:flutter/material.dart';
import '../../utils/theme.dart';

class PaymentMethodsScreen extends StatefulWidget {
  const PaymentMethodsScreen({super.key});

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  final List<Map<String, dynamic>> _paymentMethods = [
    {
      'type': 'card',
      'last4': '4242',
      'brand': 'Visa',
      'isDefault': true,
      'expiry': '12/26',
    },
    {
      'type': 'card',
      'last4': '8888',
      'brand': 'Mastercard',
      'isDefault': false,
      'expiry': '08/25',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Payment Methods', style: AppTheme.headline3),
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _addPaymentMethod,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Saved Payment Methods
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Saved Payment Methods',
                    style: AppTheme.headline3,
                  ),
                  const SizedBox(height: 16),

                  if (_paymentMethods.isEmpty)
                    _buildEmptyState()
                  else
                    ..._paymentMethods.map((method) => _buildPaymentMethodCard(method)),
                ],
              ),
            ),

            // Payment Options
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Payment Options',
                    style: AppTheme.headline3,
                  ),
                  const SizedBox(height: 16),

                  _buildPaymentOption(
                    'Cash',
                    'Pay in person at the salon',
                    Icons.money,
                    Colors.green,
                  ),

                  _buildPaymentOption(
                    'GCash',
                    'Pay using GCash mobile wallet',
                    Icons.phone_android,
                    Colors.blue,
                  ),

                  _buildPaymentOption(
                    'Maya',
                    'Pay using Maya app',
                    Icons.account_balance_wallet,
                    Colors.purple,
                  ),

                  _buildPaymentOption(
                    'Bank Transfer',
                    'Direct bank transfer',
                    Icons.account_balance,
                    Colors.teal,
                  ),
                ],
              ),
            ),

            // Billing Information
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Billing Information',
                    style: AppTheme.headline3,
                  ),
                  const SizedBox(height: 16),

                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          ListTile(
                            leading: const Icon(Icons.location_on),
                            title: Text('Billing Address', style: AppTheme.bodyText1),
                            subtitle: const Text('123 Main St, Makati City, Philippines'),
                            trailing: IconButton(
                              onPressed: () {
                                // TODO: Edit billing address
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Edit billing address coming soon!')),
                                );
                              },
                              icon: const Icon(Icons.edit),
                            ),
                          ),
                          const Divider(),
                          ListTile(
                            leading: const Icon(Icons.receipt),
                            title: Text('Tax Information', style: AppTheme.bodyText1),
                            subtitle: const Text('VAT Registered - TIN: 123-456-789'),
                            trailing: IconButton(
                              onPressed: () {
                                // TODO: Edit tax information
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Edit tax information coming soon!')),
                                );
                              },
                              icon: const Icon(Icons.edit),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Transaction History
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Recent Transactions',
                    style: AppTheme.headline3,
                  ),
                  const SizedBox(height: 16),

                  _buildTransactionItem(
                    'Haircut Service',
                    '₱350.00',
                    'Paid with Visa ****4242',
                    DateTime.now().subtract(const Duration(days: 2)),
                    'completed',
                  ),

                  _buildTransactionItem(
                    'Hair Color Service',
                    '₱850.00',
                    'Paid with Mastercard ****8888',
                    DateTime.now().subtract(const Duration(days: 7)),
                    'completed',
                  ),

                  _buildTransactionItem(
                    'Beard Trim',
                    '₱200.00',
                    'Cash payment',
                    DateTime.now().subtract(const Duration(days: 14)),
                    'completed',
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(
              Icons.credit_card,
              size: 64,
              color: AppTheme.textSecondary.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'No saved payment methods',
              style: AppTheme.bodyText1.copyWith(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 8),
            Text(
              'Add a card to make checkout faster',
              style: AppTheme.caption,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _addPaymentMethod,
              child: const Text('Add Payment Method'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethodCard(Map<String, dynamic> method) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
      ),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppTheme.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(
            Icons.credit_card,
            color: AppTheme.primaryColor,
          ),
        ),
        title: Text(
          '${method['brand']} ****${method['last4']}',
          style: AppTheme.bodyText1.copyWith(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          'Expires ${method['expiry']}',
          style: AppTheme.caption,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (method['isDefault'])
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Default',
                  style: AppTheme.caption.copyWith(
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'set_default') {
                  _setAsDefault(method);
                } else if (value == 'delete') {
                  _deletePaymentMethod(method);
                }
              },
              itemBuilder: (context) => [
                if (!method['isDefault'])
                  const PopupMenuItem(
                    value: 'set_default',
                    child: Text('Set as Default'),
                  ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Text('Delete'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentOption(String title, String subtitle, IconData icon, Color color) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
      ),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: AppTheme.bodyText1.copyWith(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: AppTheme.caption),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          // TODO: Handle payment option selection
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$title selected for future payments')),
          );
        },
      ),
    );
  }

  Widget _buildTransactionItem(String service, String amount, String method, DateTime date, String status) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
      ),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: status == 'completed' ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            status == 'completed' ? Icons.check_circle : Icons.schedule,
            color: status == 'completed' ? Colors.green : Colors.orange,
          ),
        ),
        title: Text(service, style: AppTheme.bodyText1),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(method, style: AppTheme.caption),
            Text(
              _formatDate(date),
              style: AppTheme.caption.copyWith(fontSize: 10),
            ),
          ],
        ),
        trailing: Text(
          amount,
          style: AppTheme.bodyText1.copyWith(
            fontWeight: FontWeight.w600,
            color: AppTheme.primaryColor,
          ),
        ),
      ),
    );
  }

  void _addPaymentMethod() {
    // TODO: Implement add payment method
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Add payment method feature coming soon!')),
    );
  }

  void _setAsDefault(Map<String, dynamic> method) {
    setState(() {
      for (var m in _paymentMethods) {
        m['isDefault'] = false;
      }
      method['isDefault'] = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Payment method set as default')),
    );
  }

  void _deletePaymentMethod(Map<String, dynamic> method) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Payment Method'),
        content: const Text('Are you sure you want to delete this payment method?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                _paymentMethods.remove(method);
              });
              Navigator.of(context).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Payment method deleted')),
              );
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date).inDays;

    if (difference == 0) return 'Today';
    if (difference == 1) return 'Yesterday';
    if (difference < 7) return '$difference days ago';
    return '${(difference / 7).round()} weeks ago';
  }
}