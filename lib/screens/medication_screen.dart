import 'package:flutter/material.dart'; 
import '../models/medication.dart'; 

class MedicationScreen extends StatefulWidget{ 
  final List<Medication> medications; 
  final VoidCallback onDataChanged; 
  final GlobalKey<MedicationScreenState>? internalKey;

  const MedicationScreen({
    super.key, 
    required this.medications, 
    required this.onDataChanged,
    this.internalKey, 
  }); 

  @override 
  State<MedicationScreen> createState() => MedicationScreenState(); 

}

class MedicationScreenState extends State <MedicationScreen>{ 
  static const brandGreen = Color.fromARGB(255, 77, 147, 112); 

  // --- CHANGE: Add this helper inside _MedicationScreenState ---
  void toggleMedicationReminder(Medication med, bool enabled) {
    setState(() {
      for (final dose in med.doses) {
        dose.reminderEnabled = enabled;
      }
    });
    widget.onDataChanged(); // Saves to SharedPreferences & resyncs notifications
  }

  //to display scheduled days 
  String formatDays(List<int> days){ 
    if (days.length == 7) return 'Every day'; 
    const dayNames = {1:'Mon', 2:'Tue', 3:'Wed', 4:'Thu', 5:'Fri', 6:'Sat', 7:'Sun'};
    final sorted = List<int>.from(days)..sort(); 
    return sorted.map((d) => dayNames[d]).join(', '); 
  }


  //Dialog to create new medication 
  void openAddMedicationModal(){ 
    showModalBottomSheet(
    context: context, 
    isScrollControlled:true,
    shape : const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top : Radius.circular(20)), 
    ), 
    builder : (ctx) => AddMedicationSheet(
      onSave : (newMed){
        setState((){
          widget.medications.add(newMed); 
          }); 
          widget.onDataChanged(); 
          }
        ), 
      ); 
  }
  void deleteMedication(Medication med){
    setState((){
      widget.medications.removeWhere((item) => item.id == med.id);
    });
    widget.onDataChanged();
  }



  @override 
  Widget build(BuildContext context){
    return Scaffold(
      appBar : AppBar(
        automaticallyImplyLeading: false,
        title : const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children : [
            Text(
              'MEDICATION OUTLINE', 
              style : TextStyle(fontSize : 11, letterSpacing: 1.1, color : Colors.grey), 
              ), 
              Text('Medications', 
              style : TextStyle(fontWeight: FontWeight.bold, fontSize : 20), 
              ), 
            ], 
          ),
          actions : [
            Padding(
              padding: const EdgeInsets.only(right :12),
              child : ElevatedButton.icon(
                onPressed: openAddMedicationModal, 
                style : ElevatedButton.styleFrom(
                  backgroundColor : brandGreen, 
                  foregroundColor: Colors.white, 
                  shape : RoundedRectangleBorder(borderRadius : BorderRadiusGeometry.circular(8)), 
                  padding : const EdgeInsets.symmetric(horizontal: 12, vertical: 8), 
                ), 
                icon : const Icon(Icons.add, size : 16), 
                label : const Text ('Add medication', style : TextStyle(fontSize: 12)), 
                ), 
                ), 
          ],
      ), 

      body : widget.medications.isEmpty? const Center (child : 
      Text('No medications added yet.\nTap "+Add medication" to get started!', 
      textAlign: TextAlign.center,
      style : TextStyle(color : Colors.grey),
      ),
      )
      : ListView.builder(
        physics:const ClampingScrollPhysics(), 
        padding:  const EdgeInsets.all(16), 
        itemCount : widget.medications.length, 
        itemBuilder : (context, index){
        final med = widget.medications[index]; 
        return buildMedicationCard(med); 
      },
      ),


    );
  }

  Widget buildMedicationCard(Medication med){ 
    return Card(
      margin : const EdgeInsets.only(bottom:14), 
      elevation : 0.5, 
      shape : RoundedRectangleBorder(borderRadius: BorderRadiusGeometry.circular(12)), 
      child : Padding(
        padding: const EdgeInsets.all(16),
        child : Column (
          crossAxisAlignment: CrossAxisAlignment.start,
          children : [
            Row( //Top row with Icon, Name/Dose, Active Pill, Delete
              crossAxisAlignment: CrossAxisAlignment.start,
              children : [
                const Icon(Icons.medication_outlined, color : brandGreen, size : 28), 
                const SizedBox(width: 12,), 
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children : [
                      Text (
                        med.name, 
                        style : const TextStyle(fontWeight : FontWeight.bold, fontSize:16),
                      ), 
                      const SizedBox(height: 2,), 
                      Text(
                        med.dosage, 
                        style : TextStyle(color : Colors.grey.shade700, fontSize : 13)), 

                    ], 
                    ), 
                    ), 

                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color : brandGreen.withValues(alpha: 0.12), 
                        borderRadius: BorderRadius.circular(12), 
                        ), 
                        
                      child : const Text('Active', 
                      style : TextStyle (fontSize :11, fontWeight: FontWeight.bold, color : brandGreen), 

                        ),
                        ),

                        const SizedBox(width : 4), 
                        IconButton(icon: const Icon(Icons.delete_outline, size:20, color : Colors.grey, ), 
                        onPressed: () => deleteMedication(med),
                        tooltip: 'Delete medication', 
                        visualDensity: VisualDensity.compact,),  
                    
              ], 
            ), 

            
            const Divider(height: 20,), 

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children : [
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Dose Times', style: TextStyle(fontSize: 10, color : Colors.grey, fontWeight: FontWeight.bold)), 
                  const SizedBox(height: 4,), 
                  Text(med.doses.map((d)=>d.time.format(context)).join(', '), 
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13), 
                  )
                ],))
              ]),

              const SizedBox(height: 12,),

              Row(crossAxisAlignment: CrossAxisAlignment.start,
              children : [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Schedule', style: TextStyle(fontSize: 10, color : Colors.grey, fontWeight: FontWeight.bold)), 
                  const SizedBox(height: 4,), 
                  Text(formatDays(med.scheduledDays), 
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ), 
                ], 
                  ), 
                ),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text ('Reminder', 
                      style: TextStyle(
                        fontSize: 10, 
                        color: Colors.grey, 
                        fontWeight: FontWeight.bold),
                        ),

                      Row(
                        children: 
                        [Transform.scale(
                          scale: 0.6, alignment: Alignment.topLeft,
                          child : 
                          Switch(
                          value : med.doses.any((d)=>d.reminderEnabled), 
                          activeThumbColor: brandGreen,
                          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          onChanged: (val) => toggleMedicationReminder(med, val),
                          ),
                        ),
                        const SizedBox(width: 2,), 

                        Text(
                          med.doses.any((d) => d.reminderEnabled) ? 'On' : 'Off',
                          style: const TextStyle(fontSize: 13),
                        )
                      ],
                    )
                    ],
                    ), 
                    ),
              ], 
              ),
          ], 
        ),  
      ),       
         
    ); 
    
  }

}



