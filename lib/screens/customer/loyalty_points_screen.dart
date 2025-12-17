import 'package:flutter/material.dart';
import '../../utils/theme.dart';

class LoyaltyPointsScreen extends StatelessWidget {
  const LoyaltyPointsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Loyalty Points', style: AppTheme.headline3),
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Points Balance Card
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(AppTheme.borderRadius),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.star,
                    size: 48,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    '1,250',
                    style: AppTheme.headline1.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Available Points',
                    style: AppTheme.bodyText1.copyWith(color: Colors.white.withOpacity(0.8)),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Gold Member',
                      style: AppTheme.caption.copyWith(color: Colors.white),
                    ),
                  ),
                ],
              ),
            ),

            // Points Progress
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Progress to Platinum',
                        style: AppTheme.headline3,
                      ),
                      const SizedBox(height: 12),
                      LinearProgressIndicator(
                        value: 0.625, // 1250/2000
                        backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                        valueColor: AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '1,250 / 2,000 points',
                            style: AppTheme.caption,
                          ),
                          Text(
                            '750 to go',
                            style: AppTheme.caption.copyWith(color: AppTheme.primaryColor),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // How to Earn Points
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'How to Earn Points',
                    style: AppTheme.headline3,
                  ),
                  const SizedBox(height: 16),
                  _buildEarningMethod(
                    'Book a Service',
                    'Earn 10 points per ₱100 spent',
                    Icons.calendar_today,
                    AppTheme.primaryColor,
                  ),
                  _buildEarningMethod(
                    'Leave a Review',
                    'Earn 50 points for each review',
                    Icons.star,
                    AppTheme.secondaryColor,
                  ),
                  _buildEarningMethod(
                    'Refer a Friend',
                    'Earn 200 points when they book',
                    Icons.people,
                    AppTheme.accentColor,
                  ),
                  _buildEarningMethod(
                    'Birthday Bonus',
                    'Earn 500 points on your birthday',
                    Icons.cake,
                    Colors.pink,
                  ),
                ],
              ),
            ),

            // Recent Transactions
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Recent Activity',
                    style: AppTheme.headline3,
                  ),
                  const SizedBox(height: 16),
                  _buildTransactionItem(
                    'Service Booking',
                    '+100 points',
                    'Haircut - ₱350',
                    DateTime.now().subtract(const Duration(days: 2)),
                    true,
                  ),
                  _buildTransactionItem(
                    'Review Bonus',
                    '+50 points',
                    'Left a review for Hair Color',
                    DateTime.now().subtract(const Duration(days: 5)),
                    true,
                  ),
                  _buildTransactionItem(
                    'Service Booking',
                    '+85 points',
                    'Hair Color - ₱850',
                    DateTime.now().subtract(const Duration(days: 7)),
                    true,
                  ),
                  _buildTransactionItem(
                    'Points Redeemed',
                    '-500 points',
                    'Discount voucher',
                    DateTime.now().subtract(const Duration(days: 10)),
                    false,
                  ),
                ],
              ),
            ),

            // Redeem Points
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    // TODO: Navigate to redeem points
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Redeem points feature coming soon!')),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                    ),
                  ),
                  child: const Text('Redeem Points'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEarningMethod(String title, String description, IconData icon, Color color) {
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
        subtitle: Text(description, style: AppTheme.caption),
      ),
    );
  }

  Widget _buildTransactionItem(String title, String points, String description, DateTime date, bool isEarned) {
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
            color: isEarned ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            isEarned ? Icons.add : Icons.remove,
            color: isEarned ? Colors.green : Colors.red,
          ),
        ),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: AppTheme.bodyText1),
            Text(
              points,
              style: AppTheme.bodyText1.copyWith(
                color: isEarned ? Colors.green : Colors.red,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(description, style: AppTheme.caption),
            Text(
              _formatDate(date),
              style: AppTheme.caption,
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date).inDays;

    if (difference == 0) return 'Today';
    if (difference == 1) return 'Yesterday';
    if (difference < 7) return '$difference days ago';
    if (difference < 30) return '${(difference / 7).round()} weeks ago';
    return '${(difference / 30).round()} months ago';
  }
}