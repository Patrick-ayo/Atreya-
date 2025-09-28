import 'package:flutter/material.dart';
import '../shared/app_colors.dart';

enum _ChipKind { normal, warning }

class AppointmentOverviewScreen extends StatelessWidget {
  final AppointmentOverview data;
  const AppointmentOverviewScreen({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Appointment Overview'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download),
            tooltip: 'Download Slip',
            onPressed: () => _downloadSlip(context),
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _overviewCard(context),
            const SizedBox(height: 16),
            _section('Patient Information', _patientInfo()),
            const SizedBox(height: 16),
            _section('Medical Context', _medicalContext()),
            const SizedBox(height: 16),
            _section('Appointment Logistics', _logistics(context)),
            const SizedBox(height: 16),
            _actions(context),
            const SizedBox(height: 16),
            _section('Additional', _additional(context)),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // Top overview card
  Widget _overviewCard(BuildContext context) {
    final statusStyle = _statusStyle(data.status);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.softGreenTint,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.veryLightGreen),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: statusStyle.background,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: statusStyle.border),
                ),
                child: Row(children: [
                  Icon(statusStyle.icon, color: statusStyle.foreground, size: 16),
                  const SizedBox(width: 6),
                  Text(data.status.label, style: TextStyle(color: statusStyle.foreground, fontWeight: FontWeight.w600)),
                ]),
              ),
              const Spacer(),
              Text('ID: ${data.appointmentId}', style: const TextStyle(color: AppColors.textGray, fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: AppColors.forestGreen.withOpacity(0.1),
                child: Text(_initials(data.doctorName), style: const TextStyle(color: AppColors.forestGreen, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(data.doctorName, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textDark)),
                    const SizedBox(height: 4),
                    Text('${data.department} • ${data.appointmentType}', style: const TextStyle(color: AppColors.textGray)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.event, size: 16, color: AppColors.forestGreen),
                        const SizedBox(width: 6),
                        Text(_formatDateTime(data.dateTime), style: const TextStyle(color: AppColors.textDark)),
                      ],
                    )
                  ],
                ),
              )
            ],
          ),
        ],
      ),
    );
  }

  // Sections
  Widget _section(String title, Widget child) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark)),
        const SizedBox(height: 8),
        child,
      ],
    );
  }

  Widget _patientInfo() {
    final p = data.patientInfo;
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _rowTile(Icons.person, 'Name', p.name),
          const SizedBox(height: 8),
          _rowTile(Icons.badge, 'Patient ID', p.patientId),
          const SizedBox(height: 8),
          _rowTile(Icons.wc, 'Age • Gender', '${p.age} • ${p.gender}'),
          const SizedBox(height: 8),
          _rowTile(Icons.phone, 'Contact', p.contact),
          if (p.emergencyContact != null) ...[
            const SizedBox(height: 8),
            _rowTile(Icons.contact_phone, 'Emergency', p.emergencyContact!),
          ]
        ],
      ),
    );
  }

  Widget _medicalContext() {
    final m = data.medicalContext;
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label('Chief Complaint'),
          _text(m.chiefComplaint),
          const SizedBox(height: 10),
          if (m.previousVisitSummary != null) ...[
            _label('Previous Visit Summary'),
            _text(m.previousVisitSummary!),
            const SizedBox(height: 10),
          ],
          if (m.historyHighlights.isNotEmpty) ...[
            _label('Relevant Medical History'),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: m.historyHighlights.map((e) => _chip(e)).toList(),
            ),
            const SizedBox(height: 10),
          ],
          if (m.currentMedications.isNotEmpty) ...[
            _label('Current Medications'),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: m.currentMedications.map((e) => _chip(e)).toList(),
            ),
            const SizedBox(height: 10),
          ],
          if (m.allergies.isNotEmpty) ...[
            _label('Allergies'),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: m.allergies.map((e) => _chip(e, kind: _ChipKind.warning)).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _logistics(BuildContext context) {
    final l = data.logistics;
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _rowTile(Icons.location_on, 'Location', l.locationAddress),
          const SizedBox(height: 8),
          if (l.roomNumber != null) ...[
            _rowTile(Icons.meeting_room, 'Room/Chamber', l.roomNumber!),
            const SizedBox(height: 8),
          ],
          _rowTile(Icons.timer, 'Estimated Duration', l.estimatedDuration),
          const SizedBox(height: 8),
          _rowTile(Icons.attach_money, 'Consultation Fee', l.consultationFee),
          const SizedBox(height: 8),
          _rowTile(Icons.payment, 'Payment Status', l.paymentStatus),
          if (l.insuranceInfo != null) ...[
            const SizedBox(height: 8),
            _rowTile(Icons.policy, 'Insurance', l.insuranceInfo!),
          ]
        ],
      ),
    );
  }

  Widget _actions(BuildContext context) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _actionBtn(Icons.schedule, 'Reschedule', () => _reschedule(context)),
              _actionBtn(Icons.cancel, 'Cancel', () => _cancel(context)),
              _actionBtn(Icons.event_available, 'Add to Calendar', () => _addToCalendar(context)),
              _actionBtn(Icons.map, 'Get Directions', () => _getDirections(context)),
              _actionBtn(Icons.call, 'Contact', () => _contact(context)),
              _actionBtn(Icons.download, 'Download Slip', () => _downloadSlip(context)),
            ],
          )
        ],
      ),
    );
  }

  Widget _additional(BuildContext context) {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _label('Preparation Instructions'),
          if (data.additional.preparationInstructions.isNotEmpty)
            ...data.additional.preparationInstructions.map((e) => _bullet(e))
          else
            _text('None'),
          const SizedBox(height: 10),
          _label('Appointment Reminders'),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: data.additional.remindersEnabled,
            onChanged: (_) => _toggleReminders(context),
            title: const Text('Enable reminders', style: TextStyle(color: AppColors.textDark)),
            activeColor: AppColors.forestGreen,
          ),
          const SizedBox(height: 10),
          if (data.additional.previousPrescriptions.isNotEmpty) ...[
            _label('Previous Prescriptions'),
            const SizedBox(height: 6),
            ...data.additional.previousPrescriptions.map((e) => _listTile(Icons.description, e)),
            const SizedBox(height: 10),
          ],
          if (data.additional.treatmentHistory.isNotEmpty) ...[
            _label('Treatment History'),
            const SizedBox(height: 6),
            ...data.additional.treatmentHistory.map((e) => _listTile(Icons.history, e)),
            const SizedBox(height: 10),
          ],
          _label('Upload Documents'),
          const SizedBox(height: 6),
          OutlinedButton.icon(
            onPressed: () => _uploadDocuments(context),
            icon: const Icon(Icons.upload_file, color: AppColors.forestGreen),
            label: const Text('Upload test reports or referrals'),
          )
        ],
      ),
    );
  }

  // UI helpers
  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.lightCream,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.veryLightGreen),
      ),
      child: child,
    );
  }

  Widget _rowTile(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.forestGreen),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textGray)),
              const SizedBox(height: 2),
              Text(value, style: const TextStyle(fontSize: 14, color: AppColors.textDark)),
            ],
          ),
        )
      ],
    );
  }

  Widget _label(String text) => Text(text, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textDark));
  Widget _text(String text) => Text(text, style: const TextStyle(fontSize: 13, color: AppColors.textDark));
  Widget _bullet(String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 6.0),
              child: Icon(Icons.circle, size: 6, color: AppColors.textGray),
            ),
            const SizedBox(width: 8),
            Expanded(child: _text(text)),
          ],
        ),
      );

  Widget _listTile(IconData icon, String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [Icon(icon, color: AppColors.forestGreen), const SizedBox(width: 8), Expanded(child: _text(text))]),
      );

    
  Widget _chip(String text, { _ChipKind kind = _ChipKind.normal }) {
    Color bg;
    Color fg;
    switch (kind) {
      case _ChipKind.warning:
        bg = const Color(0xFFFFF3E0); // light orange
        fg = const Color(0xFFEF6C00); // deep orange
        break;
      default:
        bg = AppColors.veryLightGreen;
        fg = AppColors.forestGreen;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
      child: Text(text, style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }

  Widget _actionBtn(IconData icon, String label, VoidCallback onTap) {
    return ElevatedButton.icon(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.forestGreen,
        foregroundColor: Colors.white,
        minimumSize: const Size(160, 44),
      ),
      icon: Icon(icon),
      label: Text(label),
    );
  }

  // Actions (placeholder implementations)
  void _reschedule(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Reschedule flow not implemented')));
  }

  void _cancel(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancel Appointment'),
        content: const Text('Are you sure you want to cancel this appointment?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('No')),
          ElevatedButton(onPressed: () { Navigator.pop(ctx); ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Appointment cancelled'))); }, child: const Text('Yes, cancel')),
        ],
      ),
    );
  }

  void _addToCalendar(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Added to calendar')));
  }

  void _getDirections(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Opening maps with route to clinic')));
  }

  void _contact(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Contact', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark)),
              const SizedBox(height: 12),
              _rowTile(Icons.local_hospital, 'Hospital', data.logistics.locationAddress),
              const SizedBox(height: 8),
              _rowTile(Icons.phone, 'Reception', data.patientInfo.contact),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.forestGreen, foregroundColor: Colors.white),
                  child: const Text('Close'),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  void _downloadSlip(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Downloading appointment slip')));
  }

  void _uploadDocuments(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Upload flow not implemented')));
  }

  void _toggleReminders(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Reminder preference saved')));
  }
}

