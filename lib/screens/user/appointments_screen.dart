import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../services/auth_service.dart';
import '../../services/appointment_service.dart';
import '../../models/appointment_model.dart';
import '../../services/lawyer_service.dart';
import '../../models/lawyer_model.dart';

class AppointmentsScreen extends StatelessWidget {
  const AppointmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Provider.of<AuthService>(context);
    final userId = authService.currentUser!.id;

    return StreamBuilder<List<AppointmentModel>>(
      stream: AppointmentService().getUserAppointments(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }
        if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(child: Text('No appointments yet'));
        }

        final appointments = snapshot.data!;
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: appointments.length,
          itemBuilder: (context, index) {
            final appointment = appointments[index];
            return FutureBuilder<LawyerModel?>(
              future: LawyerService().getLawyerById(appointment.lawyerId),
              builder: (context, lawyerSnapshot) {
                final lawyer = lawyerSnapshot.data;
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              lawyer?.name ?? 'Lawyer',
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            _buildStatusChip(appointment.status),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text('Type: ${appointment.type.toUpperCase()}'),
                        Text(
                          'Requested: ${DateFormat('yyyy-MM-dd HH:mm').format(appointment.requestedDate)}',
                        ),
                        if (appointment.scheduledDate != null)
                          Text(
                            'Scheduled: ${DateFormat('yyyy-MM-dd HH:mm').format(appointment.scheduledDate!)}',
                          ),
                        if (appointment.location != null)
                          Text('Location: ${appointment.location}'),
                        if (appointment.googleMeetLink != null) ...[
                          const SizedBox(height: 8),
                          ElevatedButton.icon(
                            onPressed: () async {
                              final uri = Uri.parse(appointment.googleMeetLink!);
                              if (await canLaunchUrl(uri)) {
                                await launchUrl(uri, mode: LaunchMode.externalApplication);
                              }
                            },
                            icon: const Icon(Icons.video_call),
                            label: const Text('Join Meeting'),
                          ),
                        ],
                        if (appointment.notes != null) ...[
                          const SizedBox(height: 8),
                          Text('Notes: ${appointment.notes}'),
                        ],
                      ],
                    ),
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    switch (status) {
      case 'accepted':
        color = Colors.green;
        break;
      case 'rejected':
        color = Colors.red;
        break;
      case 'pending':
        color = Colors.orange;
        break;
      default:
        color = Colors.grey;
    }
    return Chip(
      label: Text(status.toUpperCase()),
      backgroundColor: color.withOpacity(0.2),
      labelStyle: TextStyle(color: color, fontWeight: FontWeight.bold),
    );
  }
}

