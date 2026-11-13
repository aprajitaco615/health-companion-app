//APPOINTMENT CLASS //
class Appointment { 
  final String id;
   String docName ; 
   String? appointmentType; //eg routine checkup 
   DateTime? dateTime; //tiimestamp for upcoming/visited appointments 
   DateTime? bookByDate; //deadline date for booking appointment
   String? notes;
   AppointmentStatus status; 
  List<FollowUpTask> followUpTasks;
 

 Appointment({
  String? id,
  required this.docName, 
  this.appointmentType, 
  this.bookByDate, 
  this.dateTime, 
  this.notes,
  this.status = AppointmentStatus.upcoming,
  List<FollowUpTask>? followUpTask,
}) : id = id?? 'app_${DateTime.now().microsecondsSinceEpoch}', 
followUpTasks = followUpTask ?? []; 

//to get a formatted datetime to handle if the string is null to make it workable for display in cards 
//(Note: Text field in a Card cannot take a nullable type)

String get formattedDateTime{ 
  if (dateTime == null) return 'No date set'; 

  final now = DateTime.now(); 
  final today = DateTime(now.year, now.month, now.day);
  final appointmentDate = DateTime(dateTime!.year, dateTime!.month, dateTime!.day);

  final difference = appointmentDate.difference(today).inDays; 

  String dayPrefix; 
  if (difference == 0){
    dayPrefix = 'Today'; 
  } 
  else if (difference == 1 ){
    dayPrefix = 'Tomorrow';
  }
  else { 
    const weekdays = ['Mon', 'Tue', 'Wed','Thu', 'Fri', 'Sat', 'Sun' ];
    dayPrefix = weekdays[dateTime!.weekday - 1];
  }

final hour = dateTime!.hour ; 
final minute = dateTime!.minute.toString().padLeft(2, '0'); 
final period = hour >= 12 ? 'PM' : 'AM'; 
final formattedHour = hour == 0? 12 : (hour >12 ? hour - 12 : hour);

return '$dayPrefix . $formattedHour:$minute $period';

}



//to check if appointment is upcoming soon (today or tomorrow)
bool get isUpcomingSoon{ 
  if (status != AppointmentStatus.upcoming || dateTime == null) {
  return false ; } 


  final now = DateTime.now(); 
  final today = DateTime(now.year, now.month, now.day);
  final appointmentDate = DateTime(dateTime!.year, dateTime!.month, dateTime!.day);

  final diffDays = appointmentDate.difference(today).inDays; //compares the direct calendar days 
  // ~/ is integer division . 1000*60*60*24 is the number of milliseconds in one day. dividing the difference in milliseconds of the appointment and of today and then doing floor division ensures we get the exact number of calendar days difference. 
  return diffDays >= 0 && diffDays <=1; 

  }


//to make a 'toBook' app as booked - helper method 
void markAsBooked(DateTime confirmedDate){
  dateTime = confirmedDate; 
  status = AppointmentStatus.upcoming;
}

void markAsVisited ({ 
  String? consultationNotes, 
  List<FollowUpTask>? newTasks,
})


{ 
  status = AppointmentStatus.visited; 
  if (consultationNotes!=null && consultationNotes.isNotEmpty){ 
    notes = consultationNotes; 
  }

  if (newTasks!=null && newTasks.isNotEmpty){
    followUpTasks.addAll(newTasks);
  }
}

Map<String, dynamic> toJson() {
    return {
      'id': id,
      'docName': docName,
      'appointmentType': appointmentType,
      'dateTime': dateTime?.toIso8601String(),
      'bookByDate': bookByDate?.toIso8601String(),
      'notes': notes,
      'status': status.name,
      'followUpTasks': followUpTasks.map((t) => t.toJson()).toList(),
    };
  }

  factory Appointment.fromJson(Map<String, dynamic> json) {
    return Appointment(
      id: json['id'],
      docName: json['docName'],
      appointmentType: json['appointmentType'],
      dateTime: json['dateTime'] != null ? DateTime.parse(json['dateTime']) : null,
      bookByDate: json['bookByDate'] != null ? DateTime.parse(json['bookByDate']) : null,
      notes: json['notes'],
      status: AppointmentStatus.values.byName(json['status']),
      followUpTask: (json['followUpTasks'] as List)
          .map((t) => FollowUpTask.fromJson(t))
          .toList(),
    );
  }



}

//Sample Data 
final List<Appointment> sampleAppointment = [
  Appointment(
    id : 'app_1',
    docName : 'Dr. Sharma', 
    appointmentType : 'Routine checkup', 
    dateTime : DateTime.now().add(const Duration (days : 1)).copyWith(
      hour : 10, 
      minute : 30, 
      second : 0,
    ), 
    notes : 'Ask about recent headaches', 
    status : AppointmentStatus.upcoming, 
    ),

    Appointment(
    id : 'app_2',
    docName : 'Dr. Das', 
    appointmentType : 'Blood work', 
    bookByDate : DateTime.now().add(const Duration (days : 1)).copyWith(
      hour : 16, 
      minute : 00, 
      second : 0,
    ),  
    status : AppointmentStatus.toBook, 
    ),

    Appointment(
    id : 'app_3',
    docName : 'Dr. Sharma', 
    appointmentType : 'Routine checkup', 
    dateTime : DateTime.now().add(const Duration (days : 1)).copyWith(
      hour : 13, 
      minute : 30, 
      second : 0,
    ), 
    followUpTask: [FollowUpTask(appointmentId: "app_3", title: "Schedule the next check up by next month")],
    notes : 'Ask about recent headaches', 
    status : AppointmentStatus.visited, 
    ),

];


//enum to decide which category the appointment belongs in 

enum AppointmentStatus{ 
  toBook, 
  upcoming, 
  visited,
}


//Follow up Task class 

class FollowUpTask { 
  final String id; 
  final String appointmentId; //to link it to parent appointment 
  String title; 
  DateTime? dueDate; 
  bool isCompleted; 

  FollowUpTask({ 
    String? id, 
    required this.appointmentId, 
    required this.title, 
    this.dueDate, 
    this.isCompleted = false, 
  }) : id = id?? 'task_${DateTime.now().microsecondsSinceEpoch}';

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'appointmentId': appointmentId,
      'title': title,
      'dueDate': dueDate?.toIso8601String(),
      'isCompleted': isCompleted,
    };
  }

  factory FollowUpTask.fromJson(Map<String, dynamic> json) {
    return FollowUpTask(
      id: json['id'],
      appointmentId: json['appointmentId'],
      title: json['title'],
      dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate']) : null,
      isCompleted: json['isCompleted'] ?? false,
    );
  }

}