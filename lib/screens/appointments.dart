import 'package:flutter/material.dart';
import '../shared/app_colors.dart';
import 'appointment_overview.dart';
import '../shared/appointment_store.dart';
import 'hospitals.dart';

class AppointmentsScreen extends StatefulWidget {
  const AppointmentsScreen({Key? key}) : super(key: key);

  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  final List<Appointment> upcoming = [];
  @override
  void initState() {
    super.initState();
    AppointmentStore.instance.addListener(_syncScheduled);
    _syncScheduled();
  }

  @override
  void dispose() {
    AppointmentStore.instance.removeListener(_syncScheduled);
    super.dispose();
  }

  void _syncScheduled() {
    final booked = AppointmentStore.instance.scheduled;
    setState(() {
      // Keep manually booked (from form) and merge with globally scheduled
      final manual = List<Appointment>.from(upcoming);
      final fromStore = booked
          .map((b) => Appointment(doctor: b.doctor, hospital: b.hospital, dateTime: b.dateTime, symptoms: const [], notes: ''))
          .toList();
      upcoming
        ..clear()
        ..addAll([...fromStore, ...manual].toSet().toList());
      // Simple dedupe based on fields
      final seen = <String>{};
      upcoming.retainWhere((a) {
        final key = '${a.doctor}|${a.hospital}|${a.dateTime.millisecondsSinceEpoch}';
        if (seen.contains(key)) return false;
        seen.add(key);
        return true;
      });
      upcoming.sort((a, b) => a.dateTime.compareTo(b.dateTime));
    });
  }
  final List<Appointment> history = [
    Appointment(
      doctor: 'Dr. Priya Sharma',
      hospital: 'Kerala Ayurveda Centre',
      dateTime: DateTime.now().subtract(const Duration(days: 20)),
      symptoms: const ['Headache', 'Fatigue'],
      notes: 'Hydration, rest, and herbal tea suggested',
      doctorSuggestedSymptoms: const ['Dehydration', 'Migraine', 'Stress'],
    ),
    Appointment(
      doctor: 'Dr. Rajesh Kumar',
      hospital: 'Patanjali Ayurved Hospital',
      dateTime: DateTime.now().subtract(const Duration(days: 48)),
      symptoms: const ['Back pain', 'Stiffness'],
      notes: 'Daily stretching, warm compress, and Triphala',
      doctorSuggestedSymptoms: const ['Muscle strain', 'Arthritis'],
    ),
  ];

  DraftAppointment? draft;

  List<String> get suggestedSymptoms {
    final set = <String>{};
    for (final a in history) {
      set.addAll(a.symptoms);
      set.addAll(a.doctorSuggestedSymptoms);
    }
    return set.toList();
  }

