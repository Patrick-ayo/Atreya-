import 'package:flutter/material.dart';
import '../shared/app_colors.dart';
import '../shared/responsive.dart';
import 'appointments.dart';

class HomeDashboardScreen extends StatelessWidget {
  const HomeDashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);

    // Quick glance data for Home
    final nextAppointment = _UpcomingAppt(
      hospital: 'Kerala Ayurveda Centre',
      doctor: 'Dr. Priya Sharma',
      dateTime: DateTime.now().add(const Duration(days: 1, hours: 2)),
    );
    final therapyQuick = const _TherapyQuick(total: 3, completed: 1, missed: 1, upcoming: 1);

    return Scaffold(
      backgroundColor: AppColors.pureWhite,
      appBar: AppBar(
        title: const Text('Ayurveda Health'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NotificationsScreen()),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.forestGreen, AppColors.mediumGreen],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Welcome back!', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w500)),
                  const Text('How are you feeling today?', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.forestGreen,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Quick Health Check'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Upcoming appointment quick card
            _UpcomingAppointmentCard(appt: nextAppointment),
            const SizedBox(height: 12),

            // Therapy quick status row
            _TherapyQuickRow(quick: therapyQuick),

            const SizedBox(height: 24),
            const Text('Quick Actions', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textDark)),
            const SizedBox(height: 16),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: isTablet ? 3 : 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.2,
              children: [
                _QuickActionCard(
                  title: 'Book Appointment',
                  icon: Icons.calendar_month,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => AppointmentsScreen()),
                  ),
                ),
                _QuickActionCard(title: 'Find Hospital', icon: Icons.local_hospital, onTap: () {}),
                _QuickActionCard(
                  title: 'Scan Prescription',
                  icon: Icons.camera_alt,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PrescriptionScannerScreen())),
                ),
                _QuickActionCard(
                  title: 'Emergency',
                  icon: Icons.emergency,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const EmergencyScreen())),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  const _QuickActionCard({required this.title, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.pureWhite,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 2)),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(color: AppColors.veryLightGreen, borderRadius: BorderRadius.circular(24)),
              child: Icon(icon, color: AppColors.forestGreen, size: 24),
            ),
            const SizedBox(height: 12),
            Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textDark)),
          ],
        ),
      ),
    );
  }
}

// Upcoming appointment quick card
class _UpcomingAppt {
  final String hospital;
  final String doctor;
  final DateTime dateTime;
  _UpcomingAppt({required this.hospital, required this.doctor, required this.dateTime});
}

class _UpcomingAppointmentCard extends StatelessWidget {
  final _UpcomingAppt appt;
  const _UpcomingAppointmentCard({required this.appt});

  @override
  Widget build(BuildContext context) {
    String two(int n) => n.toString().padLeft(2, '0');
    final d = appt.dateTime;
    final dateStr = '${two(d.day)}/${two(d.month)}/${d.year}';
    final timeStr = '${(d.hour % 12 == 0 ? 12 : d.hour % 12)}:${two(d.minute)} ${d.hour >= 12 ? 'PM' : 'AM'}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.softGreenTint,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.veryLightGreen),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: Colors.orange[50], borderRadius: BorderRadius.circular(20), border: Border.all(color: Colors.orange[200]!)),
            child: Icon(Icons.event_available, color: Colors.orange[700], size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Upcoming appointment', style: TextStyle(fontSize: 13, color: AppColors.textGray)),
              Text('${appt.hospital} • ${appt.doctor}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textDark)),
              const SizedBox(height: 2),
              Text('$dateStr • $timeStr', style: const TextStyle(fontSize: 12, color: AppColors.textGray)),
            ]),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(color: Colors.orange[700], borderRadius: BorderRadius.circular(16)),
            child: const Text('Soon', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

// Therapy quick glance
class _TherapyQuick {
  final int total;
  final int completed; // green
  final int missed; // red
  final int upcoming; // orange
  const _TherapyQuick({required this.total, this.completed = 0, this.missed = 0, this.upcoming = 0});
}

class _TherapyQuickRow extends StatelessWidget {
  final _TherapyQuick quick;
  const _TherapyQuickRow({required this.quick});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.lightCream,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.veryLightGreen),
      ),
      child: Row(
        children: [
          const Icon(Icons.healing, color: AppColors.forestGreen),
          const SizedBox(width: 8),
          const Expanded(
            child: Text('Therapy progress', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textDark)),
          ),
          _StatusSquares(total: quick.total, completed: quick.completed, missed: quick.missed, upcoming: quick.upcoming),
        ],
      ),
    );
  }
}

