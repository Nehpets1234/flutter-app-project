import 'package:flutter/material.dart';
import '../../utils/theme.dart';
import '../../features/staff/presentation/staff_view_model.dart';
import '../../features/staff/domain/entities/staff.dart';
import '../../features/service/presentation/admin_service_view_model.dart';
import '../../utils/cloudinary_service.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/di/injection_container.dart';

class AdminStaffManagementScreen extends StatefulWidget {
  const AdminStaffManagementScreen({super.key});

  @override
  State<AdminStaffManagementScreen> createState() => _AdminStaffManagementScreenState();
}

class _AdminStaffManagementScreenState extends State<AdminStaffManagementScreen> {
  late StaffViewModel _viewModel;
  late AdminServiceViewModel _serviceViewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = getIt<StaffViewModel>();
    _serviceViewModel = getIt<AdminServiceViewModel>();
    _loadData();
  }

  final ImagePicker _imagePicker = ImagePicker();
  final CloudinaryService _cloudinaryService = CloudinaryService();

  Future<void> _loadData() async {
    await _serviceViewModel.loadServices();
    await _viewModel.loadStaff();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final staffList = _viewModel.staff;
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text('Staff Management', style: AppTheme.headline3),
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: ElevatedButton.icon(
              onPressed: _showAddStaffDialog,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Staff'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Summary Stats
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(AppTheme.borderRadius),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSummaryStat('Total Staff', staffList.length.toString(), Icons.people),
                _buildSummaryStat('Available', staffList.where((s) => s.isAvailable).length.toString(), Icons.check_circle),
                _buildSummaryStat('Avg Rating', _calculateAverageRating(staffList).toStringAsFixed(1), Icons.star),
              ],
            ),
          ),

          // Staff List
          Expanded(
            child: staffList.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.people_outline,
                          size: 64,
                          color: AppTheme.textSecondary.withOpacity(0.5),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No staff members yet',
                          style: AppTheme.bodyText1.copyWith(color: AppTheme.textSecondary),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _showAddStaffDialog,
                          icon: const Icon(Icons.add),
                          label: const Text('Add First Staff Member'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryColor,
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: staffList.length,
                    itemBuilder: (context, index) {
                      return _buildStaffCard(staffList[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: AppTheme.headline2.copyWith(color: Colors.white, fontSize: 24),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: AppTheme.caption.copyWith(color: Colors.white.withOpacity(0.8)),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  double _calculateAverageRating(List<Staff> list) {
    if (list.isEmpty) return 0.0;
    final totalRating = list.fold<double>(0, (sum, staff) => sum + staff.rating);
    return totalRating / list.length;
  }

  Widget _buildStaffCard(Staff staff) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: AppTheme.secondaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: staff.imageUrl != null && staff.imageUrl!.isNotEmpty
                        ? Image.network(
                            staff.imageUrl!,
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stack) => const Icon(
                              Icons.person,
                              color: AppTheme.secondaryColor,
                              size: 30,
                            ),
                          )
                        : const Icon(
                            Icons.person,
                            color: AppTheme.secondaryColor,
                            size: 30,
                          ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        staff.name,
                        style: AppTheme.headline3.copyWith(fontSize: 18),
                      ),
                      Text(
                        staff.specialty,
                        style: AppTheme.bodyText2,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.star, size: 16, color: Colors.amber),
                          const SizedBox(width: 4),
                          Text(
                            '${staff.rating} (${staff.reviewCount} reviews)',
                            style: AppTheme.caption,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Availability Toggle
                Switch(
                  value: staff.isAvailable,
                  onChanged: (value) async {
                    final updated = staff.copyWith(isAvailable: value);
                    await _viewModel.updateStaff(updated);
                    setState(() {});
                  },
                  activeColor: AppTheme.primaryColor,
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Services
            Text(
              'Services Offered',
              style: AppTheme.bodyText2.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: staff.services.map((serviceId) {
                final service = _serviceViewModel.getServiceById(serviceId);
                final serviceName = service?.name ?? 'Unknown Service';
                return Chip(
                  label: Text(serviceName),
                  backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                  labelStyle: TextStyle(color: AppTheme.primaryColor),
                );
              }).toList(),
            ),

            const SizedBox(height: 16),

            // Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => _showUploadImageDialog(staff),
                  child: const Text('Upload Image'),
                ),
                TextButton(
                  onPressed: () => _showEditStaffDialog(staff),
                  child: const Text('Edit'),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () => _showManageScheduleDialog(staff),
                  child: const Text('Schedule'),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () => _showDeleteConfirmation(staff),
                  style: TextButton.styleFrom(foregroundColor: Colors.red),
                  child: const Text('Delete'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showAddStaffDialog() {
    final nameController = TextEditingController();
    final specialtyController = TextEditingController();
    final selectedServices = <String>{};

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Staff Member'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: specialtyController,
                decoration: const InputDecoration(
                  labelText: 'Specialty',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: Text('Services Offered', style: AppTheme.bodyText2.copyWith(fontWeight: FontWeight.w600)),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _serviceViewModel.services.map((svc) {
                  final isSelected = selectedServices.contains(svc.id);
                  return FilterChip(
                    label: Text(svc.name),
                    selected: isSelected,
                    onSelected: (v) {
                      if (v) {
                        selectedServices.add(svc.id);
                      } else {
                        selectedServices.remove(svc.id);
                      }
                      setState(() {});
                    },
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.isNotEmpty && specialtyController.text.isNotEmpty) {
                final newStaff = Staff(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  name: nameController.text,
                  specialty: specialtyController.text,
                  rating: 0.0,
                  reviewCount: 0,
                  services: selectedServices.toList(),
                  isAvailable: true,
                );
                final success = await _viewModel.addStaff(newStaff);
                if (success && mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Staff added')));
                  setState(() {});
                  Navigator.of(context).pop();
                }
              }
            },
            child: const Text('Add Staff'),
          ),
        ],
      ),
    );
  }

  void _showUploadImageDialog(Staff staff) async {
    final source = await showDialog<ImageSource>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Image Source'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera),
              title: const Text('Camera'),
              onTap: () => Navigator.of(context).pop(ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () => Navigator.of(context).pop(ImageSource.gallery),
            ),
          ],
        ),
      ),
    );

    if (source != null) {
      try {
        print('👤 Staff: User selected image source: $source');
        final pickedFile = await _imagePicker.pickImage(source: source);
        print('👤 Staff: File picked: ${pickedFile?.name}');
        if (pickedFile != null) {
          print('👤 Staff: Starting upload for ${staff.id}');
          final imageUrl = await _cloudinaryService.uploadXFile(pickedFile);
          print('👤 Staff: Upload completed. URL: $imageUrl');
          if (imageUrl != null) {
            final updated = staff.copyWith(imageUrl: imageUrl);
            print('👤 Staff: Updating staff with new image URL');
            await _viewModel.updateStaff(updated);
            print('👤 Staff: Staff updated successfully');
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Staff image uploaded')));
              setState(() {});
            }
          } else {
            print('❌ Staff: Upload returned null');
            if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to upload image')));
          }
        }
      } catch (e) {
        print('❌ Staff Error: $e');
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  void _showEditStaffDialog(Staff staff) {
    final nameController = TextEditingController(text: staff.name);
    final specialtyController = TextEditingController(text: staff.specialty);
    final selectedServices = Set<String>.from(staff.services);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Staff Member'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: specialtyController,
                decoration: const InputDecoration(
                  labelText: 'Specialty',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: Text('Services Offered', style: AppTheme.bodyText2.copyWith(fontWeight: FontWeight.w600)),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _serviceViewModel.services.map((svc) {
                  final isSelected = selectedServices.contains(svc.id);
                  return FilterChip(
                    label: Text(svc.name),
                    selected: isSelected,
                    onSelected: (v) {
                      if (v) {
                        selectedServices.add(svc.id);
                      } else {
                        selectedServices.remove(svc.id);
                      }
                      setState(() {});
                    },
                  );
                }).toList(),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final updated = staff.copyWith(
                name: nameController.text,
                specialty: specialtyController.text,
                services: selectedServices.toList(),
              );
              final success = await _viewModel.updateStaff(updated);
              if (success && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Staff updated')));
                setState(() {});
                Navigator.of(context).pop();
              }
            },
            child: const Text('Save Changes'),
          ),
        ],
      ),
    );
  }

  void _showManageScheduleDialog(Staff staff) {
    // Minimal schedule management: view and add available time slots stored per-staff in Firestore
    final slotController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${staff.name}\'s Schedule'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Add available time slot (ISO datetime)'),
            const SizedBox(height: 8),
            TextField(controller: slotController, decoration: const InputDecoration(border: OutlineInputBorder())),
            const SizedBox(height: 8),
            const Text('Note: Use full ISO datetime, e.g. 2025-12-15T09:00:00'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Close')),
          ElevatedButton(
            onPressed: () async {
              final slot = slotController.text.trim();
              if (slot.isNotEmpty) {
                staff.copyWith(services: staff.services); // no-op for now, schedule field would be separate
                // TODO: Add schedule field to Staff entity and persist schedule via StaffViewModel
                Navigator.of(context).pop();
              }
            },
            child: const Text('Add Slot'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(Staff staff) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Staff Member'),
        content: Text('Are you sure you want to delete ${staff.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              await _viewModel.deleteStaff(staff.id);
              setState(() {});
              Navigator.of(context).pop();
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}