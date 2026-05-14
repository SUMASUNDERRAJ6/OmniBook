import 'package:flutter/material.dart';
import '../models/service.dart';
import '../models/booking.dart';
import '../data/mock_bookings.dart';

// Provider class → manages app state (services + bookings)
class BookingProvider extends ChangeNotifier {
  // Stores selected services by user
  final List<Service> _selectedServices = [];

  // Stores all bookings (initialized with mock data)
  final List<Booking> _bookings = [...getMockBookings()];

  // Getter → expose selected services safely
  List<Service> get selectedServices => List.unmodifiable(_selectedServices);

  // Getter → expose bookings safely
  List<Booking> get bookings => List.unmodifiable(_bookings);

  // Add or remove service from selection
  void toggleService(Service service) {
    if (_selectedServices.contains(service)) {
      _selectedServices.remove(service); // remove if already selected
    } else {
      _selectedServices.add(service); // add if not selected
    }
    notifyListeners(); // update UI
  }

  // Check if a service is selected (for UI highlight)
  bool isSelected(Service service) {
    return _selectedServices.contains(service);
  }

  // Calculate total duration of selected services
  int get totalDuration =>
      _selectedServices.fold(0, (sum, s) => sum + s.duration);

  // Calculate total price of selected services
  double get totalPrice =>
      _selectedServices.fold(0.0, (sum, s) => sum + s.price);

  // Add new booking
  void addBooking(Booking booking) {
    _bookings.add(booking);
    notifyListeners(); // update UI
  }

  // Remove booking using unique ID
  void removeBooking(Booking booking) {
    _bookings.removeWhere((b) => b.id == booking.id);
    notifyListeners(); // update UI
  }

  // Clear selected services (reset UI selection)
  void clearSelection() {
    if (_selectedServices.isEmpty) return;
    _selectedServices.clear();
    notifyListeners();
  }

  // Reset entire app state (services + bookings)
  void resetAll() {
    _selectedServices.clear();
    _bookings
      ..clear()
      ..addAll(getMockBookings()); // reload mock data
    notifyListeners();
  }
}
