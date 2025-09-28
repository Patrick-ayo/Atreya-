import 'package:flutter/material.dart';

class BookedAppointment {
  final String doctor;
  final String hospital;
  final DateTime dateTime;

  BookedAppointment({required this.doctor, required this.hospital, required this.dateTime});
}

class AppointmentStore extends ChangeNotifier {
  AppointmentStore._();
  static final AppointmentStore instance = AppointmentStore._();

  final List<BookedAppointment> _scheduled = [];

  List<BookedAppointment> get scheduled => List.unmodifiable(_scheduled);

  void add(BookedAppointment a) {
    _scheduled.add(a);
    notifyListeners();
  }

  void remove(BookedAppointment a) {
    _scheduled.remove(a);
    notifyListeners();
  }

  void clear() {
    _scheduled.clear();
    notifyListeners();
  }
}
