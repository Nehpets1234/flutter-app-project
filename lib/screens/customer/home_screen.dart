import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../utils/theme.dart';
import '../../models/service.dart';
import '../../models/staff.dart' as ui_staff;
import '../../features/service/presentation/admin_service_view_model.dart';
import '../../features/staff/presentation/staff_view_model.dart';
import '../../features/notification/presentation/notification_view_model.dart';
import '../../utils/notification_service.dart';
import '../../providers/auth_provider.dart';
import '../../core/di/injection_container.dart';
import 'service_selection_screen.dart';
import 'appointment_overview_screen.dart';
import 'profile_screen.dart';
import 'notifications_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  late AdminServiceViewModel _serviceViewModel;
  late StaffViewModel _staffViewModel;

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _serviceViewModel = getIt<AdminServiceViewModel>();
    _staffViewModel = getIt<StaffViewModel>();
    _screens = [
      HomeContent(onNavigateToAppointments: () => setState(() => _selectedIndex = 2), serviceViewModel: _serviceViewModel, staffViewModel: _staffViewModel),
      const ServiceSelectionScreen(),
      const AppointmentOverviewScreen(),
      const ProfileScreen(),
    ];
    _loadData();
  }

  Future<void> _loadData() async {
    await _serviceViewModel.loadServices();
    await _staffViewModel.loadStaff();
    setState(() {});
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: const Color(0x1A000000),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: AppTheme.primaryColor,
        unselectedItemColor: AppTheme.textSecondary,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.build),
            label: 'Services',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.schedule),
            label: 'Appointments',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class HomeContent extends StatefulWidget {
  const HomeContent({super.key, this.onNavigateToAppointments, required this.serviceViewModel, required this.staffViewModel});

  final VoidCallback? onNavigateToAppointments;
  final AdminServiceViewModel serviceViewModel;
  final StaffViewModel staffViewModel;

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {
  NotificationViewModel? _notificationViewModel;

  void _onNotificationChanged() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userId = authProvider.currentUser?.id ?? '';
    if (userId.isNotEmpty) {
      final notificationService = NotificationService(FirebaseFirestore.instance);
      _notificationViewModel = NotificationViewModel(notificationService, userId);
      _notificationViewModel!.startListeningToNotifications();
      _notificationViewModel!.addListener(_onNotificationChanged);
    }
  }

  @override
  void dispose() {
    _notificationViewModel?.removeListener(_onNotificationChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Salon Booking', style: AppTheme.headline3),
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
        actions: [
          Stack(
            children: [
              IconButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const NotificationsScreen()),
                  );
                },
                icon: const Icon(Icons.notifications_outlined),
              ),
              if (_notificationViewModel != null && _notificationViewModel!.unreadCount > 0)
                Positioned(
                  top: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    height: 18,
                    constraints: const BoxConstraints(minWidth: 18),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${_notificationViewModel!.unreadCount}',
                      style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
        body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero Banner
              Container(
                height: 200,
                margin: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: AppTheme.primaryGradient,
                  borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                  boxShadow: [AppTheme.softShadow],
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -50,
                      top: -50,
                      child: Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          color: const Color(0x19FFFFFF),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Book Your Style Today',
                            style: AppTheme.headline2.copyWith(color: Colors.white),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Professional salon services at your fingertips',
                            style: AppTheme.bodyText2.copyWith(color: const Color(0xCCFFFFFF)),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () {
                              Navigator.of(context).pushNamed('/services');
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: AppTheme.primaryColor,
                            ),
                            child: const Text('Book Now'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Quick Shortcuts
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Quick Actions',
                      style: AppTheme.headline3,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildQuickActionCard(
                            context,
                            'Book Appointment',
                            Icons.calendar_today,
                            AppTheme.primaryColor,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildQuickActionCard(
                            context,
                            'My Appointments',
                            Icons.schedule,
                            AppTheme.secondaryColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildQuickActionCard(
                            context,
                            'Offers',
                            Icons.local_offer,
                            AppTheme.accentColor,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildQuickActionCard(
                            context,
                            'Loyalty Points',
                            Icons.star,
                            Colors.orange,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Featured Services
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Featured Services',
                          style: AppTheme.headline3,
                        ),
                        TextButton(
                          onPressed: () {
                            Navigator.of(context).pushNamed('/services');
                          },
                          child: Text(
                            'View All',
                            style: TextStyle(color: AppTheme.primaryColor),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 200,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: widget.serviceViewModel.services.length,
                        itemBuilder: (context, index) {
                          final domainService = widget.serviceViewModel.services[index];
                          // Convert domain Service to models Service for UI compatibility
                          final service = Service(
                            id: domainService.id,
                            name: domainService.name,
                            description: domainService.description,
                            duration: domainService.duration,
                            price: domainService.price,
                            category: domainService.category,
                            imageUrl: domainService.imageUrl,
                          );
                          return _buildServiceCard(context, service);
                        },
                      ),
                    ),
                  ],
                ),
              ),

              // Popular Stylists (live)
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Popular Stylists', style: AppTheme.headline3),
                        TextButton(
                          onPressed: () => Navigator.pushNamed(context, '/staff_list'),
                          child: const Text('View All'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 160,
                      child: widget.staffViewModel.staff.isEmpty
                          ? const Center(child: Text('No stylists yet'))
                          : ListView.builder(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(horizontal: 12.0),
                              itemCount: widget.staffViewModel.staff.length > 6 ? 6 : widget.staffViewModel.staff.length,
                              itemBuilder: (context, i) {
                                final s = widget.staffViewModel.staff[i];
                                return GestureDetector(
                                  onTap: () {
                                    // Convert domain Staff to UI model Staff before navigation
                                    final mapped = ui_staff.Staff(
                                      id: s.id,
                                      name: s.name,
                                      specialty: s.specialty,
                                      profileImage: s.imageUrl,
                                      rating: s.rating,
                                      reviewCount: s.reviewCount,
                                      services: s.services,
                                      isAvailable: s.isAvailable,
                                    );
                                    Navigator.pushNamed(context, '/staff_details', arguments: mapped);
                                  },
                                  child: Card(
                                    margin: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 12.0),
                                    child: Container(
                                      width: 120,
                                      padding: const EdgeInsets.all(8.0),
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          CircleAvatar(
                                            radius: 28,
                                            backgroundImage: s.imageUrl != null ? NetworkImage(s.imageUrl!) : null,
                                            child: s.imageUrl == null ? const Icon(Icons.person) : null,
                                          ),
                                          const SizedBox(height: 8),
                                          Text(
                                            s.name,
                                            textAlign: TextAlign.center,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActionCard(BuildContext context, String title, IconData icon, Color color) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
      ),
      child: InkWell(
        onTap: () {
          if (title == 'Book Appointment') {
            // Navigate to services tab
            Navigator.of(context).pushNamed('/services');
          } else if (title == 'My Appointments') {
            // Navigate to appointments tab (index 3)
            widget.onNavigateToAppointments?.call();
          }
          // TODO: Handle other actions
        },
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: AppTheme.bodyText2.copyWith(fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildServiceCard(BuildContext context, Service service) {
    return GestureDetector(
      onTap: () => Navigator.of(context).pushNamed('/service_details', arguments: service),
      child: Card(
        elevation: 2,
        margin: const EdgeInsets.only(right: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.borderRadius),
        ),
        child: Container(
          width: 160,
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 80,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: service.imageUrl != null && service.imageUrl!.isNotEmpty
                      ? Image.network(
                          service.imageUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stack) => const Center(
                            child: Icon(Icons.broken_image, size: 32, color: AppTheme.primaryColor),
                          ),
                        )
                      : const Center(
                          child: Icon(Icons.content_cut, size: 32, color: AppTheme.primaryColor),
                        ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                service.name,
                style: AppTheme.bodyText1.copyWith(fontWeight: FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                '${service.duration} min • ₱${service.price}',
                style: AppTheme.caption,
              ),
            ],
          ),
        ),
      ),
    );
  }


}

// Mock data removed - now loading from Firestore via AdminServiceViewModel

class AppointmentsPlaceholder extends StatelessWidget {
  const AppointmentsPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Appointments Screen - Coming Soon'));
  }
}

class ProfilePlaceholder extends StatelessWidget {
  const ProfilePlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Profile Screen - Coming Soon'));
  }
}