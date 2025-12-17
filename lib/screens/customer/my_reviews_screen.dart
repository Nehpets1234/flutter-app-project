import 'package:flutter/material.dart';
import '../../utils/theme.dart';

class MyReviewsScreen extends StatefulWidget {
  const MyReviewsScreen({super.key});

  @override
  State<MyReviewsScreen> createState() => _MyReviewsScreenState();
}

class _MyReviewsScreenState extends State<MyReviewsScreen> {
  final List<Map<String, dynamic>> _reviews = [
    {
      'service': 'Haircut',
      'staff': 'Alex Johnson',
      'rating': 5.0,
      'comment': 'Excellent service! Alex did a fantastic job with my haircut. Very professional and attentive.',
      'date': DateTime.now().subtract(const Duration(days: 7)),
      'images': [],
    },
    {
      'service': 'Hair Color',
      'staff': 'Maria Garcia',
      'rating': 4.5,
      'comment': 'Great color work! The shade turned out exactly as I wanted. Will definitely come back.',
      'date': DateTime.now().subtract(const Duration(days: 14)),
      'images': [],
    },
    {
      'service': 'Beard Trim',
      'staff': 'David Chen',
      'rating': 4.0,
      'comment': 'Good service overall. The trim was neat and professional.',
      'date': DateTime.now().subtract(const Duration(days: 21)),
      'images': [],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('My Reviews', style: AppTheme.headline3),
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () {
              // TODO: Add new review
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Add review feature coming soon!')),
              );
            },
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: _reviews.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.star_outline,
                    size: 64,
                    color: AppTheme.textSecondary.withOpacity(0.5),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No reviews yet',
                    style: AppTheme.bodyText1.copyWith(color: AppTheme.textSecondary),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your reviews will appear here after services',
                    style: AppTheme.caption,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _reviews.length,
              itemBuilder: (context, index) {
                final review = _reviews[index];
                return _buildReviewCard(review);
              },
            ),
    );
  }

  Widget _buildReviewCard(Map<String, dynamic> review) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Service and Staff
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        review['service'],
                        style: AppTheme.headline3.copyWith(fontSize: 18),
                      ),
                      Text(
                        'with ${review['staff']}',
                        style: AppTheme.caption,
                      ),
                    ],
                  ),
                ),
                // Rating
                Row(
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 20),
                    const SizedBox(width: 4),
                    Text(
                      review['rating'].toString(),
                      style: AppTheme.bodyText1.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primaryColor,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Review Comment
            Text(
              review['comment'],
              style: AppTheme.bodyText2,
            ),

            const SizedBox(height: 12),

            // Date
            Text(
              _formatDate(review['date']),
              style: AppTheme.caption,
            ),

            const SizedBox(height: 12),

            // Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () {
                    // TODO: Edit review
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Edit review feature coming soon!')),
                    );
                  },
                  child: Text(
                    'Edit',
                    style: TextStyle(color: AppTheme.primaryColor),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () {
                    // TODO: Delete review
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Delete Review'),
                        content: const Text('Are you sure you want to delete this review?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () {
                              // TODO: Delete review
                              Navigator.of(context).pop();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Review deleted')),
                              );
                            },
                            style: TextButton.styleFrom(foregroundColor: Colors.red),
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    );
                  },
                  child: const Text(
                    'Delete',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ],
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