import 'package:flutter/material.dart'; 
import '../models/health_info.dart'; 
import '../models/medication.dart';

class HealthInfoScreen extends StatefulWidget{ 
  final HealthProfile profile; 
  final List<Medication> medications; 
  final VoidCallback onDataChanged; 

  const HealthInfoScreen({
    super.key, 
    required this.profile, 
    required this.medications,
    required this.onDataChanged,
  });
@override
State<HealthInfoScreen> createState() => HealthInfoScreenState();
  }


class HealthInfoScreenState extends State<HealthInfoScreen>{ 

  void showAddTextDialog({ //to add simple text - here, for condition or allergy. 
    required String title, 
    required Function(String) onAdd}) 
    { 
      final controller = TextEditingController(); 
      showDialog(
        context: context, 
        builder: (ctx) => AlertDialog(
          title: Text(title),
          content : TextField(
            controller : controller,
            autofocus : true, 
            decoration : const InputDecoration(
              hintText: 'Enter name', 
              border : OutlineInputBorder(),
            ),
            ),
            actions : [ 
              TextButton(
                onPressed : () => Navigator.pop(ctx), 
                child : const Text('Cancel'),
                ),
              ElevatedButton(
                onPressed: (){
                  if (controller.text.trim().isNotEmpty){
                    setState(() {
                      onAdd(controller.text.trim());
                    });
                    widget.onDataChanged();
                    Navigator.pop(ctx);
                  }

              }, 
              child: const Text('Add'), 
              ),
            ],
          ),
         );
      }

void showAddDoctorDialog(){ 
  final nameController = TextEditingController(); 
  final specialityController = TextEditingController();
  final phoneController = TextEditingController();

  showDialog(
    context: context, 
    builder : (ctx) => AlertDialog(title: const Text('Add Doctor'), 
    content: Column ( mainAxisSize: MainAxisSize.min,
    children: [
      TextField(
        controller : nameController, 
        decoration: const InputDecoration(labelText : 'Doctor Name', 
        hintText : 'e.g. Dr. Sharma', ),
        ), 
        const SizedBox(height : 12), 
        TextField(controller: specialityController, 
        decoration : const InputDecoration(
          labelText: 'Speciality/Role', 
          hintText: 'e.g. Primary care',
          ),
        ), 
        const SizedBox(height: 12), 

        TextField(
              controller: phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone Number (Optional)',
                hintText: 'e.g. 98765 43210',
              ),
            ),


    ],), 
    actions : [ 
      TextButton(
        onPressed: () => Navigator.pop(ctx), 
        child: const Text('Cancel')), 
        ElevatedButton(
          onPressed: () {
            if (nameController.text.trim().isNotEmpty) {
              setState(() {
                widget.profile.doctors.add(
                  DoctorContact(
                    name: nameController.text.trim(),
                    speciality: specialityController.text.trim().isEmpty
                        ? 'General'
                        : specialityController.text.trim(),
                    phone: phoneController.text.trim().isEmpty
                        ? null
                        : phoneController.text.trim(),
                  ),
                );
              });
              widget.onDataChanged();
              Navigator.pop(ctx);
            }
          },
          child: const Text('Add'),
        )
    ]));
}

