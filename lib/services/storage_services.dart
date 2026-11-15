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

  
}