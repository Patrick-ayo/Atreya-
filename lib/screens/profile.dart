import 'package:flutter/material.dart';
import '../shared/app_colors.dart';

class HealthProfileScreen extends StatefulWidget {
  const HealthProfileScreen({Key? key}) : super(key: key);

  @override
  State<HealthProfileScreen> createState() => _HealthProfileScreenState();
}

class _HealthProfileScreenState extends State<HealthProfileScreen> {
  String name = 'John Doe';
  int age = 35;
  String gender = 'Male';

  final List<String> allergies = ['Dust', 'Peanuts'];

  final List<PreviousAppointment> previousAppointments = [
    PreviousAppointment(
      hospital: 'Kerala Ayurveda Centre',
      doctor: 'Dr. Priya Sharma',
      dateTime: DateTime.now().subtract(const Duration(days: 20)),
      medicines: const ['Triphala Churna', 'Ashwagandha']
    ),
    PreviousAppointment(
      hospital: 'Patanjali Ayurved Hospital',
      doctor: 'Dr. Rajesh Kumar',
      dateTime: DateTime.now().subtract(const Duration(days: 48)),
      medicines: const ['Dashmool Kwath']
    ),
  ];

  final List<TherapyStatus> therapies = [
    // Example 1: 3-day therapy, completed 2, missed 1 (like GitHub squares -> 2 green, 1 red)
    TherapyStatus(title: 'Panchakarma Detox', totalSessions: 3, completed: 2, missed: 1),
    // Example 2: ongoing therapy with upcoming session (orange/yellow)
    TherapyStatus(title: 'Back Pain Therapy', totalSessions: 4, completed: 1, upcoming: 1, nextSession: DateTime.now().add(const Duration(days: 2))),
  ];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Health Profile'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.calendar_today), text: 'Appointments'),
              Tab(icon: Icon(Icons.warning_amber), text: 'Allergies'),
              Tab(icon: Icon(Icons.healing), text: 'Therapy'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _appointmentsTab(),
            _allergiesTab(),
            _therapyTab(),
          ],
        ),
        // Removed Edit Profile floating action button
      ),
    );
  }

  Widget _appointmentsTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _profileHeader(),
          const SizedBox(height: 16),
          if (previousAppointments.isNotEmpty) ...[
            const _SectionHeader('Last Visit Overview'),
            const SizedBox(height: 8),
            _appointmentOverviewCard(previousAppointments.first),
            const SizedBox(height: 16),
            const _SectionHeader('Previous Appointments'),
            const SizedBox(height: 8),
            ...previousAppointments.map((a) => _PreviousAppointmentTile(appt: a)),
          ] else ...[
            _emptyBox('No previous appointments found'),
          ],
        ],
      ),
    );
  }

  Widget _allergiesTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionHeader('Allergies'),
          const SizedBox(height: 8),
          _AllergiesWrap(allergies: allergies),
        ],
      ),
    );
  }

  Widget _therapyTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionHeader('Therapy & Sessions'),
          const SizedBox(height: 8),
          ...therapies.map((t) => _TherapyTile(status: t)).toList(),
        ],
      ),
    );
  }

  Widget _appointmentOverviewCard(PreviousAppointment appt) {
    String two(int n) => n.toString().padLeft(2, '0');
    final d = appt.dateTime;
    final dateStr = '${two(d.day)}/${two(d.month)}/${d.year}';
    final timeStr = '${(d.hour % 12 == 0 ? 12 : d.hour % 12)}:${two(d.minute)} ${d.hour >= 12 ? 'PM' : 'AM'}';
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
                  color: const Color(0xFFE3F2FD),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFBBDEFB)),
                ),
                child: Row(children: const [
                  Icon(Icons.done_all, color: Color(0xFF1565C0), size: 16),
                  SizedBox(width: 6),
                  Text('Completed', style: TextStyle(color: Color(0xFF1565C0), fontWeight: FontWeight.w600)),
                ]),
              ),
              const Spacer(),
              Text('ID: PR-${d.millisecondsSinceEpoch % 100000}', style: const TextStyle(color: AppColors.textGray, fontWeight: FontWeight.w600)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(color: AppColors.forestGreen.withOpacity(0.1), borderRadius: BorderRadius.circular(28)),
                child: const Icon(Icons.person, color: AppColors.forestGreen),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(appt.doctor, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textDark)),
                    const SizedBox(height: 4),
                    Text('${appt.hospital} • Consultation', style: const TextStyle(color: AppColors.textGray)),
                    const SizedBox(height: 6),
                    Row(children: [
                      const Icon(Icons.event, size: 16, color: AppColors.forestGreen),
                      const SizedBox(width: 6),
                      Text('$dateStr • $timeStr', style: const TextStyle(color: AppColors.textDark)),
                    ])
                  ],
                ),
              )
            ],
          ),
          if (appt.medicines.isNotEmpty) ...[
            const SizedBox(height: 12),
            const Text('Medicines', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textDark)),
            const SizedBox(height: 6),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: appt.medicines.map((m) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: AppColors.veryLightGreen, borderRadius: BorderRadius.circular(20)),
                child: Text(m, style: const TextStyle(color: AppColors.forestGreen, fontSize: 12, fontWeight: FontWeight.w600)),
              )).toList(),
            )
          ],
        ],
      ),
    );
  }

  Widget _profileHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [AppColors.forestGreen, AppColors.mediumGreen], begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const CircleAvatar(radius: 40, backgroundColor: Colors.white, child: Icon(Icons.person, color: AppColors.forestGreen, size: 40)),
          const SizedBox(height: 12),
          Text(name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white)),
          Text('Age: $age • $gender', style: const TextStyle(fontSize: 14, color: Colors.white70)),
        ],
      ),
    );
  }

  Widget _emptyBox(String text) {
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
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: AppColors.forestGreen.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
            child: const Icon(Icons.info_outline, color: AppColors.forestGreen, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(color: AppColors.textGray))),
        ],
      ),
    );
  }

  Future<void> _openEditProfile() async {
    final res = await showModalBottomSheet<_EditProfileResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => EditProfileSheet(
        name: name,
        age: age,
        gender: gender,
        allergies: allergies,
      ),
    );

    if (res == null) return;

    setState(() {
      name = res.name;
      age = res.age;
      gender = res.gender;
      // sync allergies (res.allergies references same list instance)
      // ensure unique
      allergies
        ..clear()
        ..addAll({for (final a in res.allergies) a});

      if (res.newAppointment != null) {
        previousAppointments.insert(0, res.newAppointment!);
      }

      if (res.updatedTherapy != null) {
        final idx = therapies.indexWhere((t) => t.title == res.updatedTherapy!.title);
        if (idx >= 0) {
          therapies[idx] = res.updatedTherapy!;
        } else {
          therapies.add(res.updatedTherapy!);
        }
      }
    });
  }
}