  Appointment? get lastAppointment => history.isEmpty ? null : history.first;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Appointments')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ActionCard(
              hasDraft: draft != null,
              canReappoint: history.isNotEmpty,
              onNew: () => _openAppointmentForm(),
              onContinue: draft == null ? null : () => _openAppointmentForm(fromDraft: draft),
              onReappoint: lastAppointment == null ? null : () => _openAppointmentForm(fromPrevious: lastAppointment),
            ),
            const SizedBox(height: 20),
            if (upcoming.isNotEmpty) ...[
              const _SectionHeader(title: 'Upcoming'),
              const SizedBox(height: 8),
              for (final a in upcoming)
                GestureDetector(
                  onTap: () => _openAppointmentOverview(a),
                  child: _AppointmentTile(
                    appointment: a,
                    onReappoint: () => _openAppointmentForm(fromPrevious: a),
                    onCancel: () => _cancelUpcoming(a),
                  ),
                ),
              const SizedBox(height: 20),
            ],
            const _SectionHeader(title: 'History'),
            const SizedBox(height: 8),
            if (history.isEmpty)
              _emptyBox('No past appointments yet')
            else
              for (final a in history)
                GestureDetector(
                  onTap: () => _openAppointmentOverview(a, isHistory: true),
                  child: _AppointmentTile(
                    appointment: a,
                    isHistory: true,
                    onReappoint: () => _openAppointmentForm(fromPrevious: a),
                  ),
                ),
          ],
        ),
      ),
    );
  }

  String _fmtDate(DateTime d) => '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  void _openAppointmentOverview(Appointment a, {bool isHistory = false}) {
    final now = DateTime.now();
    final status = isHistory || a.dateTime.isBefore(now) ? AppointmentStatus.completed : AppointmentStatus.confirmed;
    final data = AppointmentOverview(
      status: status,
      appointmentId: 'APT-${a.dateTime.millisecondsSinceEpoch % 1000000}',
      dateTime: a.dateTime,
      doctorName: a.doctor,
      department: 'General Ayurveda',
      appointmentType: isHistory ? 'Follow-up' : 'Consultation',
      patientInfo: PatientInfo(
        name: 'Rahul Verma',
        contact: '+91 98765 43210',
        age: 34,
        gender: 'Male',
        patientId: 'PAT-001234',
        emergencyContact: 'Neha Verma (+91 9123456789)',
      ),
      medicalContext: MedicalContext(
        chiefComplaint: a.symptoms.isNotEmpty ? a.symptoms.join(', ') : 'Not specified',
        previousVisitSummary: isHistory ? a.notes : null,
        historyHighlights: a.doctorSuggestedSymptoms,
        currentMedications: const [],
        allergies: const [],
      ),
      logistics: Logistics(
        locationAddress: a.hospital,
        roomNumber: 'Chamber 3',
        estimatedDuration: '30 minutes',
        consultationFee: '₹500',
        paymentStatus: isHistory ? 'Paid' : 'Pending',
        insuranceInfo: null,
      ),
      additional: Additional(
        preparationInstructions: const [
          'Arrive 10 minutes early',
          'Bring previous prescriptions and reports',
        ],
        remindersEnabled: true,
        previousPrescriptions: isHistory ? ['Prescription - ${_fmtDate(a.dateTime)} (${a.doctor})'] : const [],
        treatmentHistory: isHistory ? ['Consultation - ${_fmtDate(a.dateTime)}'] : const [],
      ),
    );

    Navigator.of(context).push(MaterialPageRoute(builder: (_) => AppointmentOverviewScreen(data: data)));
  }

  void _cancelUpcoming(Appointment a) {
    setState(() {
      upcoming.remove(a);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Appointment cancelled')),
    );
  }

  Future<void> _openAppointmentForm({Appointment? fromPrevious, DraftAppointment? fromDraft}) async {
    final result = await showModalBottomSheet<_FormResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => AppointmentFormSheet(
        initial: fromDraft ?? DraftAppointment.fromAppointment(fromPrevious),
        suggestions: suggestedSymptoms,
      ),
    );

    if (result == null) return; // dismissed

    setState(() {
      if (result.isDraft) {
        draft = result.draft;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Draft saved')),
        );
      } else {
        final appt = result.appointment!;
        upcoming.add(appt);
        draft = null;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Appointment booked')),
        );
      }
    });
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
            child: const Icon(Icons.calendar_today, color: AppColors.forestGreen, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(text, style: const TextStyle(color: AppColors.textGray)),
          ),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  final bool hasDraft;
  final bool canReappoint;
  final VoidCallback onNew;
  final VoidCallback? onContinue;
  final VoidCallback? onReappoint;
  const _ActionCard({
    required this.hasDraft,
    required this.canReappoint,
    required this.onNew,
    this.onContinue,
    this.onReappoint,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.softGreenTint,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.veryLightGreen),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Book or manage appointments', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark)),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onNew,
                  icon: const Icon(Icons.add),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.forestGreen,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 48),
                  ),
                  label: const Text('New Appointment'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: hasDraft ? onContinue : null,
                  icon: const Icon(Icons.play_arrow),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange[700],
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 48),
                  ),
                  label: const Text('Continue'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            onPressed: canReappoint ? onReappoint : null,
            icon: const Icon(Icons.repeat),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.mediumGreen,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 48),
            ),
            label: const Text('Re-appoint (use last visit)'),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});
  @override
  Widget build(BuildContext context) {
    return Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark));
  }
}

