import 'package:flutter/material.dart';

class Dose{ 
  final String id ; //unique id to identify each dose and mark them separately 
  final String medicationId; //links the dose to the parent Med ID
  TimeOfDay time; //formats into proper time to use in flutter's time picker
  bool isTaken;  //taken or not 
  bool reminderEnabled;  //reminder is on or not 

  Dose({
    String? id, 
    required this.medicationId, 
    required this.time, 
    this.isTaken = false, 
    this.reminderEnabled = true, 
  }) : id = id ?? '${medicationId}_dose${DateTime.now().microsecondsSinceEpoch.toString()}';


  Map<String, dynamic> toJson(){
    return{
      'id' : id, 
      'medicationId' : medicationId, 
      'hour' : time.hour, 
      'minute': time.minute, 
      'isTaken' : isTaken, 
      'reminderEnabled' : reminderEnabled,  
    };
  }

  factory Dose.fromJson(Map<String, dynamic> json){
    return Dose(
      id : json['id'], 
      medicationId: json['medicationId'], 
      time: TimeOfDay(hour:json['hour'], minute:json['minute']), 
      isTaken : json['isTaken']?? false, 
      reminderEnabled: json['reminderEnabled'] ?? true,

    );

  }

}

class Medication{ 
  final String id;
  String name;  //name of med
  String dosage; //amount 
  List<int> scheduledDays; /*the days it is scheduled on
  1 for monday to 7 for sunday ( like the DateTime.now().weekday 
  which also stores the days as numbers )
  so that the check is easier */

  List<Dose> doses; //list of all the times of doses
  String? notes; //any optional notes
  bool isActive; //If med is still being taken 

  Medication({
    String? id,
    required this.name, 
    required this.dosage, 
    List<int>? scheduledDays, 
    List<Dose>? doses, 
    this.notes, 
    this.isActive = true,

  }): id = id ?? DateTime.now().microsecondsSinceEpoch.toString(), 
  scheduledDays = scheduledDays ?? [1, 2, 3, 4, 5, 6, 7], 
  doses = doses?? []; 

  int get dosesPerDay => doses.length; //calculate the doses per day with length to avoid any mismatches  

  Map<String, dynamic> toJson(){
    return{
      'id' : id, 
      'name' : name, 
      'dosage' : dosage, 
      'scheduledDays' : scheduledDays, 
      'doses' : doses.map((d) => d.toJson()).toList(), 
      'notes' : notes, 
      'isActive' : isActive,
    }; 
  }

factory Medication.fromJson(Map<String, dynamic> json) {
    return Medication(
      id: json['id'],
      name: json['name'],
      dosage: json['dosage'],
      scheduledDays: List<int>.from(json['scheduledDays']),
      doses: (json['doses'] as List).map((d) => Dose.fromJson(d)).toList(),
      notes: json['notes'],
      isActive: json['isActive'] ?? true,
    );
  }


}


final List<Medication> sampleMedication = [
  Medication(
    id: 'med_1',
    name: 'Lisinopril',
    dosage: '10 mg · 1 tablet',
    scheduledDays: [1, 2, 3, 4, 5, 6, 7],
    doses: [
      Dose(
        id: 'dose_1_1',
        medicationId: 'med_1',
        time: const TimeOfDay(hour: 8, minute: 0),
        isTaken: false,
        reminderEnabled: true,
      ),
    ],
  ),
  Medication(
    id: 'med_2',
    name: 'Metformin',
    dosage: '500 mg · 1 tablet',
    scheduledDays: [1, 3, 5, 6],
    doses: [
      Dose(
        medicationId: 'med_2',
        id: 'dose_2_1',
        time: const TimeOfDay(hour: 7, minute: 30),
        isTaken: true,
        reminderEnabled: true,
      ),
      Dose(
        id: 'dose_2_2',
        medicationId: 'med_2',
        time: const TimeOfDay(hour: 19, minute: 0),
        isTaken: false,
        reminderEnabled: true,
      ),
    ],
    notes: 'Take after food',
  ),
];