class _MetricCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _MetricCard({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.softGreenTint, borderRadius: BorderRadius.circular(16), border: Border.all(color: color.withOpacity(0.3))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 8),
        Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
        Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textGray)),
      ]),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title, {Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark));
  }
}

// Previous Appointments UI
class _PreviousAppointmentTile extends StatelessWidget {
  final PreviousAppointment appt;
  const _PreviousAppointmentTile({required this.appt});

  @override
  Widget build(BuildContext context) {
    String two(int n) => n.toString().padLeft(2, '0');
    final d = appt.dateTime;
    final dateStr = '${two(d.day)}/${two(d.month)}/${d.year}';
    final timeStr = '${(d.hour % 12 == 0 ? 12 : d.hour % 12)}:${two(d.minute)} ${d.hour >= 12 ? 'PM' : 'AM'}';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.lightCream, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.veryLightGreen)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: AppColors.forestGreen.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
              child: const Icon(Icons.local_hospital, color: AppColors.forestGreen, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('${appt.hospital} • ${appt.doctor}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textDark)),
                const SizedBox(height: 2),
                Text('$dateStr • $timeStr', style: const TextStyle(fontSize: 12, color: AppColors.textGray)),
              ]),
            ),
          ],
        ),
        if (appt.medicines.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: appt.medicines.map((m) => _pillChip(m)).toList(),
          ),
        ],
      ]),
    );
  }

  Widget _pillChip(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(color: AppColors.veryLightGreen, borderRadius: BorderRadius.circular(12)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.medication, size: 14, color: AppColors.forestGreen),
            const SizedBox(width: 4),
            Text(text, style: const TextStyle(fontSize: 12, color: AppColors.forestGreen)),
          ],
        ),
      );
}

