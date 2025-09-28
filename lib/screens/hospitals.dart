import 'package:flutter/material.dart';
import '../shared/app_colors.dart';
import '../shared/appointment_store.dart';

class HospitalFinderScreen extends StatefulWidget {
  const HospitalFinderScreen({Key? key}) : super(key: key);

  @override
  State<HospitalFinderScreen> createState() => _HospitalFinderScreenState();
}

class _HospitalFinderScreenState extends State<HospitalFinderScreen> {
  String? selectedType;
  String? selectedTherapy;
  double minRating = 0.0;

  final List<String> hospitalTypes = [
    'Ayurveda Centre',
    'Wellness Center',
    'General Hospital',
  ];
  final List<String> therapies = [
    'Panchakarma',
    'Herbal Medicine',
    'Yoga Therapy',
    'Detoxification',
    'Skin Care',
    'Joint Treatment',
    'Mental Wellness',
    'Digestive Care',
    
    "Women's Health",
  ];
  final TextEditingController searchController = TextEditingController();

  final List<Hospital> hospitals = [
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.pureWhite,
      appBar: AppBar(
        title: const Text('Find Hospitals'),
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: searchController,
                    decoration: const InputDecoration(
                      hintText: 'Search hospitals, treatments...',
                      prefixIcon: Icon(Icons.search, color: AppColors.forestGreen),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.all(16),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Filter button
                PopupMenuButton<String>(
                  icon: const Icon(Icons.filter_list, color: AppColors.forestGreen),
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      child: DropdownButton<String>(
                        value: selectedType,
                        hint: const Text('Type'),
                        items: hospitalTypes.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                        onChanged: (v) => setState(() => selectedType = v),
                      ),
                    ),
                    PopupMenuItem(
                      child: DropdownButton<String>(
                        value: selectedTherapy,
                        hint: const Text('Therapy'),
                        items: therapies.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                        onChanged: (v) => setState(() => selectedTherapy = v),
                      ),
                    ),
                    PopupMenuItem(
                      child: Row(
                        children: [
                          const Text('Min Rating'),
                          Expanded(
                            child: Slider(
                              value: minRating,
                              min: 0,
                              max: 5,
                              divisions: 10,
                              label: minRating.toStringAsFixed(1),
                              onChanged: (v) => setState(() => minRating = v),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: Builder(
              builder: (context) {
                final filtered = hospitals.where((h) {
                  final matchesSearch = h.name.toLowerCase().contains(searchController.text.toLowerCase()) || h.address.toLowerCase().contains(searchController.text.toLowerCase());
                  final matchesType = selectedType == null || h.name.toLowerCase().contains(selectedType!.toLowerCase());
                  final matchesTherapy = selectedTherapy == null || h.specialties.any((s) => s.toLowerCase().contains(selectedTherapy!.toLowerCase()));
                  final matchesRating = h.rating >= minRating;
                  return matchesSearch && matchesType && matchesTherapy && matchesRating;
                }).toList();
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final hospital = filtered[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: AppColors.pureWhite,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 2)),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(color: AppColors.veryLightGreen, borderRadius: BorderRadius.circular(25)),
                                  child: Icon(hospital.icon, color: AppColors.forestGreen, size: 24),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(hospital.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                                      Text(hospital.address, style: const TextStyle(fontSize: 12, color: AppColors.textGray)),
                                    ],
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(Icons.star, color: Colors.amber, size: 16),
                                        Text(hospital.rating.toString(), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                                      ],
                                    ),
                                    Text(hospital.distance, style: const TextStyle(fontSize: 12, color: AppColors.textGray)),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: hospital.specialties
                                  .map((s) => Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(color: AppColors.veryLightGreen, borderRadius: BorderRadius.circular(12)),
                                        child: Text(s, style: const TextStyle(fontSize: 12, color: AppColors.forestGreen)),
                                      ))
                                  .toList(),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(color: AppColors.forestGreen),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                    ),
                                    onPressed: () => _openHospitalDetails(context, hospital),
                                    child: const Text('View Details', style: TextStyle(color: AppColors.forestGreen)),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () => Navigator.push(
                                      context,
                                      MaterialPageRoute(builder: (_) => BookingScreen(hospital: hospital)),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.forestGreen,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                    ),
                                    child: const Text('Book Now'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _openHospitalDetails(BuildContext context, Hospital hospital) {
    final mapsQuery = Uri.encodeComponent('${hospital.name} ${hospital.address}');
    final url = 'https://www.google.com/maps/search/?api=1&query=$mapsQuery';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        builder: (_, controller) => Container(
          decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: ListView(
              controller: controller,
              children: [
                Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.veryLightGreen, borderRadius: BorderRadius.circular(2)))),
                const SizedBox(height: 12),
                Text(hospital.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                const SizedBox(height: 8),
                Row(children: [
                  const Icon(Icons.location_on, color: AppColors.forestGreen),
                  const SizedBox(width: 8),
                  Expanded(child: Text(hospital.address, style: const TextStyle(color: AppColors.textDark))),
                ]),
                const SizedBox(height: 12),
                GestureDetector(
                  onTap: () => _openGoogleMaps(url),
                  child: Container(
                    height: 180,
                    decoration: BoxDecoration(
                      color: AppColors.softGreenTint,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.veryLightGreen),
                    ),
                    alignment: Alignment.center,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(Icons.map, color: AppColors.forestGreen, size: 40),
                        SizedBox(height: 8),
                        Text('Tap to open location in Google Maps', style: TextStyle(color: AppColors.textGray)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: () => _openGoogleMaps(url),
                  icon: const Icon(Icons.directions),
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.forestGreen, foregroundColor: Colors.white, minimumSize: const Size(double.infinity, 48)),
                  label: const Text('Open in Google Maps'),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openGoogleMaps(String url) async {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Opening Google Maps...')));
  }
}

class Hospital {
  final String name;
  final String address;
  final List<String> specialties;
  final double rating;
  final String distance;
  final IconData icon;

  Hospital({
    required this.name,
    required this.address,
    required this.specialties,
    required this.rating,
    required this.distance,
    required this.icon,
  });
}

class BookingScreen extends StatefulWidget {
  final Hospital hospital;
  const BookingScreen({Key? key, required this.hospital}) : super(key: key);

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  DateTime selectedDate = DateTime.now();
  String selectedTime = '';
  String selectedDoctor = '';

  final List<String> timeSlots = const ['9:00 AM', '10:00 AM', '11:00 AM', '2:00 PM', '3:00 PM', '4:00 PM'];
  final List<String> doctors = const ['Dr. Priya Sharma', 'Dr. Rajesh Kumar', 'Dr. Meera Patel'];

  DateTime _parseTime(DateTime date, String time) {
    final parts = time.split(' ');
    final hm = parts[0].split(':');
    int hour = int.parse(hm[0]);
    final minute = int.parse(hm[1]);
    final ampm = parts[1];
    if (ampm.toUpperCase() == 'PM' && hour != 12) hour += 12;
    if (ampm.toUpperCase() == 'AM' && hour == 12) hour = 0;
    return DateTime(date.year, date.month, date.day, hour, minute);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Book Appointment')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: AppColors.softGreenTint, borderRadius: BorderRadius.circular(16)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.hospital.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark)),
                  const SizedBox(height: 4),
                  Text(widget.hospital.address, style: const TextStyle(fontSize: 14, color: AppColors.textGray)),
                ],
              ),
            ),
            const SizedBox(height: 24),
            const Text('Select Doctor', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: doctors.map((d) {
                final sel = d == selectedDoctor;
                return ChoiceChip(
                  label: Text(d),
                  selected: sel,
                  onSelected: (_) => setState(() => selectedDoctor = d),
                  selectedColor: AppColors.forestGreen,
                  labelStyle: TextStyle(color: sel ? Colors.white : AppColors.textDark),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            const Text('Select Time', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textDark)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: timeSlots.map((t) {
                final sel = t == selectedTime;
                return GestureDetector(
                  onTap: () => setState(() => selectedTime = t),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: sel ? AppColors.forestGreen : AppColors.lightCream,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: sel ? AppColors.forestGreen : AppColors.veryLightGreen),
                    ),
                    child: Text(t, style: TextStyle(color: sel ? Colors.white : AppColors.textDark)),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: (selectedDoctor.isEmpty || selectedTime.isEmpty)
                  ? null
                  : () {
                      final dt = _parseTime(selectedDate, selectedTime);
                      AppointmentStore.instance.add(BookedAppointment(doctor: selectedDoctor, hospital: widget.hospital.name, dateTime: dt));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Appointment booked successfully!')),
                      );
                      Navigator.pop(context);
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.forestGreen,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 56),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Confirm Booking'),
            ),
          ],
        ),
      ),
    );
  }
}
