import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:async';
import '../../utils/theme.dart';
import '../../core/di/injection_container.dart';
import '../../features/user/presentation/customer_view_model.dart';
import '../../features/service/presentation/admin_service_view_model.dart';
import '../../features/appointment/domain/entities/appointment.dart';
import '../../features/user/domain/entities/user.dart';

class AdminCustomerDatabaseScreen extends StatefulWidget {
  const AdminCustomerDatabaseScreen({super.key});

  @override
  State<AdminCustomerDatabaseScreen> createState() => _AdminCustomerDatabaseScreenState();
}

class _AdminCustomerDatabaseScreenState extends State<AdminCustomerDatabaseScreen> {
  late CustomerViewModel _customerViewModel;
  late AdminServiceViewModel _serviceViewModel;
  List<Appointment> _appointments = [];
  String _selectedFilter = 'All';
  StreamSubscription? _appointmentsSubscription;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    _customerViewModel = getIt<CustomerViewModel>();
    _serviceViewModel = getIt<AdminServiceViewModel>();
    _loadData();
  }

  Future<void> _loadData() async {
    await _serviceViewModel.loadServices();
    await _customerViewModel.loadCustomers();
    _setupRealtimeAppointmentsListener();
  }
  
  void _setupRealtimeAppointmentsListener() {
    print('🔥 AdminCustomerDatabaseScreen: Setting up real-time appointments listener');
    
    // Cancel existing subscription
    _appointmentsSubscription?.cancel();
    
    _appointmentsSubscription = _firestore
        .collection('appointments')
        .snapshots()
        .listen((mainSnapshot) {
      try {
        List<Appointment> allAppointments = [];
        
        // Get appointments from main collection
        for (var doc in mainSnapshot.docs) {
          try {
            allAppointments.add(Appointment.fromJson(doc.data()));
          } catch (e) {
            print('Error parsing appointment ${doc.id}: $e');
          }
        }
        
        // Also get appointments from user subcollections
        _firestore.collection('users').snapshots().listen((usersSnapshot) {
          for (var userDoc in usersSnapshot.docs) {
            userDoc.reference
                .collection('appointments')
                .snapshots()
                .listen((appointmentsSnapshot) {
              for (var apptDoc in appointmentsSnapshot.docs) {
                try {
                  final appt = Appointment.fromJson(apptDoc.data());
                  // Add if not already in list (avoid duplicates)
                  if (!allAppointments.any((a) => a.id == appt.id)) {
                    allAppointments.add(appt);
                  }
                } catch (e) {
                  print('Error parsing user appointment ${apptDoc.id}: $e');
                }
              }
              
              // Update state after getting all appointments
              if (mounted) {
                setState(() {
                  _appointments = allAppointments;
                  print('✅ Real-time appointments updated: ${_appointments.length} total');
                });
              }
            });
          }
        });
        
        // Update state with main collection appointments
        if (mounted) {
          setState(() {
            _appointments = allAppointments;
            print('✅ Real-time appointments updated: ${_appointments.length} total');
          });
        }
      } catch (e) {
        print('❌ Error in appointments listener: $e');
      }
    });
  }

  @override
  void dispose() {
    _appointmentsSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final customers = _customerViewModel.customers;
    final filteredCustomers = _selectedFilter == 'All'
        ? customers
        : customers.where((customer) {
            if (_selectedFilter == 'Frequent') {
              return _getCustomerVisitCount(customer.id) >= 5;
            } else if (_selectedFilter == 'Recent') {
              return _getDaysSinceLastVisit(customer.id) <= 30;
            }
            return true;
          }).toList();

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text('Customer Database', style: AppTheme.headline3),
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            child: ElevatedButton.icon(
              onPressed: _showAddCustomerDialog,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Customer'),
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
              gradient: AppTheme.secondaryGradient,
              borderRadius: BorderRadius.circular(AppTheme.borderRadius),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildSummaryStat('Total Customers', customers.length.toString(), Icons.people),
                _buildSummaryStat('VIP Clients', customers.where((c) => _getCustomerVisitCount(c.id) >= 5).length.toString(), Icons.star),
                _buildSummaryStat('Active This Month', customers.where((c) => _getDaysSinceLastVisit(c.id) <= 30).length.toString(), Icons.trending_up),
              ],
            ),
          ),

          // Enhanced Filter Section
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppTheme.borderRadius),
              boxShadow: [AppTheme.softShadow],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Filter Customers',
                  style: AppTheme.headline3,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildFilterChip('All', _selectedFilter == 'All', () => setState(() => _selectedFilter = 'All')),
                    _buildFilterChip('Frequent Clients', _selectedFilter == 'Frequent', () => setState(() => _selectedFilter = 'Frequent')),
                    _buildFilterChip('Recent Visitors', _selectedFilter == 'Recent', () => setState(() => _selectedFilter = 'Recent')),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${filteredCustomers.length} customers found',
                  style: AppTheme.caption.copyWith(color: AppTheme.textSecondary),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Customers List
          Expanded(
            child: filteredCustomers.isEmpty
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
                          'No customers found',
                          style: AppTheme.bodyText1.copyWith(color: AppTheme.textSecondary),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredCustomers.length,
                    itemBuilder: (context, index) {
                      return _buildCustomerCard(filteredCustomers[index]);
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

  Widget _buildFilterChip(String label, bool isSelected, VoidCallback onTap) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onTap(),
      backgroundColor: Colors.white,
      selectedColor: AppTheme.secondaryColor.withOpacity(0.1),
      checkmarkColor: AppTheme.secondaryColor,
      labelStyle: TextStyle(
        color: isSelected ? AppTheme.secondaryColor : AppTheme.textSecondary,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isSelected ? AppTheme.secondaryColor.withOpacity(0.3) : Colors.grey.withOpacity(0.3),
        ),
      ),
    );
  }

  Widget _buildCustomerCard(User customer) {
    final visitCount = _getCustomerVisitCount(customer.id);
    final lastVisit = _getLastVisitDate(customer.id);
    final totalSpent = _getTotalSpent(customer.id);
    final preferredServices = _getPreferredServices(customer.id);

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
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: const Icon(
                    Icons.person,
                    color: AppTheme.primaryColor,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        customer.name,
                        style: AppTheme.headline3.copyWith(fontSize: 18),
                      ),
                      Text(
                        customer.email,
                        style: AppTheme.caption,
                      ),
                      Text(
                        customer.phone,
                        style: AppTheme.caption,
                      ),
                    ],
                  ),
                ),
                // Frequent Client Badge
                if (visitCount >= 5) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.accentColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'VIP',
                      style: AppTheme.caption.copyWith(
                        color: AppTheme.accentColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ],
            ),

            const SizedBox(height: 16),

            // Stats Row
            Row(
              children: [
                Expanded(
                  child: _buildStatItem(
                    'Visits',
                    visitCount.toString(),
                    Icons.calendar_today,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    'Total Spent',
                    '₱${totalSpent.toStringAsFixed(0)}',
                    Icons.payments,
                  ),
                ),
                Expanded(
                  child: _buildStatItem(
                    'Last Visit',
                    lastVisit != null ? _formatDate(lastVisit) : 'Never',
                    Icons.access_time,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Preferred Services
            if (preferredServices.isNotEmpty) ...[
              Text(
                'Preferred Services',
                style: AppTheme.bodyText2.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: preferredServices.map((service) {
                  return Chip(
                    label: Text(service),
                    backgroundColor: AppTheme.secondaryColor.withOpacity(0.1),
                    labelStyle: TextStyle(color: AppTheme.secondaryColor),
                  );
                }).toList(),
              ),
            ],

            const SizedBox(height: 16),

            // Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => _showCustomerDetails(customer),
                  child: const Text('View Details'),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () => _showContactDialog(customer),
                  child: const Text('Contact'),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: () => _showDeleteConfirmation(customer),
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

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 20, color: AppTheme.textSecondary),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTheme.bodyText1.copyWith(
            fontWeight: FontWeight.w600,
            color: AppTheme.primaryColor,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: AppTheme.caption,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  void _showAddCustomerDialog() {
    final nameController = TextEditingController();
    final emailController = TextEditingController();
    final phoneController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add New Customer'),
        content: Column(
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
              controller: emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: phoneController,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.isNotEmpty &&
                  emailController.text.isNotEmpty &&
                  phoneController.text.isNotEmpty) {
                final newCustomer = User(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  name: nameController.text,
                  email: emailController.text,
                  phone: phoneController.text,
                );
                await _customerViewModel.addCustomer(newCustomer);
                setState(() {});
                Navigator.of(context).pop();
              }
            },
            child: const Text('Add Customer'),
          ),
        ],
      ),
    );
  }

  void _showCustomerDetails(User customer) {
    final visitHistory = _getCustomerVisitHistory(customer.id);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${customer.name} - Visit History'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: visitHistory.length,
            itemBuilder: (context, index) {
              final appointment = visitHistory[index];
              return ListTile(
                title: Text(_serviceViewModel.getServiceById(appointment.serviceId)?.name ?? 'Unknown Service'),
                subtitle: Text('${appointment.formattedDateTime} - ₱${appointment.totalPrice}'),
                trailing: _buildStatusChip(appointment.status),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showContactDialog(User customer) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Contact ${customer.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.email),
              title: const Text('Send Email'),
              onTap: () {
                // TODO: Implement email
                Navigator.of(context).pop();
              },
            ),
            ListTile(
              leading: const Icon(Icons.phone),
              title: const Text('Call'),
              onTap: () {
                // TODO: Implement call
                Navigator.of(context).pop();
              },
            ),
            ListTile(
              leading: const Icon(Icons.message),
              title: const Text('Send SMS'),
              onTap: () {
                // TODO: Implement SMS
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(User customer) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Customer'),
        content: Text('Are you sure you want to delete ${customer.name}? This will also delete all their appointment history.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              try {
                await _customerViewModel.deleteCustomer(customer.id);
                if (mounted) {
                  Navigator.of(context).pop();
                  
                  // Reload customers to refresh the list
                  await _customerViewModel.loadCustomers();
                  setState(() {});
                  
                  // Show success feedback
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Customer deleted successfully'),
                      backgroundColor: Colors.green,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to delete customer: $e'),
                      backgroundColor: Colors.red,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusChip(AppointmentStatus status) {
    Color color;
    String text;

    switch (status) {
      case AppointmentStatus.pending:
        color = Colors.orange;
        text = 'Pending';
        break;
      case AppointmentStatus.confirmed:
        color = AppTheme.primaryColor;
        text = 'Confirmed';
        break;
      case AppointmentStatus.completed:
        color = Colors.green;
        text = 'Completed';
        break;
      case AppointmentStatus.cancelled:
        color = Colors.red;
        text = 'Cancelled';
        break;
      default:
        color = Colors.grey;
        text = 'Unknown';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: AppTheme.caption.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  // Helper methods for mock data
  int _getCustomerVisitCount(String customerId) {
    return _appointments.where((apt) => apt.customerId == customerId).length;
  }

  int _getDaysSinceLastVisit(String customerId) {
    final lastVisit = _getLastVisitDate(customerId);
    if (lastVisit == null) return 999; // Never visited
    return DateTime.now().difference(lastVisit).inDays;
  }

  DateTime? _getLastVisitDate(String customerId) {
    final customerAppointments = _appointments
      .where((apt) => apt.customerId == customerId)
      .toList();
    if (customerAppointments.isEmpty) return null;
    customerAppointments.sort((a, b) => b.dateTime.compareTo(a.dateTime));
    return customerAppointments.first.dateTime;
  }

  double _getTotalSpent(String customerId) {
    return _appointments
        .where((apt) => apt.customerId == customerId)
        .fold(0.0, (sum, apt) => sum + apt.totalPrice);
  }

  List<String> _getPreferredServices(String customerId) {
    final serviceCounts = <String, int>{};
    final customerAppointments = _appointments.where((apt) => apt.customerId == customerId);

    for (final apt in customerAppointments) {
      serviceCounts[apt.serviceId] = (serviceCounts[apt.serviceId] ?? 0) + 1;
    }

    final sortedServices = serviceCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return sortedServices.take(3).map((e) => _serviceViewModel.getServiceById(e.key)?.name ?? 'Unknown Service').toList();
  }

  List<Appointment> _getCustomerVisitHistory(String customerId) {
    return _appointments
        .where((apt) => apt.customerId == customerId)
        .toList()
      ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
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