class PreviousAppointment {
  final String hospital;
  final String doctor;
  final DateTime dateTime;
  final List<String> medicines;
  PreviousAppointment({required this.hospital, required this.doctor, required this.dateTime, this.medicines = const []});
}

// Allergies UI
class _AllergiesWrap extends StatelessWidget {
  final List<String> allergies;
  const _AllergiesWrap({required this.allergies});

  @override
  Widget build(BuildContext context) {
    if (allergies.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: AppColors.softGreenTint, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.veryLightGreen)),
        child: const Text('No allergies recorded', style: TextStyle(color: AppColors.textGray)),
      );
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: allergies.map((a) => Chip(label: Text(a), backgroundColor: AppColors.veryLightGreen)).toList(),
    );
  }
}

// Therapy status UI
class _TherapyTile extends StatelessWidget {
  final TherapyStatus status;
  const _TherapyTile({required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.softGreenTint, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.veryLightGreen)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.healing, color: AppColors.forestGreen),
              const SizedBox(width: 8),
              Expanded(child: Text(status.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textDark))),
              if (status.nextSession != null)
                Text('Next: ${_fmtDate(status.nextSession!)}', style: const TextStyle(fontSize: 12, color: AppColors.textGray)),
            ],
          ),
          const SizedBox(height: 8),
          _StatusSquares(total: status.totalSessions, completed: status.completed, missed: status.missed, upcoming: status.upcoming),
          const SizedBox(height: 8),
          const _LegendRow(),
        ],
      ),
    );
  }

  String _fmtDate(DateTime d) => '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
}

class _StatusSquares extends StatelessWidget {
  final int total;
  final int completed; // green
  final int missed;    // red
  final int upcoming;  // orange/yellow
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
      boxes.add(Container(width: 18, height: 18, margin: const EdgeInsets.only(right: 6), decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(4))));
    }
    return Row(children: boxes);
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow();
  @override
  Widget build(BuildContext context) {
    Widget item(Color c, String t) => Row(children: [
          Container(width: 12, height: 12, decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(3))),
          const SizedBox(width: 6),
          Text(t, style: const TextStyle(fontSize: 12, color: AppColors.textGray)),
        ]);
    return Row(
      children: [
        item(AppColors.forestGreen, 'Attended'),
        const SizedBox(width: 12),
        item(Colors.red[600]!, 'Missed'),
        const SizedBox(width: 12),
        item(Colors.orange[700]!, 'Upcoming'),
        const SizedBox(width: 12),
        item(AppColors.veryLightGreen, 'Not scheduled'),
      ],
    );
  }
}

class TherapyStatus {
  final String title;
  final int totalSessions;
  final int completed;
  final int missed;
  final int upcoming;
  final DateTime? nextSession;
  const TherapyStatus({required this.title, required this.totalSessions, this.completed = 0, this.missed = 0, this.upcoming = 0, this.nextSession});
}

// Edit Profile Bottom Sheet
class EditProfileSheet extends StatefulWidget {
  final String name;
  final int age;
  final String gender;
  final List<String> allergies;
  const EditProfileSheet({Key? key, required this.name, required this.age, required this.gender, required this.allergies}) : super(key: key);

  @override
  State<EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<EditProfileSheet> {
  late TextEditingController _nameCtrl;
  late TextEditingController _ageCtrl;
  String gender = 'Male';

  // Allergies
  final TextEditingController _allergyCtrl = TextEditingController();
  late List<String> allergies;

  // New appointment
  final TextEditingController _doctorCtrl = TextEditingController();
  final TextEditingController _hospitalCtrl = TextEditingController();
  final TextEditingController _medicinesCtrl = TextEditingController();
  DateTime? _date;
  TimeOfDay? _time;

  // Therapy update
  final TextEditingController _therapyTitleCtrl = TextEditingController();
  final TextEditingController _therapyTotalCtrl = TextEditingController(text: '3');
  final TextEditingController _therapyCompletedCtrl = TextEditingController(text: '0');
  final TextEditingController _therapyMissedCtrl = TextEditingController(text: '0');
  final TextEditingController _therapyUpcomingCtrl = TextEditingController(text: '0');
  DateTime? _therapyNext;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.name);
    _ageCtrl = TextEditingController(text: widget.age.toString());
    gender = widget.gender;
    allergies = List.of(widget.allergies);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _ageCtrl.dispose();
    _allergyCtrl.dispose();
    _doctorCtrl.dispose();
    _hospitalCtrl.dispose();
    _medicinesCtrl.dispose();
    _therapyTitleCtrl.dispose();
    _therapyTotalCtrl.dispose();
    _therapyCompletedCtrl.dispose();
    _therapyMissedCtrl.dispose();
    _therapyUpcomingCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewInsets = MediaQuery.of(context).viewInsets.bottom;