//To ADD NEW MEDICATION 
class AddMedicationSheet extends StatefulWidget{
  final Function(Medication) onSave; 
  const AddMedicationSheet({super.key, required this.onSave}); 

  @override 
  State<AddMedicationSheet> createState() => AddMedicationSheetState(); 
}

class AddMedicationSheetState extends State<AddMedicationSheet>{
  static const brandGreen = Color.fromARGB(255, 77, 147, 112); 

  final nameController = TextEditingController(); 
  final dosageController = TextEditingController(); 
  final notesController = TextEditingController();
  String? errorMessage;

  int timesPerDay = 1; 
  late List<TimeOfDay> selectedTimes; 
  final List<int> selectedDays = [1, 2, 3, 4, 5, 6, 7]; //everyday by default 

  @override
  void initState(){
      super.initState(); 
      selectedTimes = [const TimeOfDay(hour: 8, minute: 0)]; //default first dose at 8 am 
    }
  

  void updateFrequency(int count){ 
    setState((){
      timesPerDay = count; 
      if (selectedTimes.length<count){
        final last = selectedTimes.isNotEmpty? selectedTimes.last : const TimeOfDay(hour: 8,  minute: 0);
        while (selectedTimes.length <count){
          selectedTimes.add(TimeOfDay(hour: (last.hour+5*selectedTimes.length)%24, minute: 0)); //defaults every dose 5 hours after the last dose
        }
      } else if (selectedTimes.length>count){
        selectedTimes = selectedTimes.sublist(0, count); 
      }

    });
  }

  Future<void> pickTime(int i) async{ 
    final picked = await showTimePicker(
      context: context, 
      initialTime: selectedTimes[i], 
      );

      if (picked!=null){
        setState((){
          selectedTimes[i] = picked; 
        });
      }
  }