class _AppointmentTile extends StatelessWidget {
  final Appointment appointment;
  final bool isHistory;
  final VoidCallback? onReappoint;
  final VoidCallback? onCancel;
  const _AppointmentTile({
    required this.appointment,
    this.isHistory = false,
    this.onReappoint,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final a = appointment;
    final date = a.dateTime;
    String two(int n) => n.toString().padLeft(2, '0');
    final dateStr = '${two(date.day)}/${two(date.month)}/${date.year}';
    final timeStr = '${(date.hour % 12 == 0 ? 12 : date.hour % 12)}:${two(date.minute)} ${date.hour >= 12 ? 'PM' : 'AM'}';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.lightCream, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.veryLightGreen)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: AppColors.forestGreen.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
            child: const Icon(Icons.calendar_today, color: AppColors.forestGreen, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${a.hospital} • ${a.doctor}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textDark)),
              const SizedBox(height: 2),
              Text('$dateStr • $timeStr', style: const TextStyle(fontSize: 12, color: AppColors.textGray)),
              if (a.symptoms.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: a.symptoms.take(4).map((s) => _chip(s)).toList(),
                )
              ],
            ]),
          ),
          PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'reappoint' && onReappoint != null) onReappoint!();
              if (v == 'cancel' && onCancel != null) onCancel!();
            },
            itemBuilder: (ctx) => [
              const PopupMenuItem(value: 'reappoint', child: Text('Re-appoint')),
              if (!isHistory) const PopupMenuItem(value: 'cancel', child: Text('Cancel')),
            ],
          )
        ],
      ),
    );
  }

  Widget _chip(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(color: AppColors.veryLightGreen, borderRadius: BorderRadius.circular(12)),
        child: Text(text, style: const TextStyle(fontSize: 12, color: AppColors.forestGreen)),
      );
}

// Models
class Appointment {
  final String doctor;
  final String hospital;
  final DateTime dateTime;
  final List<String> symptoms;
  final String notes;
  final List<String> doctorSuggestedSymptoms;

  Appointment({
    required this.doctor,
    required this.hospital,
    required this.dateTime,
    required this.symptoms,
    required this.notes,
    this.doctorSuggestedSymptoms = const [],
  });
}

class DraftAppointment {
  String doctor;
  String hospital;
  DateTime? dateTime;
  TimeOfDay? timeOfDay;
  List<String> symptoms;
  String notes;

  DraftAppointment({
    this.doctor = '',
    this.hospital = '',
    this.dateTime,
    this.timeOfDay,
    List<String>? symptoms,
    this.notes = '',
  }) : symptoms = symptoms ?? [];

  factory DraftAppointment.fromAppointment(Appointment? a) {
    if (a == null) return DraftAppointment();
    return DraftAppointment(
      doctor: a.doctor,
      hospital: a.hospital,
      dateTime: a.dateTime,
      timeOfDay: TimeOfDay(hour: a.dateTime.hour, minute: a.dateTime.minute),
      symptoms: [...a.symptoms],
      notes: a.notes,
    );
  }

  Appointment? toFinal() {
    if (doctor.isEmpty || hospital.isEmpty || dateTime == null || timeOfDay == null) return null;
    final dt = DateTime(dateTime!.year, dateTime!.month, dateTime!.day, timeOfDay!.hour, timeOfDay!.minute);
    return Appointment(doctor: doctor, hospital: hospital, dateTime: dt, symptoms: symptoms, notes: notes);
  }
}

// Bottom sheet form
class AppointmentFormSheet extends StatefulWidget {
  final DraftAppointment? initial;
  final List<String> suggestions;

  const AppointmentFormSheet({
    Key? key,
    this.initial,
    this.suggestions = const [],
  }) : super(key: key);

  @override
  State<AppointmentFormSheet> createState() => _AppointmentFormSheetState();
}