// Data models
class AppointmentOverview {
  final AppointmentStatus status;
  final String appointmentId;
  final DateTime dateTime;
  final String doctorName;
  final String department;
  final String appointmentType; // Consultation / Follow-up / Treatment
  final PatientInfo patientInfo;
  final MedicalContext medicalContext;
  final Logistics logistics;
  final Additional additional;

  AppointmentOverview({
    required this.status,
    required this.appointmentId,
    required this.dateTime,
    required this.doctorName,
    required this.department,
    required this.appointmentType,
    required this.patientInfo,
    required this.medicalContext,
    required this.logistics,
    required this.additional,
  });

  factory AppointmentOverview.sample() {
    final now = DateTime.now().add(const Duration(days: 2));
    return AppointmentOverview(
      status: AppointmentStatus.confirmed,
      appointmentId: 'APT-${now.millisecondsSinceEpoch % 1000000}',
      dateTime: now,
      doctorName: 'Dr. Priya Sharma',
      department: 'General Ayurveda',
      appointmentType: 'Consultation',
      patientInfo: PatientInfo(
        name: 'Rahul Verma',
        contact: '+91 98765 43210',
        age: 34,
        gender: 'Male',
        patientId: 'PAT-001234',
        emergencyContact: 'Neha Verma (+91 91234 56789)',
      ),
      medicalContext: MedicalContext(
        chiefComplaint: 'Persistent headache and fatigue for 2 weeks',
        previousVisitSummary: 'Improved sleep. Advised hydration and herbal tea.',
        historyHighlights: const ['Migraine', 'Stress', 'Mild Hypertension'],
        currentMedications: const ['Triphala 500mg', 'Ashwagandha 300mg'],
        allergies: const ['Penicillin'],
      ),
      logistics: Logistics(
        locationAddress: 'Kerala Ayurveda Centre, MG Road, Kochi, Kerala - 682001',
        roomNumber: 'Chamber 3',
        estimatedDuration: '30 minutes',
        consultationFee: '₹500',
        paymentStatus: 'Pending',
        insuranceInfo: 'Star Health Insurance (ID: SH123456)',
      ),
      additional: Additional(
        preparationInstructions: const [
          'Arrive 10 minutes early',
          'Bring previous prescriptions and reports',
          'Have a light snack and water',
        ],
        remindersEnabled: true,
        previousPrescriptions: const [
          'Prescription - 12 Aug 2024 (Dr. Sharma)',
          'Prescription - 24 May 2024 (Dr. Kumar)',
        ],
        treatmentHistory: const [
          'General consultation - 12 Aug 2024',
          'Panchakarma session - 24 May 2024',
        ],
      ),
    );
  }
}

