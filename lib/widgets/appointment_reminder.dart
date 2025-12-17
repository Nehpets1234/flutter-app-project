import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import '../utils/theme.dart';
import '../models/appointment.dart';
import '../features/service/domain/entities/service.dart' as svc;
import '../features/staff/domain/entities/staff.dart' as stf;
import '../features/service/domain/repositories/service_repository.dart';
import '../features/staff/domain/repositories/staff_repository.dart';

class AppointmentReminder extends StatefulWidget {
  final Appointment appointment;
  final VoidCallback onReschedule;
  final VoidCallback onCancel;
  final VoidCallback onDismiss;

  const AppointmentReminder({
    super.key,
    required this.appointment,
    required this.onReschedule,
    required this.onCancel,
    required this.onDismiss,
  });
  @override
  State<AppointmentReminder> createState() => _AppointmentReminderState();
}

class _AppointmentReminderState extends State<AppointmentReminder> {
  svc.Service? _service;
  stf.Staff? _staff;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final serviceRepo = GetIt.instance.get<ServiceRepository>();
      final staffRepo = GetIt.instance.get<StaffRepository>();
      final s = await serviceRepo.getServiceById(widget.appointment.serviceId);
      stf.Staff? st;
      if (widget.appointment.staffId != null) {
        st = await staffRepo.getStaffById(widget.appointment.staffId!);
      }
      if (mounted) {
        setState(() {
          _service = s;
          _staff = st;
        });
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final service = _service;
    final staff = _staff;

    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: AppTheme.primaryGradient,
          borderRadius: BorderRadius.circular(AppTheme.borderRadius),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.notifications_active,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Appointment Reminder',
                        style: AppTheme.headline3.copyWith(color: Colors.white),
                      ),
                      Text(
                        'Tomorrow at ${widget.appointment.formattedTime}',
                        style: AppTheme.bodyText2.copyWith(
                          color: Colors.white.withOpacity(0.8),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: widget.onDismiss,
                  icon: const Icon(
                    Icons.close,
                    color: Colors.white,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Appointment Details Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                boxShadow: [AppTheme.softShadow],
              ),
              child: Column(
                children: [
                  // Service
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppTheme.primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.content_cut,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              service?.name ?? 'Unknown Service',
                              style: AppTheme.bodyText1.copyWith(fontWeight: FontWeight.w600),
                            ),
                            Text(
                              '${widget.appointment.duration} min • \$${widget.appointment.totalPrice}',
                              style: AppTheme.caption,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  if (staff != null) ...[
                    const SizedBox(height: 12),
                    const Divider(),
                    const SizedBox(height: 12),
                    Row(
                      children: [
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
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                staff.name,
                                  style: AppTheme.bodyText2.copyWith(fontWeight: FontWeight.w600),
                              ),
                              Text(
                                staff.specialty,
                                style: AppTheme.caption,
                              ),
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            const Icon(Icons.star, size: 14, color: Colors.amber),
                            const SizedBox(width: 4),
                            Text(
                              '${staff.rating}',
                              style: AppTheme.caption,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: widget.onReschedule,
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.white),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                      ),
                    ),
                    child: const Text('Reschedule'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: widget.onCancel,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppTheme.borderRadius),
                      ),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // Dismiss Button
            TextButton(
              onPressed: widget.onDismiss,
              style: TextButton.styleFrom(
                foregroundColor: Colors.white.withOpacity(0.8),
              ),
              child: const Text('Remind me later'),
            ),
          ],
        ),
      ),
    );
  }

  // Data loaded from Firestore via repositories; no local static data.
}

// Usage example:
// showDialog(
//   context: context,
//   builder: (context) => AppointmentReminder(
//     appointment: appointment,
//     onReschedule: () {
//       // Handle reschedule
//       Navigator.of(context).pop();
//     },
//     onCancel: () {
//       // Handle cancel
//       Navigator.of(context).pop();
//     },
//     onDismiss: () {
//       Navigator.of(context).pop();
//     },
//   ),
// );