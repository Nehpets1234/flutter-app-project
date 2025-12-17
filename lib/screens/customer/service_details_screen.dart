import 'package:flutter/material.dart';
import '../../utils/theme.dart';
import '../../models/service.dart';

class ServiceDetailsScreen extends StatelessWidget {
  final Service service;

  const ServiceDetailsScreen({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(service.name, style: AppTheme.headline3),
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 180,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.08),
                borderRadius: BorderRadius.circular(AppTheme.borderRadius),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                child: service.imageUrl != null && service.imageUrl!.isNotEmpty
                    ? Image.network(
                        service.imageUrl!,
                        width: double.infinity,
                        height: 180,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stack) => const Center(
                          child: Icon(Icons.broken_image, size: 64, color: AppTheme.primaryColor),
                        ),
                      )
                    : const Center(
                        child: Icon(Icons.content_cut, size: 64, color: AppTheme.primaryColor),
                      ),
              ),
            ),
            const SizedBox(height: 16),
            Text(service.name, style: AppTheme.headline2),
            const SizedBox(height: 8),
            Text('${service.duration} min • ₱${service.price}', style: AppTheme.bodyText2),
            const SizedBox(height: 16),
            Text('Description', style: AppTheme.headline3),
            const SizedBox(height: 8),
            Text(service.description, style: AppTheme.bodyText2),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  // Go to staff selection (user can choose a specific staff) before booking
                  Navigator.of(context).pushNamed('/staff', arguments: service);
                },
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                  ),
                ),
                child: const Text('Book Now'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
