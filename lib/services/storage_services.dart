import 'dart:convert'; 
import 'package:shared_preferences/shared_preferences.dart';
import '../models/medication.dart';
import '../models/appointments.dart';
import '../models/health_info.dart';

class StorageService {
  static const String medsKey = 'saved_medications';
  static const String appointmentsKey = 'saved_appointments';
  static const String healthKey = 'saved_health_profile';
  static const String lastOpenedKey = 'last_opened_date';

  // 1. MEDICATIONS 
  Future<void> saveMedications(List<Medication> medications) async {
    final prefs = await SharedPreferences.getInstance();
    // Convert List<Medication> to a List to a JSON String
    final String encoded = jsonEncode(medications.map((m) => m.toJson()).toList());
    await prefs.setString(medsKey, encoded);
  }

  Future<List<Medication>> loadMedications() async {
    final prefs = await SharedPreferences.getInstance();
    final String? rawData = prefs.getString(medsKey);

    // If nothing is saved yet (first app launch), load the sample data and save it
    if (rawData == null) {
      final initialList = List<Medication>.from(sampleMedication);
      await saveMedications(initialList);
      return initialList;
    }

    // Decode JSON String to a List<dynamic> to a List<Medication>
    final List<dynamic> decoded = jsonDecode(rawData);
    return decoded.map((item) => Medication.fromJson(item)).toList();
  }

  // 2. APPOINTMENTS 
  Future<void> saveAppointments(List<Appointment> appointments) async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(appointments.map((a) => a.toJson()).toList());
    await prefs.setString(appointmentsKey, encoded);
  }

  Future<List<Appointment>> loadAppointments() async {
    final prefs = await SharedPreferences.getInstance();
    final String? rawData = prefs.getString(appointmentsKey);

    if (rawData == null) {
      final initialList = List<Appointment>.from(sampleAppointment);
      await saveAppointments(initialList);
      return initialList;
    }

    final List<dynamic> decoded = jsonDecode(rawData);
    return decoded.map((item) => Appointment.fromJson(item)).toList();
  }

// 3. HEALTH PROFILE 
  Future<void> saveHealthProfile(HealthProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(profile.toJson());
    await prefs.setString(healthKey, encoded);
  }

  Future<HealthProfile> loadHealthProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final String? rawData = prefs.getString(healthKey);

    if (rawData == null) {
      await saveHealthProfile(sampleHealthProfile);
      return sampleHealthProfile;
    }

    final Map<String, dynamic> decoded = jsonDecode(rawData);
    return HealthProfile.fromJson(decoded);
  }

  // 4. DAILY DOSE RESET CHECK
     /* Compares today's calendar date with the last saved open date.
        If a new day has started, resets all medication doses to untaken. */
  Future<void> resetDosesIfNewDay(List<Medication> medications) async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final todayString = '${now.year}-${now.month}-${now.day}';
    final String? lastOpened = prefs.getString(lastOpenedKey);

    if (lastOpened != todayString) {
      for (final med in medications) {
        for (final dose in med.doses) {
          dose.isTaken = false;
        }
      }
      await saveMedications(medications);
      await prefs.setString(lastOpenedKey, todayString);
    }
  }
 
   
}