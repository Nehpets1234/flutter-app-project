import 'package:flutter/material.dart';
import '../../utils/theme.dart';
import '../../models/staff.dart';
import '../../models/service.dart';
import '../../core/di/injection_container.dart';
import '../../features/service/presentation/admin_service_view_model.dart';

class StaffDetailsScreen extends StatefulWidget {
  const StaffDetailsScreen({super.key});

  @override
  State<StaffDetailsScreen> createState() => _StaffDetailsScreenState();
}

class _StaffDetailsScreenState extends State<StaffDetailsScreen> {
  late Staff _staff;
  late AdminServiceViewModel _serviceViewModel;
  List<Service> _services = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final arg = ModalRoute.of(context)!.settings.arguments;
    if (arg is Staff) {
      _staff = arg;
    } else {
      // fallback
      _staff = Staff(id: '', name: 'Unknown', specialty: '', profileImage: null, rating: 0.0, reviewCount: 0, services: [], isAvailable: true);
    }
    _serviceViewModel = getIt<AdminServiceViewModel>();
    _loadServices();
  }

  Future<void> _loadServices() async {
    await _serviceViewModel.loadServices();
    final mapped = _serviceViewModel.services
        .where((d) => _staff.services.contains(d.id))
        .map((d) => Service(
              id: d.id,
              name: d.name,
              description: d.description,
              duration: d.duration,
              price: d.price,
              imageUrl: d.imageUrl,
              category: d.category,
              isAvailable: d.isAvailable,
            ))
        .toList();
    setState(() => _services = mapped);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_staff.name, style: AppTheme.headline3),
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: CircleAvatar(
              radius: 48,
              backgroundImage: _staff.profileImage != null ? NetworkImage(_staff.profileImage!) : null,
              child: _staff.profileImage == null ? const Icon(Icons.person, size: 48) : null,
            ),
          ),
          const SizedBox(height: 12),
          Center(child: Text(_staff.name, style: AppTheme.bodyText1.copyWith(fontSize: 20, fontWeight: FontWeight.w700))),
          const SizedBox(height: 6),
          Center(child: Text(_staff.specialty, style: AppTheme.caption)),
          const SizedBox(height: 16),
          Text('Services', style: AppTheme.headline3),
          const SizedBox(height: 8),
          if (_services.isEmpty) const Text('No services listed for this stylist.')
          else ..._services.map((s) => Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                child: ListTile(
                  title: Text(s.name, style: AppTheme.bodyText1),
                  subtitle: Text('${s.duration} min • \$${s.price}\n${s.description}', maxLines: 2, overflow: TextOverflow.ellipsis),
                  isThreeLine: true,
                  trailing: ElevatedButton(
                    onPressed: () => Navigator.pushNamed(context, '/booking', arguments: {'service': s, 'staff': _staff}),
                    child: const Text('Book'),
                  ),
                ),
              ))
        ],
      ),
    );
  }
}