class _StatusSquares extends StatelessWidget {
  final int total;
  final int completed;
  final int missed;
  final int upcoming;
  const _StatusSquares({required this.total, required this.completed, required this.missed, required this.upcoming});

  @override
  Widget build(BuildContext context) {
    final boxes = <Widget>[];
    for (int i = 0; i < total; i++) {
      Color c;
      if (i < completed) {
        c = AppColors.forestGreen;
      } else if (i < completed + missed) {
        c = Colors.red[600]!;
      } else if (i < completed + missed + upcoming) {
        c = Colors.orange[700]!;
      } else {
        c = AppColors.veryLightGreen;
      }
      boxes.add(Container(width: 16, height: 16, margin: const EdgeInsets.only(left: 4), decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(3))));
    }
    return Row(children: boxes);
  }
}

class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Emergency & Support'), backgroundColor: Colors.red[600]),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: Colors.red[50], borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.red[200]!)),
            child: Column(children: [
              Icon(Icons.emergency, size: 48, color: Colors.red[600]),
              const SizedBox(height: 12),
              const Text('Emergency Services', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.red)),
              const SizedBox(height: 8),
              const Text('In case of medical emergency, call immediately', style: TextStyle(color: Colors.red), textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.phone),
                label: const Text('Call 108'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red[600], foregroundColor: Colors.white, minimumSize: const Size(150, 48)),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final notifications = const [
      _NotificationItem(title: 'Appointment Reminder', message: 'You have an appointment tomorrow at 10:00 AM', time: '2 hours ago', icon: Icons.calendar_today, color: AppColors.forestGreen, isRead: false),
      _NotificationItem(title: 'Medicine Reminder', message: 'Time to take your Triphala Churna', time: '4 hours ago', icon: Icons.medication, color: AppColors.mediumGreen, isRead: true),
      _NotificationItem(title: 'Health Tip', message: 'Start your day with warm water and lemon', time: '1 day ago', icon: Icons.tips_and_updates, color: AppColors.lightGreen, isRead: true),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: notifications.length,
        itemBuilder: (_, i) => notifications[i],
      ),
    );
  }
}

class _NotificationItem extends StatelessWidget {
  final String title;
  final String message;
  final String time;
  final IconData icon;
  final Color color;
  final bool isRead;
  const _NotificationItem({
    required this.title,
    required this.message,
    required this.time,
    required this.icon,
    required this.color,
    required this.isRead,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isRead ? AppColors.pureWhite : AppColors.softGreenTint,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isRead ? AppColors.veryLightGreen : AppColors.lightGreen.withOpacity(0.3)),
      ),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: TextStyle(fontSize: 16, fontWeight: isRead ? FontWeight.normal : FontWeight.w600, color: AppColors.textDark)),
        subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
          SizedBox(height: 4),
          // message and time will be provided via the list tile builder
        ]),
        trailing: isRead
            ? null
            : Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.forestGreen, shape: BoxShape.circle)),
      ),
    );
  }
}

class PrescriptionScannerScreen extends StatelessWidget {
  const PrescriptionScannerScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan Prescription')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.camera_alt, size: 64, color: AppColors.forestGreen),
            SizedBox(height: 16),
            Text('Scanning functionality placeholder', style: TextStyle(color: AppColors.textGray)),
          ],
        ),
      ),
    );
  }
}