    return DraggableScrollableSheet(
      initialChildSize: 0.94,
      minChildSize: 0.6,
      maxChildSize: 0.98,
      builder: (context, controller) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        child: Padding(
          padding: EdgeInsets.only(left: 16, right: 16, top: 8, bottom: viewInsets > 0 ? viewInsets : 16),
          child: ListView(
            controller: controller,
            children: [
              Center(
                child: Container(width: 40, height: 4, margin: const EdgeInsets.only(bottom: 12), decoration: BoxDecoration(color: AppColors.veryLightGreen, borderRadius: BorderRadius.circular(2))),
              ),
              const Text('Edit Profile', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark)),
              const SizedBox(height: 12),

              // Basic info
              _input(label: 'Full Name', controller: _nameCtrl, icon: Icons.person),
              const SizedBox(height: 12),
              _input(label: 'Age', controller: _ageCtrl, icon: Icons.cake, keyboardType: TextInputType.number),
              const SizedBox(height: 12),
              _genderPicker(),

              const SizedBox(height: 16),
              const Text('Allergies', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textDark)),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: TextField(controller: _allergyCtrl, decoration: const InputDecoration(hintText: 'Add an allergy', border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))), contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12)) , onSubmitted: (_) => _addAllergy())),
                const SizedBox(width: 8),
                ElevatedButton(onPressed: _addAllergy, style: ElevatedButton.styleFrom(backgroundColor: AppColors.forestGreen, foregroundColor: Colors.white, minimumSize: const Size(48, 48)), child: const Icon(Icons.add)),
              ]),
              const SizedBox(height: 8),
              Wrap(spacing: 6, runSpacing: 6, children: allergies.map((a) => InputChip(label: Text(a), onDeleted: () => setState(() => allergies.remove(a)))).toList()),

              const SizedBox(height: 16),
              const Text('Add Previous Appointment', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textDark)),
              const SizedBox(height: 8),
              _input(label: 'Doctor', controller: _doctorCtrl, icon: Icons.person),
              const SizedBox(height: 8),
              _input(label: 'Hospital / Clinic', controller: _hospitalCtrl, icon: Icons.local_hospital),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: _pickerTile(icon: Icons.event, label: 'Date', value: _date == null ? 'Select date' : _fmtDate(_date!), onTap: _pickDate)),
                const SizedBox(width: 8),
                Expanded(child: _pickerTile(icon: Icons.access_time, label: 'Time', value: _time == null ? 'Select time' : _fmtTime(_time!), onTap: _pickTime)),
              ]),
              const SizedBox(height: 8),
              _input(label: 'Medicines (comma separated)', controller: _medicinesCtrl, icon: Icons.medication),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton.icon(onPressed: _canAddAppointment ? _addAppointment : null, icon: const Icon(Icons.add), label: const Text('Add Appointment')),
              ),

              const SizedBox(height: 16),
              const Text('Therapy Update (optional)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textDark)),
              const SizedBox(height: 8),
              _input(label: 'Therapy Title', controller: _therapyTitleCtrl, icon: Icons.healing),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: _input(label: 'Total sessions', controller: _therapyTotalCtrl, icon: Icons.confirmation_num, keyboardType: TextInputType.number)),
                const SizedBox(width: 8),
                Expanded(child: _input(label: 'Completed', controller: _therapyCompletedCtrl, icon: Icons.check_circle, keyboardType: TextInputType.number)),
              ]),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: _input(label: 'Missed', controller: _therapyMissedCtrl, icon: Icons.cancel, keyboardType: TextInputType.number)),
                const SizedBox(width: 8),
                Expanded(child: _input(label: 'Upcoming', controller: _therapyUpcomingCtrl, icon: Icons.schedule, keyboardType: TextInputType.number)),
              ]),
              const SizedBox(height: 8),
              _pickerTile(icon: Icons.event, label: 'Next Session (optional)', value: _therapyNext == null ? 'Select date' : _fmtDate(_therapyNext!), onTap: _pickTherapyNext),

              const SizedBox(height: 16),
              Row(children: [
                Expanded(child: OutlinedButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Close'))),
                const SizedBox(width: 8),
                Expanded(child: ElevatedButton(onPressed: _save, style: ElevatedButton.styleFrom(backgroundColor: AppColors.forestGreen, foregroundColor: Colors.white), child: const Text('Save Changes'))),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  void _addAllergy() {
    final v = _allergyCtrl.text.trim();
    if (v.isEmpty) return;
    if (!allergies.contains(v)) setState(() => allergies.add(v));
    _allergyCtrl.clear();
  }

  bool get _canAddAppointment =>
      _doctorCtrl.text.trim().isNotEmpty && _hospitalCtrl.text.trim().isNotEmpty && _date != null && _time != null;

  void _addAppointment() {
    final dt = DateTime(_date!.year, _date!.month, _date!.day, _time!.hour, _time!.minute);
    final meds = _medicinesCtrl.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
    final appt = PreviousAppointment(hospital: _hospitalCtrl.text.trim(), doctor: _doctorCtrl.text.trim(), dateTime: dt, medicines: meds);
    Navigator.of(context).pop(_EditProfileResult(
      name: _nameCtrl.text.trim(),
      age: int.tryParse(_ageCtrl.text.trim()) ?? widget.age,
      gender: gender,
      allergies: allergies,
      newAppointment: appt,
      updatedTherapy: _therapyFromInputs(),
    ));
  }

  void _save() {
    Navigator.of(context).pop(_EditProfileResult(
      name: _nameCtrl.text.trim(),
      age: int.tryParse(_ageCtrl.text.trim()) ?? widget.age,
      gender: gender,
      allergies: allergies,
      updatedTherapy: _therapyFromInputs(),
    ));
  }

  TherapyStatus? _therapyFromInputs() {
    if (_therapyTitleCtrl.text.trim().isEmpty) return null;
    int total = int.tryParse(_therapyTotalCtrl.text.trim()) ?? 0;
    int comp = int.tryParse(_therapyCompletedCtrl.text.trim()) ?? 0;
    int miss = int.tryParse(_therapyMissedCtrl.text.trim()) ?? 0;
    int up = int.tryParse(_therapyUpcomingCtrl.text.trim()) ?? 0;
    if (total <= 0) total = comp + miss + up;
    return TherapyStatus(title: _therapyTitleCtrl.text.trim(), totalSessions: total, completed: comp, missed: miss, upcoming: up, nextSession: _therapyNext);
  }

  Widget _pickerTile({required IconData icon, required String label, required String value, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.lightCream,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.veryLightGreen),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.forestGreen),
            const SizedBox(width: 8),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textGray)),
                const SizedBox(height: 2),
                Text(value, style: const TextStyle(fontSize: 14, color: AppColors.textDark)),
              ]),
            ),
            const Icon(Icons.keyboard_arrow_down, color: AppColors.textGray),
          ],
        ),
      ),
    );
  }

  Widget _input({required String label, required TextEditingController controller, required IconData icon, TextInputType? keyboardType}) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.forestGreen),
        border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
    );
  }

  Widget _genderPicker() {
    return InputDecorator(
      decoration: const InputDecoration(
        labelText: 'Gender',
        border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: gender,
          isExpanded: true,
          items: const [
            DropdownMenuItem(value: 'Male', child: Text('Male')),
            DropdownMenuItem(value: 'Female', child: Text('Female')),
            DropdownMenuItem(value: 'Other', child: Text('Other')),
          ],
          onChanged: (v) => setState(() => gender = v ?? 'Male'),
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null) setState(() => _time = picked);
  }

  Future<void> _pickTherapyNext() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 180)),
    );
    if (picked != null) setState(() => _therapyNext = picked);
  }

  String _fmtDate(DateTime d) => '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  String _fmtTime(TimeOfDay t) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${(t.hour % 12 == 0 ? 12 : t.hour % 12)}:${two(t.minute)} ${t.hour >= 12 ? 'PM' : 'AM'}';
  }
}

class _EditProfileResult {
  final String name;
  final int age;
  final String gender;
  final List<String> allergies;
  final PreviousAppointment? newAppointment;
  final TherapyStatus? updatedTherapy;
  _EditProfileResult({required this.name, required this.age, required this.gender, required this.allergies, this.newAppointment, this.updatedTherapy});
}