class _AppointmentFormSheetState extends State<AppointmentFormSheet> {
  late DraftAppointment draft;
  final _doctorCtrl = TextEditingController();
  final _hospitalCtrl = TextEditingController();
  final _hospitalSearchCtrl = TextEditingController();
  Hospital? selectedHospital;
  List<Hospital> allHospitals = [
    Hospital(
      name: 'Kerala Ayurveda Centre',
      address: '123 Wellness Street, Ayur Nagar',
      specialties: const ['Panchakarma', 'Herbal Medicine', 'Yoga Therapy'],
      rating: 4.8,
      distance: '2.3 km',
      icon: Icons.local_hospital,
    ),
    Hospital(
      name: 'Patanjali Ayurved Hospital',
      address: '456 Natural Healing Road, Green Valley',
      specialties: const ['Detoxification', 'Skin Care', 'Joint Treatment'],
      rating: 4.6,
      distance: '3.1 km',
      icon: Icons.local_hospital,
    ),
    Hospital(
      name: 'Himalaya Wellness Center',
      address: '789 Herbal Lane, Peaceful Gardens',
      specialties: const ["Mental Wellness", 'Digestive Care', "Women's Health"],
      rating: 4.9,
      distance: '4.2 km',
      icon: Icons.local_hospital,
    ),
  ];
  List<String> get doctorsForSelectedHospital {
    if (selectedHospital == null) return [];
    if (selectedHospital!.name == 'Kerala Ayurveda Centre') return ['Dr. Priya Sharma'];
    if (selectedHospital!.name == 'Patanjali Ayurved Hospital') return ['Dr. Rajesh Kumar'];
    if (selectedHospital!.name == 'Himalaya Wellness Center') return ['Dr. Meera Patel'];
    return [];
  }
  final _symptomCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    draft = widget.initial ?? DraftAppointment();
    _doctorCtrl.text = draft.doctor;
    _hospitalCtrl.text = draft.hospital;
    _notesCtrl.text = draft.notes;
  }

  @override
  void dispose() {
    _doctorCtrl.dispose();
    _hospitalCtrl.dispose();
    _symptomCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewInsets = MediaQuery.of(context).viewInsets.bottom;
    String two(int n) => n.toString().padLeft(2, '0');
    final dateText = draft.dateTime == null
        ? 'Select date'
        : '${two(draft.dateTime!.day)}/${two(draft.dateTime!.month)}/${draft.dateTime!.year}';
    final time = draft.timeOfDay;
    final timeText = time == null
        ? 'Select time'
        : '${(time.hour % 12 == 0 ? 12 : time.hour % 12)}:${two(time.minute)} ${time.hour >= 12 ? 'PM' : 'AM'}';

    return DraggableScrollableSheet(
      initialChildSize: 0.92,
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
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(color: AppColors.veryLightGreen, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              const Text('Enroll Appointment', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark)),
              const SizedBox(height: 12),
              // Hospital search and select
              TextField(
                controller: _hospitalSearchCtrl,
                decoration: const InputDecoration(
                  labelText: 'Search Hospital',
                  prefixIcon: Icon(Icons.search, color: AppColors.forestGreen),
                  border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                ),
                onChanged: (v) => setState(() {}),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: allHospitals
                  .where((h) => h.name.toLowerCase().contains(_hospitalSearchCtrl.text.toLowerCase()))
                  .map((h) {
                    final sel = selectedHospital?.name == h.name;
                    return ChoiceChip(
                      label: Text(h.name),
                      selected: sel,
                      onSelected: (_) => setState(() {
                        selectedHospital = h;
                        draft.hospital = h.name;
                        _doctorCtrl.text = '';
                      }),
                      selectedColor: AppColors.forestGreen,
                      labelStyle: TextStyle(color: sel ? Colors.white : AppColors.textDark),
                    );
                  }).toList(),
              ),
              const SizedBox(height: 12),
              // Doctor selection for selected hospital
              if (selectedHospital != null) ...[
                const Text('Select Doctor', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textDark)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: doctorsForSelectedHospital.map((d) {
                    final sel = _doctorCtrl.text == d;
                    return ChoiceChip(
                      label: Text(d),
                      selected: sel,
                      onSelected: (_) => setState(() {
                        _doctorCtrl.text = d;
                        draft.doctor = d;
                      }),
                      selectedColor: AppColors.forestGreen,
                      labelStyle: TextStyle(color: sel ? Colors.white : AppColors.textDark),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
              ],
              Row(
                children: [
                  Expanded(
                    child: _pickerTile(
                      icon: Icons.event,
                      label: 'Date',
                      value: dateText,
                      onTap: _pickDate,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _pickerTile(
                      icon: Icons.access_time,
                      label: 'Time',
                      value: timeText,
                      onTap: _pickTime,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text('Symptoms', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textDark)),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _symptomCtrl,
                      decoration: const InputDecoration(
                        hintText: 'Type a symptom and tap +',
                        border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
                        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      ),
                      onSubmitted: (_) => _addSymptom(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: _addSymptom,
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.forestGreen, foregroundColor: Colors.white, minimumSize: const Size(48, 48)),
                    child: const Icon(Icons.add),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: draft.symptoms
                    .map((s) => InputChip(
                          label: Text(s),
                          onDeleted: () => setState(() => draft.symptoms.remove(s)),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 12),
              if (widget.suggestions.isNotEmpty) ...[
                const Text('Suggested based on your history', style: TextStyle(fontSize: 13, color: AppColors.textGray)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: widget.suggestions.map((s) {
                    final selected = draft.symptoms.contains(s);
                    return ChoiceChip(
                      label: Text(s),
                      selected: selected,
                      onSelected: (_) => setState(() {
                        if (selected) {
                          draft.symptoms.remove(s);
                        } else {
                          draft.symptoms.add(s);
                        }
                      }),
                      selectedColor: AppColors.forestGreen,
                      labelStyle: TextStyle(color: selected ? Colors.white : AppColors.textDark),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
              ],
              const Text('Notes (optional)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textDark)),
              const SizedBox(height: 8),
              TextField(
                controller: _notesCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  hintText: 'Add context for the doctor (duration, severity, triggers...)',
                  border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
                  contentPadding: EdgeInsets.all(12),
                ),
                onChanged: (v) => draft.notes = v,
              ),
              const SizedBox(height: 16),
              _Recommendations(draft: draft),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(_FormResult.draft(draft..doctor = _doctorCtrl.text..hospital = _hospitalCtrl.text..notes = _notesCtrl.text)),
                      child: const Text('Save Draft'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _canSubmit ? () => _submit(context) : null,
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.forestGreen, foregroundColor: Colors.white),
                      child: const Text('Book Appointment'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool get _canSubmit => _finalDraft != null;
  Appointment? get _finalDraft {
    draft
      ..doctor = _doctorCtrl.text
      ..hospital = _hospitalCtrl.text
      ..notes = _notesCtrl.text;
    return draft.toFinal();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final current = draft.dateTime ?? now;
    final picked = await showDatePicker(
      context: context,
      initialDate: current.isBefore(now) ? now : current,
      firstDate: now,
      lastDate: now.add(const Duration(days: 180)),
    );
    if (picked != null) setState(() => draft.dateTime = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: draft.timeOfDay ?? TimeOfDay.now(),
    );
    if (picked != null) setState(() => draft.timeOfDay = picked);
  }

  void _addSymptom() {
    final v = _symptomCtrl.text.trim();
    if (v.isEmpty) return;
    if (!draft.symptoms.contains(v)) {
      setState(() => draft.symptoms.add(v));
    }
    _symptomCtrl.clear();
  }

  void _submit(BuildContext context) {
    final appt = _finalDraft;
    if (appt == null) return;
    Navigator.of(context).pop(_FormResult.finalized(appt));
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textGray)),
                  const SizedBox(height: 2),
                  Text(value, style: const TextStyle(fontSize: 14, color: AppColors.textDark)),
                ],
              ),
            ),
            const Icon(Icons.keyboard_arrow_down, color: AppColors.textGray),
          ],
        ),
      ),
    );
  }

  Widget _input({required String label, required TextEditingController controller, required ValueChanged<String> onChanged, required IconData icon}) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.forestGreen),
        border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
      onChanged: onChanged,
    );
  }
}

class _Recommendations extends StatelessWidget {
  final DraftAppointment draft;
  const _Recommendations({required this.draft});

  @override
  Widget build(BuildContext context) {
    final date = draft.dateTime;
    final time = draft.timeOfDay;

    List<Widget> items = [];

    if (date != null && time != null) {
      final morning = time.hour < 12;
      items.add(_recRow(Icons.check_circle, 'You are booking for ${_fmtDate(date)} at ${_fmtTime(time)} (${morning ? 'morning' : 'evening'})'));

      if (!morning) {
        items.add(_recRow(Icons.lightbulb, 'Evening slots are popular. Aim to arrive 10 mins early.'));
      } else {
        items.add(_recRow(Icons.local_cafe, 'Have a light meal and water before your visit.'));
      }
    }

    if (draft.symptoms.isNotEmpty) {
      items.add(_recRow(Icons.assignment, 'Bring previous prescriptions or lab reports if available.'));
    }

    if (items.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.softGreenTint,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.veryLightGreen),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Recommendations', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textDark)),
          const SizedBox(height: 8),
          ...items,
        ],
      ),
    );
  }

  Widget _recRow(IconData i, String t) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [Icon(i, color: AppColors.forestGreen, size: 18), const SizedBox(width: 8), Expanded(child: Text(t, style: const TextStyle(fontSize: 13, color: AppColors.textDark)))]),
      );

  String _fmtDate(DateTime d) => '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  String _fmtTime(TimeOfDay t) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${(t.hour % 12 == 0 ? 12 : t.hour % 12)}:${two(t.minute)} ${t.hour >= 12 ? 'PM' : 'AM'}';
  }
}

class _FormResult {
  final bool isDraft;
  final DraftAppointment? draft;
  final Appointment? appointment;
  _FormResult._(this.isDraft, this.draft, this.appointment);
  factory _FormResult.draft(DraftAppointment d) => _FormResult._(true, d, null);
  factory _FormResult.finalized(Appointment a) => _FormResult._(false, null, a);
}