class PatientInfo {
  final String name;
  final String contact;
  final int age;
  final String gender;
  final String patientId;
  final String? emergencyContact;

  PatientInfo({
    required this.name,
    required this.contact,
    required this.age,
    required this.gender,
    required this.patientId,
    this.emergencyContact,
  });
}

class MedicalContext {
  final String chiefComplaint;
  final String? previousVisitSummary;
  final List<String> historyHighlights;
  final List<String> currentMedications;
  final List<String> allergies;

  MedicalContext({
    required this.chiefComplaint,
    this.previousVisitSummary,
    this.historyHighlights = const [],
    this.currentMedications = const [],
    this.allergies = const [],
  });
}

class Logistics {
  final String locationAddress;
  final String? roomNumber;
  final String estimatedDuration;
  final String consultationFee;
  final String paymentStatus;
  final String? insuranceInfo;

  Logistics({
    required this.locationAddress,
    this.roomNumber,
    required this.estimatedDuration,
    required this.consultationFee,
    required this.paymentStatus,
    this.insuranceInfo,
  });
}

class Additional {
  final List<String> preparationInstructions;
  final bool remindersEnabled;
  final List<String> previousPrescriptions;
  final List<String> treatmentHistory;

  Additional({
    this.preparationInstructions = const [],
    this.remindersEnabled = false,
    this.previousPrescriptions = const [],
    this.treatmentHistory = const [],
  });
}

