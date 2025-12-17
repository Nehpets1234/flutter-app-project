import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../utils/theme.dart';
import '../../features/appointment/domain/entities/appointment.dart';
import '../../features/service/domain/entities/service.dart';
import '../../features/staff/domain/entities/staff.dart';
import '../../providers/auth_provider.dart';
import '../../features/appointment/presentation/user_appointment_view_model.dart';
import 'package:get_it/get_it.dart';
import '../../features/service/presentation/admin_service_view_model.dart';
import '../../features/staff/presentation/staff_view_model.dart';

class AppointmentOverviewScreen extends StatefulWidget {
  const AppointmentOverviewScreen({super.key});

  @override
  State<AppointmentOverviewScreen> createState() => _AppointmentOverviewScreenState();
}

class _AppointmentOverviewScreenState extends State<AppointmentOverviewScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  late UserAppointmentViewModel _appointmentViewModel;
  late AdminServiceViewModel _serviceViewModel;
  late StaffViewModel _staffViewModel;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    
    final getIt = GetIt.instance;
    _appointmentViewModel = getIt<UserAppointmentViewModel>();
    _serviceViewModel = getIt<AdminServiceViewModel>();
    _staffViewModel = getIt<StaffViewModel>();
    
    _loadData();
  }

  Future<void> _loadData() async {
    final authProvider = context.read<AuthProvider>();
    final userId = authProvider.currentUser?.id;

    if (userId != null) {
      // Load user appointments
      await _appointmentViewModel.startListeningToAppointments(userId);
      // Load static data for service/staff lookup
      await _serviceViewModel.loadServices();
      await _staffViewModel.loadStaff();
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    // Real-time listeners are now managed globally by AuthProvider
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('My Appointments', style: AppTheme.headline3),
        backgroundColor: Colors.white,
        foregroundColor: AppTheme.textPrimary,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.primaryColor,
          unselectedLabelColor: AppTheme.textSecondary,
          indicatorColor: AppTheme.primaryColor,
          tabs: const [
            Tab(text: 'Upcoming'),
            Tab(text: 'Past'),
          ],
        ),
      ),
      body: ListenableBuilder(
        listenable: _appointmentViewModel,
        builder: (context, _) {
          return TabBarView(
            controller: _tabController,
            children: [
              _buildAppointmentsList(_appointmentViewModel.getUpcomingAppointments()),
              _buildAppointmentsList(_appointmentViewModel.getPastAppointments()),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAppointmentsList(List<Appointment> appointments) {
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
        final appointment = appointments[index];
        return _buildAppointmentCard(appointment);
      },
    );
  }

  Widget _buildAppointmentCard(Appointment appointment) {
    final isCancelled = appointment.status == AppointmentStatus.cancelled;
    
    // For cancelled appointments, use stored service/staff names; otherwise lookup from view models
    final serviceName = isCancelled 
        ? (appointment.serviceName ?? 'Unknown Service')
        : (_getServiceById(appointment.serviceId)?.name ?? 'Unknown Service');
    
    final staff = isCancelled 
        ? null // Don't lookup staff for cancelled appointments
        : (appointment.staffId != null ? _getStaffById(appointment.staffId!) : null);
    
    final staffName = isCancelled 
        ? appointment.staffName
        : staff?.name;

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
            // Service and Status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    serviceName,
                    style: AppTheme.headline3.copyWith(fontSize: 18),
                  ),
                ),
                _buildStatusChip(appointment.status),
              ],
            ),
            const SizedBox(height: 8),

            // Date and Time
            Row(
              children: [
                Icon(Icons.calendar_today, size: 16, color: AppTheme.textSecondary),
                const SizedBox(width: 8),
                Text(
                  appointment.formattedDateTime,
                  style: AppTheme.bodyText2,
                ),
              ],
            ),
            const SizedBox(height: 4),

            // Duration and Price
            Row(
              children: [
                Icon(Icons.access_time, size: 16, color: AppTheme.textSecondary),
                const SizedBox(width: 8),
                Text(
                  '${appointment.duration} min',
                  style: AppTheme.bodyText2,
                ),
                const SizedBox(width: 16),
                Icon(Icons.payments, size: 16, color: AppTheme.textSecondary),
                const SizedBox(width: 8),
                Text(
                  '₱${appointment.totalPrice}',
                  style: AppTheme.bodyText2,
                ),
              ],
            ),

            // Staff
            if (staffName != null && staffName.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: AppTheme.secondaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.person,
                      size: 16,
                      color: AppTheme.secondaryColor,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    staffName,
                    style: AppTheme.bodyText2,
                  ),
                  // Show rating only for non-cancelled appointments where staff object is available
                  if (staff != null) ...[
                    const SizedBox(width: 8),
                    Row(
                      children: [
                        const Icon(Icons.star, size: 12, color: Colors.amber),
                        const SizedBox(width: 2),
                        Text(
                          '${staff.rating}',
                          style: AppTheme.caption,
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ],

            // Notes
            if (appointment.notes != null && appointment.notes!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.notes, size: 16, color: AppTheme.textSecondary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      appointment.notes!,
                      style: AppTheme.caption,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],

            // Action Buttons
            const SizedBox(height: 16),
            _buildActionButtons(appointment),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(Appointment appointment) {
    final isPending = appointment.status == AppointmentStatus.pending;
    final isConfirmed = appointment.status == AppointmentStatus.confirmed;
    final isCompleted = appointment.status == AppointmentStatus.completed;
    final isCancelled = appointment.status == AppointmentStatus.cancelled;

    // For past appointments or completed/cancelled
    if (appointment.dateTime.isBefore(DateTime.now()) || isCompleted || isCancelled) {
      return Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => _showDetailsDialog(appointment),
              icon: const Icon(Icons.info_outline),
              label: const Text('View Details'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => _showDeleteDialog(appointment),
              icon: const Icon(Icons.delete_outline),
              label: const Text('Delete'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
              ),
            ),
          ),
        ],
      );
    }

    // For upcoming appointments
    return Row(
      children: [
        if (isPending || isConfirmed) ...[
          Expanded(
            child: OutlinedButton(
              onPressed: () => _showRescheduleDialog(appointment),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppTheme.primaryColor),
                foregroundColor: AppTheme.primaryColor,
              ),
              child: const Text('Reschedule'),
            ),
          ),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: ElevatedButton(
            onPressed: () => _showCancelDialog(appointment),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Cancel'),
          ),
        ),
      ],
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
      case AppointmentStatus.inProgress:
        color = AppTheme.secondaryColor;
        text = 'In Progress';
        break;
      case AppointmentStatus.completed:
        color = Colors.green;
        text = 'Completed';
        break;
      case AppointmentStatus.cancelled:
        color = Colors.red;
        text = 'Cancelled';
        break;
      case AppointmentStatus.pending_reschedule_approval:
        color = Colors.blue;
        text = 'Pending Reschedule';
        break;
      case AppointmentStatus.pending_cancellation_approval:
        color = Colors.purple;
        text = 'Pending Cancellation';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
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

  void _showDetailsDialog(Appointment appointment) {
    final isCancelled = appointment.status == AppointmentStatus.cancelled;
    
    // For cancelled appointments, use stored names; otherwise lookup
    final serviceName = isCancelled 
        ? (appointment.serviceName ?? 'Unknown Service')
        : (_getServiceById(appointment.serviceId)?.name ?? 'Unknown Service');
    
    final staff = isCancelled 
        ? null 
        : (appointment.staffId != null ? _getStaffById(appointment.staffId!) : null);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Appointment Details'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDetailRow('Service', serviceName),
              const SizedBox(height: 8),
              _buildDetailRow('Date & Time', appointment.formattedDateTime),
              const SizedBox(height: 8),
              _buildDetailRow('Duration', '${appointment.duration} minutes'),
              const SizedBox(height: 8),
              _buildDetailRow('Price', '₱${appointment.totalPrice}'),
              if (isCancelled && appointment.staffName != null && appointment.staffName!.isNotEmpty) ...[
                const SizedBox(height: 8),
                _buildDetailRow('Stylist', appointment.staffName!),
              ] else if (staff != null) ...[
                const SizedBox(height: 8),
                _buildDetailRow('Stylist', staff.name),
              ],
              if (appointment.notes != null && appointment.notes!.isNotEmpty) ...[
                const SizedBox(height: 8),
                _buildDetailRow('Notes', appointment.notes!),
              ],
            ],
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

  void _showRescheduleDialog(Appointment appointment) {
    final authProvider = context.read<AuthProvider>();
    final userId = authProvider.currentUser?.id;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reschedule Appointment'),
        content: const Text('Select a new date and time for your appointment.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => _pickRescheduleDateTime(appointment, userId),
            child: const Text('Pick Date & Time'),
          ),
        ],
      ),
    );
  }

  Future<void> _pickRescheduleDateTime(Appointment appointment, String? userId) async {
    Navigator.of(context).pop(); // Close dialog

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

        if (userId != null) {
          final success = await _appointmentViewModel.rescheduleAppointment(
            appointment.id,
            newDateTime,
            userId,
          );

          if (!mounted) return;
          if (success) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Reschedule request submitted and pending admin approval.')),
            );
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Failed to reschedule appointment')),
            );
          }
        }
      }
    }
  }

  void _showCancelDialog(Appointment appointment) {
    final authProvider = context.read<AuthProvider>();
    final userId = authProvider.currentUser?.id;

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
            onPressed: () async {
              Navigator.of(context).pop();

              if (userId != null) {
                final success = await _appointmentViewModel.cancelAppointment(
                  appointment.id,
                  userId,
                );

                if (!mounted) return;
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Appointment cancelled successfully!')),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Failed to cancel appointment')),
                  );
                }
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(Appointment appointment) {
    final authProvider = context.read<AuthProvider>();
    final userId = authProvider.currentUser?.id;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Appointment'),
        content: const Text('Are you sure you want to delete this appointment from your history? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();

              if (userId != null) {
                final success = await _appointmentViewModel.deleteAppointment(
                  appointment.id,
                  userId,
                );

                if (!mounted) return;
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Appointment deleted successfully!')),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Failed to delete appointment')),
                  );
                }
              }
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Yes, Delete'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTheme.caption.copyWith(
            color: AppTheme.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTheme.bodyText2,
        ),
      ],
    );
  }

  Service? _getServiceById(String id) {
    try {
      return _serviceViewModel.services.firstWhere((service) => service.id == id);
    } catch (e) {
      return null;
    }
  }

  Staff? _getStaffById(String id) {
    try {
      return _staffViewModel.staff.firstWhere((staff) => staff.id == id);
    } catch (e) {
      return null;
    }
  }
}