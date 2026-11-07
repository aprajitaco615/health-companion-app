class DoctorContact { 
  final String id; 
  String name; 
  String? speciality; 
  String? phone; 

  DoctorContact( { 
    String? id, 
    required this.name, 
    this.speciality, 
    this.phone, 
  }) : id = id?? 'doc_${DateTime.now().microsecondsSinceEpoch}';
}

class HealthProfile{ 
  List<String> conditions; 
  List<String> allergies; 
  List<DoctorContact> doctors; 

  HealthProfile({
    List<String>? conditions, 
    List<String>? allergies, 
    List<DoctorContact>? doctors, 
  }) : conditions = conditions?? [], 
       allergies = allergies?? [], 
       doctors = doctors?? []; 
}


final HealthProfile sampleHealthProfile = HealthProfile( 
  conditions : ['Hypertension', 'Type 2 Diabetes'], 
  allergies : ['Penicillin', 'Seasonal pollen'], 
  doctors : [DoctorContact(name: "Dr.Sharma", phone: "9428323426"), DoctorContact(name: "Dr. Reddy", phone: "6360040740"),]
);