@override 
Widget build(BuildContext context){ 
  const brandGreen = Color.fromARGB(255, 77, 147, 112); 
  return Scaffold (
    appBar: AppBar(
      automaticallyImplyLeading: false, //hides back button 
      title : const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'RECORDS',
              style: TextStyle(
                fontSize: 11, 
                letterSpacing: 1.1, 
                color: Colors.grey),
            ),
            
            Text(
              'Health info',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ), ],
        ),
      ),
    body : ListView(
    physics: const ClampingScrollPhysics(),
    padding: const EdgeInsets.all(16), 
    children : [ 
      Card (
        color : brandGreen.withValues(alpha : 0.08),
        elevation : 0, 
        shape : RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12), 
          side : BorderSide(color : brandGreen.withValues(alpha : 0.2)), 
          ), 
          child : const Padding(
            padding: EdgeInsets.all(14),
            child : Row ( 
              children: [
                Icon(Icons.info_outline, 
                color : brandGreen, 
                size : 22,), 
                SizedBox(width : 10), 
              Expanded(child: Text('Keep this info up to date to always be prepared!', style : TextStyle(fontSize : 13, height : 1.3),),)
              ],
              ), 
              ), 
              ), 
              const SizedBox(height : 16),



          //1. Conditions Card 
          buildSectionCard( 
            title : 'Conditions', 
            onAddPressed : () => showAddTextDialog(title : 'Add Condition', 
            onAdd : (val) => widget.profile.conditions.add(val), 
            ), 
          items : widget.profile.conditions.map((c) => '. $c').toList(), 
          emptyText : 'No chronic conditions recorded!', 
          onDelete: (index) {
            setState(() {
              widget.profile.conditions.removeAt(index);
            });
            widget.onDataChanged();
          }
          ), 
          const SizedBox(height : 16), 


          // 2. Allergies Card
          buildSectionCard(
            title: 'Allergies',
            onAddPressed: () => showAddTextDialog(
              title: 'Add Allergy',
              // --- FIX 2: Add to allergies list instead of conditions ---
              onAdd: (val) => widget.profile.allergies.add(val),
            ),
            items: widget.profile.allergies.map((a) => '. $a').toList(),
            emptyText: 'No allergies recorded!',
            onDelete: (index) {
            setState(() {
              widget.profile.allergies.removeAt(index);
            });
            widget.onDataChanged();
          }
          ),
          const SizedBox(height: 16),

          // 3. Doctors Card
          buildSectionCard(
            title: 'Doctors and Care team',
            
            onAddPressed: showAddDoctorDialog,
            items: widget.profile.doctors.map((d) {
              // --- FIX: Handle nullable speciality so it doesn't print 'null' ---
              final specText = (d.speciality != null && d.speciality!.trim().isNotEmpty)
                  ? ' - ${d.speciality}'
                  : '';
              final phoneText = (d.phone != null && d.phone!.trim().isNotEmpty)
                  ? ' (${d.phone})'
                  : '';
              return '. ${d.name}$specText$phoneText';
            }).toList(),
            emptyText: 'No doctor contact added',
            onDelete: (index) {
            setState(() {
              widget.profile.doctors.removeAt(index);
            });
            widget.onDataChanged();
          }
          ),
          const SizedBox(height : 16),


          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text ('Current Medication', 
                  style : TextStyle(fontWeight: FontWeight.bold, fontSize: 16), 
                  ), 
                  const SizedBox(height: 12), 
                  if (widget.medications.isEmpty)
                  const Text('No active medications', 
                  style : TextStyle(color : Colors.grey, fontSize: 13),
                  )
                  else
                    ...widget.medications.where((m)=> m.isActive).map((med)=> 
                    Padding(padding: const EdgeInsets.symmetric(vertical: 4),
                    child : Row(children: [
                      const Icon (Icons.medication_outlined, 
                      size : 18, 
                      color : brandGreen, ), 
                      const SizedBox(width: 8), 
                      Expanded(child: Text ('${med.name} - ${med.dosage}', 
                      style : const TextStyle(fontSize : 14), 
                      ),
                      )
                    ],
                    ), 
                    ), 
                    ), 
                ],
                ), 
                ), 
                ),
    ], 
    ), 
  );
}
}

Widget buildSectionCard({ 
  required String title, 
  required VoidCallback onAddPressed, 
  required List<String> items, 
  required String emptyText, 
  void Function(int index)? onDelete,
}) 
{ 
  return Card (child: Padding(
    
    padding: const EdgeInsets.all(16),
    child : Column ( 
      crossAxisAlignment: CrossAxisAlignment.start, 
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
              TextButton.icon(
                onPressed : onAddPressed, 
                icon: const Icon(Icons.add, size : 16),
                label : const Text('Add'),
                ),
          ],
        ),
        const Divider(height:8), 
        const SizedBox(height: 8), 
        if(items.isEmpty)
        Text(
          emptyText, 
          style : const TextStyle(color : Colors.grey, fontSize: 13),
        )
        else
        ...List.generate(items.length, (index) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        items[index],
                        style: const TextStyle(fontSize: 14),
                      ),
                    ),
                    if (onDelete != null)
                      IconButton(
                        icon: const Icon(Icons.close, size: 18, color: Colors.grey),
                        onPressed: () => onDelete(index),
                        tooltip: 'Remove',
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                  ],
                ),
              );
            }),
        ],
      ),
    ),
  );
}