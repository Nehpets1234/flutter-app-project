import 'package:flutter/material.dart';
import '../../utils/theme.dart';
import '../../models/staff.dart';
import '../../core/di/injection_container.dart';
import '../../features/staff/presentation/staff_view_model.dart';

class StaffListScreen extends StatefulWidget {
  const StaffListScreen({super.key});

  @override
  State<StaffListScreen> createState() => _StaffListScreenState();
}

class _StaffListScreenState extends State<StaffListScreen> {
  late StaffViewModel _staffViewModel;
  List<Staff> _staffItems = [];

  @override
  void initState() {
    super.initState();
    _staffViewModel = getIt<StaffViewModel>();
    _load();
  }

  Future<void> _load() async {
    await _staffViewModel.loadStaff();
    final mapped = _staffViewModel.staff
      .map((domain) => Staff(
          id: domain.id,
          name: domain.name,
          specialty: domain.specialty,
          profileImage: domain.imageUrl,
          rating: domain.rating,
          reviewCount: domain.reviewCount,
          services: domain.services,
          isAvailable: domain.isAvailable,
        ))
      .toList();
    setState(() => _staffItems = mapped);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Stylists', style: AppTheme.headline3),
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
      ),
      body: _staffItems.isEmpty
          ? const Center(child: Text('No stylists available'))
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.9,
              ),
              itemCount: _staffItems.length,
              itemBuilder: (context, index) {
                final s = _staffItems[index];
                return GestureDetector(
                  onTap: () => Navigator.pushNamed(context, '/staff_details', arguments: s),
                  child: Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          CircleAvatar(
                            radius: 40,
                            backgroundImage: s.profileImage != null ? NetworkImage(s.profileImage!) : null,
                            child: s.profileImage == null ? const Icon(Icons.person, size: 40) : null,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            s.name,
                            style: AppTheme.bodyText1.copyWith(fontWeight: FontWeight.w600),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            s.specialty,
                            style: AppTheme.caption,
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.star, size: 14, color: Colors.amber),
                              const SizedBox(width: 4),
                              Text(
                                '${s.rating.toStringAsFixed(1)} (${s.reviewCount})',
                                style: AppTheme.caption,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