enum AppointmentStatus { confirmed, pending, completed, cancelled }

extension on AppointmentStatus {
  String get label {
    switch (this) {
      case AppointmentStatus.confirmed:
        return 'Confirmed';
      case AppointmentStatus.pending:
        return 'Pending';
      case AppointmentStatus.completed:
        return 'Completed';
      case AppointmentStatus.cancelled:
        return 'Cancelled';
    }
  }
}

class _StatusStyle {
  final Color background;
  final Color border;
  final Color foreground;
  final IconData icon;
  const _StatusStyle(this.background, this.border, this.foreground, this.icon);
}

_StatusStyle _statusStyle(AppointmentStatus status) {
  switch (status) {
    case AppointmentStatus.confirmed:
      return _StatusStyle(const Color(0xFFE8F5E9), const Color(0xFFC8E6C9), AppColors.forestGreen, Icons.check_circle);
    case AppointmentStatus.pending:
      return const _StatusStyle(Color(0xFFFFF8E1), Color(0xFFFFECB3), Color(0xFFF57F17), Icons.access_time);
    case AppointmentStatus.completed:
      return const _StatusStyle(Color(0xFFE3F2FD), Color(0xFFBBDEFB), Color(0xFF1565C0), Icons.done_all);
    case AppointmentStatus.cancelled:
      return const _StatusStyle(Color(0xFFFFEBEE), Color(0xFFFFCDD2), Color(0xFFC62828), Icons.cancel);
  }
}

String _initials(String name) {
  final parts = name.trim().split(RegExp(r"\s+")).where((e) => e.isNotEmpty).toList();
  if (parts.isEmpty) return '?';
  if (parts.length == 1) return parts.first[0].toUpperCase();
  return (parts.first[0] + parts.last[0]).toUpperCase();
}

String _formatDateTime(DateTime dt) {
  String two(int n) => n.toString().padLeft(2, '0');
  final date = '${two(dt.day)}/${two(dt.month)}/${dt.year}';
  final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
  final ampm = dt.hour >= 12 ? 'PM' : 'AM';
  final time = '$hour:${two(dt.minute)} $ampm';
  return '$date • $time';
}