  void save() { 
    final name = nameController.text.trim(); 
    final dosage = dosageController.text.trim(); 

    if (name.isEmpty || dosage.isEmpty){
      setState((){
        errorMessage = "Please enter both medication name and dosage!";
        }
      );
      return ; 
    }

    setState(() {
      errorMessage = null; 
    });

    final newMedId = 'med_${DateTime.now().microsecondsSinceEpoch}'; 
    final doses = selectedTimes.map((t){
      return Dose(medicationId: newMedId, time:t, isTaken:false, reminderEnabled: true,); 

    }).toList();


    final newMed = Medication(
      id: newMedId, 
      name : name, 
      dosage: dosage, 
      scheduledDays: selectedDays.isEmpty?[1, 2, 3, 4, 5, 6, 7] : selectedDays, 
      doses : doses, 
      notes : notesController.text.trim().isEmpty? null : notesController.text.trim(),
    );
  

  widget.onSave(newMed); 
  Navigator.pop(context);


}

@override 
Widget build(BuildContext context){
  const dayLabels = ['M', 'Tu', 'W', 'Th', 'F', 'Sa', 'Su' ]; 


  return Padding(
    padding: EdgeInsets.only(
      left:20, 
      right:20, 
      top:20, 
      bottom: MediaQuery.of(context).viewInsets.bottom +20),
      child : SingleChildScrollView(
        child : 
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children : [
            const Text ('Add Medication', 
            style : TextStyle(fontSize: 18, fontWeight:FontWeight.bold), 
            ), 
            const SizedBox(height: 16,), 


            //name and dosage entry

            TextField(
              controller : nameController,
              decoration : const InputDecoration(
                labelText: 'Medication name', 
                hintText : 'e.g. Lisinopril', 
                border : OutlineInputBorder(), 
              ) , 
              ),
              const SizedBox(height: 12,), 
              TextField(
                controller: dosageController,
                decoration: const InputDecoration(
                  labelText : 'Dose', 
                  hintText: 'e.g. 1 tablet', 
                  border : OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16,), 

              if (errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(
                    bottom : 12),
                  child : Text(errorMessage!, 
                  style : const TextStyle(color: Color.fromARGB(255, 195, 70, 87),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,))),
              
              //frequency dropper 
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children : [
                  const Text('Times per day: ', 
                  style : TextStyle(fontWeight: FontWeight.w600)), 
                  DropdownButton<int> (
                    value : timesPerDay, 
                    items : [1, 2, 3, 4].map((n){
                      return DropdownMenuItem(value : n, child: Text('$n times per day'));
                    }).toList(), 
                    onChanged : (val){
                      if (val != null) updateFrequency(val); 
                    }
                  )
                ], 
              ),
              const SizedBox(height: 8,), 

              //dynamic time pickers 
              Wrap(
                spacing: 8,
                runSpacing: 8, 
                children: List.generate(timesPerDay, (index){
                  return OutlinedButton.icon(
                    onPressed: ()=> pickTime(index), 
                    icon: const Icon(Icons.access_time, size:16, color: MedicationScreenState.brandGreen),
                    label: Text(
                      'Dose ${index+1}: ${selectedTimes[index].format(context)}',
                      style : const TextStyle(fontSize: 12, color: Colors.black87), 
                      ), 
                      );
                }),
              ), 
              const SizedBox(height: 16,), 


              //days of the week multi select 
              const Text(
                'Schedule (Days of week) : ',
                style: TextStyle(fontWeight: FontWeight.w600)), 
                
                const SizedBox(height: 8,), 
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(7, (index){
                    final dayNumber = index+1; 
                    final isSelected = selectedDays.contains(dayNumber); 

                    return FilterChip(
                      label: Text(dayLabels[index]),
                      selected : isSelected, 
                      selectedColor: MedicationScreenState.brandGreen, 
                      labelStyle: TextStyle(
                      color: isSelected? Colors.white : Colors.black87, 
                      fontWeight : FontWeight.bold),

                      showCheckmark: false,
                      onSelected: (selected){
                        setState((){
                          if (selected){
                            selectedDays.add(dayNumber); 
                          } else{
                            if (selectedDays.length>1){
                              selectedDays.remove(dayNumber);
                            }
                          }
                        });
                      },
                        
                    );
                  }),
                ),
                const SizedBox(height: 20,), 


                //Action Buttons 
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context), 
                        child: const Text('Cancel'),
                    ),
                    ),

                    const SizedBox(width: 12,), 


                    Expanded(
                      child: ElevatedButton(
                        onPressed: save, 
                        style: ElevatedButton.styleFrom(
                          backgroundColor: MedicationScreenState.brandGreen,
                          foregroundColor: Colors.white, 
                        ),
                        child : const Text('Save medication'), 

                        ),)
                  ],)
          ]), 
          )
      ); 
}


}