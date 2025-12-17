import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/theme.dart';
import '../../features/appointment/domain/entities/appointment.dart' as domain_appointment;
import '../../features/service/domain/entities/service.dart';
import '../../features/staff/domain/entities/staff.dart';
import '../../features/user/domain/entities/user.dart';
import '../../features/appointment/presentation/admin_appointment_view_model.dart';
import '../../features/service/presentation/admin_service_view_model.dart';
import '../../features/staff/presentation/staff_view_model.dart';
import '../../features/user/presentation/customer_view_model.dart';
import '../../core/di/injection_container.dart';

class AdminAppointmentManagementScreen extends StatefulWidget {
  const AdminAppointmentManagementScreen({super.key});

  @override
  State<AdminAppointmentManagementScreen> createState() => _AdminAppointmentManagementScreenState();
}

class _AdminAppointmentManagementScreenState extends State<AdminAppointmentManagementScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late AdminAppointmentViewModel _appointmentViewModel;
  late AdminServiceViewModel _serviceViewModel;
  late StaffViewModel _staffViewModel;
  late CustomerViewModel _customerViewModel;
  String _selectedFilter = 'All';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    // Get the ViewModel from Provider instead of directly from getIt
    _appointmentViewModel = Provider.of<AdminAppointmentViewModel>(context, listen: false);
    _serviceViewModel = getIt<AdminServiceViewModel>();
    _staffViewModel = getIt<StaffViewModel>();
    _customerViewModel = getIt<CustomerViewModel>();
    _loadData();
    // Start real-time listening for appointments
    _appointmentViewModel.startListeningToAppointments();
  }

  Future<void> _loadData() async {
    await Future.wait([
      _appointmentViewModel.loadAppointments(),
      _serviceViewModel.loadServices(),
      _staffViewModel.loadStaff(),
      _customerViewModel.loadCustomers(),
    ]);
    setState(() {});
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Appointment Management', style: AppTheme.headline3),
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.primaryColor,
          unselectedLabelColor: AppTheme.textSecondary,
          indicatorColor: AppTheme.primaryColor,
          tabs: const [
            Tab(text: 'All'),
            Tab(text: 'This Week'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Enhanced Filter Section
          Container(
            margin: const EdgeInsets.all(16),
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
                  'Filter Appointments',
                  style: AppTheme.headline3,
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _buildFilterChip('All', _selectedFilter == 'All', () => setState(() => _selectedFilter = 'All')),
                    _buildFilterChip('Pending', _selectedFilter == 'Pending', () => setState(() => _selectedFilter = 'Pending')),
                    _buildFilterChip('Confirmed', _selectedFilter == 'Confirmed', () => setState(() => _selectedFilter = 'Confirmed')),
                    _buildFilterChip('Completed', _selectedFilter == 'Completed', () => setState(() => _selectedFilter = 'Completed')),
                    _buildFilterChip('Cancelled', _selectedFilter == 'Cancelled', () => setState(() => _selectedFilter = 'Cancelled')),
                    _buildFilterChip('Pending Reschedule', _selectedFilter == 'Pending Reschedule', () => setState(() => _selectedFilter = 'Pending Reschedule')),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.info_outline, size: 16, color: AppTheme.textSecondary),
                    const SizedBox(width: 8),
                    Text(
                      '${_getFilteredAppointments(_tabController.index == 0 ? 'all' : 'week').length} appointments found',
                      style: AppTheme.caption,
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Appointments List with Real-time Updates
          Expanded(
            child: Consumer<AdminAppointmentViewModel>(
              builder: (context, viewModel, _) {
                return TabBarView(
                  controller: _tabController,
                  children: [
                    _buildAppointmentsList(_getFilteredAppointments('all')),
                    _buildAppointmentsList(_getFilteredAppointments('week')),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<domain_appointment.Appointment> _getFilteredAppointments(String period) {
    List<domain_appointment.Appointment> appointments = List.from(_appointmentViewModel.appointments);

    // Filter by period
    final now = DateTime.now();
    switch (period) {
      case 'today':
        appointments = appointments.where((apt) =>
          apt.dateTime.year == now.year &&
          apt.dateTime.month == now.month &&
          apt.dateTime.day == now.day
        ).toList();
        break;
      case 'week':
        final weekStart = now.subtract(Duration(days: now.weekday - 1));
        final weekEnd = weekStart.add(const Duration(days: 6));
        appointments = appointments.where((apt) =>
          apt.dateTime.isAfter(weekStart.subtract(const Duration(days: 1))) &&
          apt.dateTime.isBefore(weekEnd.add(const Duration(days: 1)))
        ).toList();
        break;
    }

    // Filter by status
    if (_selectedFilter != 'All') {
      String statusFilter = _selectedFilter;
      if (_selectedFilter == 'Pending Reschedule') {
        statusFilter = 'pending_reschedule_approval';
      }
      appointments = appointments.where((apt) =>
        apt.status.toString().split('.').last.toLowerCase() == statusFilter.toLowerCase()
      ).toList();
    }

    return appointments;
  }

  Widget _buildAppointmentsList(List<domain_appointment.Appointment> appointments) {
    if (appointments.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.calendar_today,
              size: 64,
              color: AppTheme.textSecondary.withOpacity(0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'No appointments found',
              style: AppTheme.bodyText1.copyWith(color: AppTheme.textSecondary),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: appointments.length,
      itemBuilder: (context, index) {
        return _buildAppointmentCard(appointments[index]);
      },
    );
  }

  Widget _buildAppointmentCard(domain_appointment.Appointment appointment) {
    final isCancelled = appointment.status == domain_appointment.AppointmentStatus.cancelled;
    final service = isCancelled ? null : _getServiceById(appointment.serviceId);
    final staff = isCancelled ? null : (appointment.staffId != null ? _getStaffById(appointment.staffId!) : null);
    final customer = _getCustomerById(appointment.customerId);
    
    // Use stored names for cancelled appointments, otherwise lookup
    final serviceName = isCancelled 
        ? (appointment.serviceName ?? 'Unknown Service')
        : (service?.name ?? 'Unknown Service');
    final staffName = isCancelled 
        ? (appointment.staffName ?? 'Not assigned')
        : (staff?.name ?? 'Not assigned');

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
            // Header with customer and status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    customer?.name ?? 'Unknown Customer',
                    style: AppTheme.headline3.copyWith(fontSize: 18),
                  ),
                ),
                _buildStatusChip(appointment.status),
              ],
            ),

            const SizedBox(height: 12),

            // Service and Staff
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        serviceName,
                        style: AppTheme.bodyText1.copyWith(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        '${appointment.formattedDateTime} • ${appointment.duration} min',
                        style: AppTheme.caption,
                      ),
                    ],
                  ),
                ),
                if (staff != null) ...[
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppTheme.secondaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.person,
                      color: AppTheme.secondaryColor,
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    staffName,
                    style: AppTheme.bodyText2,
                  ),
                ] else if (staffName != 'Not assigned') ...[
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppTheme.secondaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.person,
                      color: AppTheme.secondaryColor,
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    staffName,
                    style: AppTheme.bodyText2,
                  ),
                ],
              ],
            ),

            const SizedBox(height: 12),

            // Price and Actions
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '₱${appointment.totalPrice}',
                  style: AppTheme.bodyText1.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryColor,
                  ),
                ),
                Row(
                  children: [
                    if (appointment.status == domain_appointment.AppointmentStatus.pending) ...[
                      TextButton(
                        onPressed: () => _updateAppointmentStatus(appointment, domain_appointment.AppointmentStatus.confirmed),
                        child: const Text('Accept'),
                      ),
                      const SizedBox(width: 8),
                    ] else if (appointment.status == domain_appointment.AppointmentStatus.pending_reschedule_approval) ...[
                      TextButton(
                        onPressed: () => _approveRescheduleRequest(appointment),
                        child: const Text('Approve Reschedule'),
                        style: TextButton.styleFrom(foregroundColor: Colors.green),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: () => _rejectRescheduleRequest(appointment),
                        child: const Text('Reject'),
                        style: TextButton.styleFrom(foregroundColor: Colors.red),
                      ),
                      const SizedBox(width: 8),
                    ],
                    PopupMenuButton<String>(
                      onSelected: (value) => _handleAppointmentAction(appointment, value),
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'edit',
                          child: Text('Edit Details'),
                        ),
                        const PopupMenuItem(
                          value: 'reschedule',
                          child: Text('Reschedule'),
                        ),
                        const PopupMenuItem(
                          value: 'cancel',
                          child: Text('Cancel'),
                        ),
                        const PopupMenuItem(
                          value: 'complete',
                          child: Text('Mark Complete'),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Text('Delete Appointment'),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, bool isSelected, VoidCallback onTap) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onTap(),
      backgroundColor: Colors.white,
      selectedColor: _getStatusColor(label).withOpacity(0.1),
      checkmarkColor: _getStatusColor(label),
      labelStyle: TextStyle(
        color: isSelected ? _getStatusColor(label) : AppTheme.textSecondary,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isSelected ? _getStatusColor(label).withOpacity(0.3) : Colors.grey.withOpacity(0.3),
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Pending':
        return Colors.orange;
      case 'Confirmed':
        return AppTheme.primaryColor;
      case 'Completed':
        return Colors.green;
      case 'Cancelled':
        return Colors.red;
      case 'Pending Reschedule Approval':
        return Colors.blue;
      default:
        return AppTheme.primaryColor;
    }
  }

  Widget _buildStatusChip(domain_appointment.AppointmentStatus status) {
    Color color;
    String text;

    switch (status) {
      case domain_appointment.AppointmentStatus.pending:
        color = Colors.orange;
        text = 'Pending';
        break;
      case domain_appointment.AppointmentStatus.confirmed:
        color = AppTheme.primaryColor;
        text = 'Confirmed';
        break;
      case domain_appointment.AppointmentStatus.inProgress:
        color = AppTheme.secondaryColor;
        text = 'In Progress';
        break;
      case domain_appointment.AppointmentStatus.completed:
        color = Colors.green;
        text = 'Completed';
        break;
      case domain_appointment.AppointmentStatus.cancelled:
        color = Colors.red;
        text = 'Cancelled';
        break;
      case domain_appointment.AppointmentStatus.pending_reschedule_approval:
        color = Colors.blue;
        text = 'Pending Reschedule';
        break;
      default:
        color = Colors.grey;
        text = status.toString().split('.').last.replaceAll('_', ' ').replaceAll('approval', '').trim();
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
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

  Future<void> _updateAppointmentStatus(domain_appointment.Appointment appointment, domain_appointment.AppointmentStatus newStatus) async {
    try {
      await _appointmentViewModel.updateAppointmentStatus(appointment.id, newStatus);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Appointment ${newStatus.toString().split('.').last.toUpperCase()}'),
            backgroundColor: _getStatusColor(newStatus.toString().split('.').last),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    }
  }

  void _handleAppointmentAction(domain_appointment.Appointment appointment, String action) async {
    switch (action) {
      case 'edit':
        _showEditDialog(appointment);
        break;
      case 'reschedule':
        _showRescheduleDialog(appointment);
        break;
      case 'cancel':
        _showCancelDialog(appointment);
        break;
      case 'delete':
        final confirm = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Delete Appointment'),
            content: const Text('Are you sure you want to permanently delete this appointment?'),
            actions: [
              TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('No')),
              TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Yes', style: TextStyle(color: Colors.red))),
            ],
          ),
        );

        if (confirm == true) {
          try {
            final success = await _appointmentViewModel.deleteAppointment(appointment.id);
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(success ? 'Appointment deleted' : 'Failed to delete appointment'),
                  backgroundColor: success ? Colors.green : Colors.red,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Failed to delete: $e'),
                  backgroundColor: Colors.red,
                ),
              );
            }
          }
        }
        break;
      case 'complete':
        _updateAppointmentStatus(appointment, domain_appointment.AppointmentStatus.completed);
        break;
    }
  }

  void _showEditDialog(domain_appointment.Appointment appointment) {
    final notesController = TextEditingController(text: appointment.notes ?? '');
    final isCancelled = appointment.status == domain_appointment.AppointmentStatus.cancelled;
    
    // Use stored names for cancelled appointments
    final serviceName = isCancelled 
        ? (appointment.serviceName ?? 'Unknown Service')
        : (_getServiceById(appointment.serviceId)?.name ?? 'Unknown Service');
    final staffName = isCancelled 
        ? (appointment.staffName ?? 'Not assigned')
        : (_getStaffById(appointment.staffId ?? '')?.name ?? 'Not assigned');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Appointment'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Service', serviceName),
              const SizedBox(height: 12),
              _buildDetailRow('Date & Time', appointment.formattedDateTime),
              const SizedBox(height: 12),
              _buildDetailRow('Duration', '${appointment.duration} minutes'),
              const SizedBox(height: 12),
              _buildDetailRow('Price', '₱${appointment.totalPrice}'),
              const SizedBox(height: 12),
              _buildDetailRow('Stylist', staffName),
              const SizedBox(height: 16),
              TextField(
                controller: notesController,
                decoration: InputDecoration(
                  labelText: 'Notes',
                  hintText: 'Add any additional notes',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                maxLines: 3,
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
              Navigator.of(context).pop();
              appointment.copyWith(
                notes: notesController.text,
              );
              // Update appointment notes
              try {
                final updatedAppointment = appointment.copyWith(notes: notesController.text);
                await _appointmentViewModel.updateAppointment(updatedAppointment);
                
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Appointment updated successfully!'),
                      backgroundColor: Colors.green,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                      ),
                    ),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to update: $e'),
                      backgroundColor: Colors.red,
                      behavior: SnackBarBehavior.floating,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  );
                }
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showRescheduleDialog(domain_appointment.Appointment appointment) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reschedule Appointment'),
        content: const Text('Select a new date and time for this appointment.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => _pickRescheduleDateTimeAdmin(appointment),
            child: const Text('Pick Date & Time'),
          ),
        ],
      ),
    );
  }

  Future<void> _pickRescheduleDateTimeAdmin(domain_appointment.Appointment appointment) async {
    Navigator.of(context).pop();

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: appointment.dateTime.add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );

    if (selectedDate != null) {
      if (!mounted) return;
      final selectedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(appointment.dateTime),
      );

      if (selectedTime != null) {
        final newDateTime = DateTime(
          selectedDate.year,
          selectedDate.month,
          selectedDate.day,
          selectedTime.hour,
          selectedTime.minute,
        );

        try {
          final updatedAppointment = appointment.copyWith(dateTime: newDateTime);
          await _appointmentViewModel.updateAppointment(updatedAppointment);

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Appointment rescheduled successfully!'),
                backgroundColor: Colors.green,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(10)),
                ),
              ),
            );
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Failed to reschedule: $e'),
                backgroundColor: Colors.red,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            );
          }
        }
      }
    }
  }

  void _showCancelDialog(domain_appointment.Appointment appointment) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Appointment'),
        content: const Text('Are you sure you want to cancel this appointment?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () {
              _updateAppointmentStatus(appointment, domain_appointment.AppointmentStatus.cancelled);
              Navigator.of(context).pop();
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );
  }

  Service? _getServiceById(String id) {
    return _serviceViewModel.services.where((service) => service.id == id).firstOrNull;
  }

  Staff? _getStaffById(String id) {
    return _staffViewModel.staff.where((staff) => staff.id == id).firstOrNull;
  }

  User? _getCustomerById(String id) {
    return _customerViewModel.customers.where((customer) => customer.id == id).firstOrNull;
  }

  Widget _buildDetailRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  void _approveRescheduleRequest(domain_appointment.Appointment appointment) async {
    try {
      _updateAppointmentStatus(appointment, domain_appointment.AppointmentStatus.confirmed);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Reschedule request approved!'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to approve reschedule: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _rejectRescheduleRequest(domain_appointment.Appointment appointment) async {
    try {
      // Revert to previous confirmed status
      _updateAppointmentStatus(appointment, domain_appointment.AppointmentStatus.confirmed);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Reschedule request rejected!'),
            backgroundColor: Colors.orange,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to reject reschedule: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _approveCancellationRequest(domain_appointment.Appointment appointment) async {
    try {
      _updateAppointmentStatus(appointment, domain_appointment.AppointmentStatus.cancelled);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cancellation request approved!'),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to approve cancellation: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _rejectCancellationRequest(domain_appointment.Appointment appointment) async {
    try {
      // Revert to confirmed status
      _updateAppointmentStatus(appointment, domain_appointment.AppointmentStatus.confirmed);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cancellation request rejected!'),
            backgroundColor: Colors.orange,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to reject cancellation: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}

// Mock data - commented out since we're using real data now
// final _mockAppointments = [
//   domain_appointment.Appointment(
//     id: '1',
//     customerId: 'user1',
//     serviceId: '1',
//     staffId: '1',
//     dateTime: DateTime.now().add(const Duration(hours: 2)),
//     duration: 45,
//     totalPrice: 35.0,
//     status: domain_appointment.AppointmentStatus.pending,
//   ),
//   domain_appointment.Appointment(
//     id: '2',
//     customerId: 'user2',
//     serviceId: '3',
//     staffId: '2',
//     dateTime: DateTime.now().add(const Duration(hours: 4)),
//     duration: 30,
//     totalPrice: 20.0,
//     status: domain_appointment.AppointmentStatus.confirmed,
//   ),
//   domain_appointment.Appointment(
//     id: '3',
//     customerId: 'user3',
//     serviceId: '2',
//     staffId: '1',
//     dateTime: DateTime.now().add(const Duration(days: 1)),
//     duration: 120,
//     totalPrice: 85.0,
//     status: domain_appointment.AppointmentStatus.confirmed,
//   ),
//   domain_appointment.Appointment(
//     id: '4',
//     customerId: 'user1',
//     serviceId: '4',
//     staffId: '3',
//     dateTime: DateTime.now().subtract(const Duration(days: 1)),
//     duration: 60,
//     totalPrice: 55.0,
//     status: domain_appointment.AppointmentStatus.completed,
//   ),
// ];

// Mock data removed - now using real data from view models