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

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'specialty': speciality,
      'phone': phone,
    };
  }

  factory DoctorContact.fromJson(Map<String, dynamic> json) {
    return DoctorContact(
      id: json['id'],
      name: json['name'],
      speciality: json['specialty'],
      phone: json['phone'],
    );
  }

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

       Map<String, dynamic> toJson() {
    return {
      'conditions': conditions,
      'allergies': allergies,
      'doctors': doctors.map((d) => d.toJson()).toList(),
    };
  }

  factory HealthProfile.fromJson(Map<String, dynamic> json) {
    return HealthProfile(
      conditions: List<String>.from(json['conditions'] ?? []),
      allergies: List<String>.from(json['allergies'] ?? []),
      doctors: (json['doctors'] as List? ?? [])
          .map((d) => DoctorContact.fromJson(d))
          .toList(),
    );
  }
}


final HealthProfile sampleHealthProfile = HealthProfile( 
  conditions : ['Hypertension', 'Type 2 Diabetes'], 
  allergies : ['Penicillin', 'Seasonal pollen'], 
  doctors : [DoctorContact(name: "Dr.Sharma", phone: "9428323426", speciality: "Gynac"), DoctorContact(name: "Dr. Reddy", phone: "6360040740"),]
);

