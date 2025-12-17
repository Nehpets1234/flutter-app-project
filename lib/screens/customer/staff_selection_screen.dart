import 'package:flutter/material.dart';
import '../../utils/theme.dart';
import '../../models/staff.dart';
import '../../models/service.dart';
import '../../features/staff/presentation/staff_view_model.dart';
import '../../core/di/injection_container.dart';

class StaffSelectionScreen extends StatefulWidget {
  final Service selectedService;

  const StaffSelectionScreen({super.key, required this.selectedService});

  @override
  State<StaffSelectionScreen> createState() => _StaffSelectionScreenState();
}

class _StaffSelectionScreenState extends State<StaffSelectionScreen> {
  late StaffViewModel _staffViewModel;
  List<Staff> _availableStaff = [];

  @override
  void initState() {
    super.initState();
    _staffViewModel = getIt<StaffViewModel>();
    _loadStaff();
  }

  Future<void> _loadStaff() async {
    await _staffViewModel.loadStaff();
    final mapped = _staffViewModel.staff.map((domain) => Staff(
          id: domain.id,
          name: domain.name,
          specialty: domain.specialty,
          profileImage: domain.imageUrl,
          rating: domain.rating,
          reviewCount: domain.reviewCount,
          services: domain.services,
          isAvailable: domain.isAvailable,
        ))
        .where((s) => s.services.contains(widget.selectedService.id))
        .toList();
    setState(() {
      _availableStaff = mapped;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Select Stylist', style: AppTheme.headline3),
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Selected Service Info
          Container(
            padding: const EdgeInsets.all(16),
            color: AppTheme.surfaceColor,
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.content_cut,
                    color: AppTheme.primaryColor,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.selectedService.name,
                        style: AppTheme.headline3.copyWith(fontSize: 18),
                      ),
                      Text(
                        '${widget.selectedService.duration} min • \$${widget.selectedService.price}',
                        style: AppTheme.bodyText2,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Staff Grid
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.8,
              ),
              itemCount: _availableStaff.length,
              itemBuilder: (context, index) {
                final staff = _availableStaff[index];
                return _buildStaffCard(context, staff);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStaffCard(BuildContext context, Staff staff) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
      ),
      child: InkWell(
        onTap: () {
          Navigator.of(context).pushNamed('/booking', arguments: {
            'service': widget.selectedService,
            'staff': staff,
          });
        },
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppTheme.secondaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(40),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(40),
                  child: staff.profileImage != null && staff.profileImage!.isNotEmpty
                      ? Image.network(
                          staff.profileImage!,
                          fit: BoxFit.cover,
                          width: 80,
                          height: 80,
                          errorBuilder: (context, error, stack) => const Icon(
                            Icons.person,
                            color: AppTheme.secondaryColor,
                            size: 40,
                          ),
                        )
                      : const Icon(
                          Icons.person,
                          color: AppTheme.secondaryColor,
                          size: 40,
                        ),
                ),
              ),
              const SizedBox(height: 12),

              Text(
                staff.name,
                style: AppTheme.bodyText1.copyWith(fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),

              Text(
                staff.specialty,
                style: AppTheme.caption,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.star, size: 16, color: Colors.amber),
                  const SizedBox(width: 4),
                  Text(
                    '${staff.rating} (${staff.reviewCount})',
                    style: AppTheme.caption,
                  ),
                ],
              ),
              const SizedBox(height: 8),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: staff.isAvailable
                      ? AppTheme.primaryColor.withOpacity(0.1)
                      : Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  staff.isAvailable ? 'Available' : 'Busy',
                  style: AppTheme.caption.copyWith(
                    color: staff.isAvailable ? AppTheme.primaryColor : Colors.red,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

}