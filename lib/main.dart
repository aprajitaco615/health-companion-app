import 'package:flutter/material.dart';
import 'models/medication.dart';
import 'models/appointments.dart';
import 'models/health_info.dart'; 
import 'screens/health_info_screen.dart';
import 'screens/medication_screen.dart';

//TodayDOSE Builder // 
class TodayDose{ //helps link the med and dose for each dose so that its easier to pass onto card 
  Medication medication; 
  Dose dose; 

  TodayDose({required this.medication, required this.dose,}
  );
}
// 

//Follow Up Task builder 
class LinkedFollowUpTask{  //to connect task to its parrent appointment 
  final Appointment appointment; 
  final FollowUpTask task; 

  LinkedFollowUpTask({ 
    required this.appointment, 
    required this.task,
  });
}



//ROOT APPLICATION //
void main() {
  runApp(const MyApp()); //MyApp is the root widget - the thing everything else is on 
}

class MyApp extends StatelessWidget { //MyApp is a stateless widget as there is nothing in it that has 'state'
  const MyApp({super.key}); //super.key() acts as the id card of the widget 

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) { 
    return MaterialApp(
      title: 'Healthcare Companion',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3 : true,  //ensures that the entire app has a cohesive theme.
        colorScheme: .fromSeed(seedColor: const Color.fromARGB(255, 77, 147, 112)),
        scaffoldBackgroundColor: const Color.fromARGB(255, 235, 244, 235),
      ),
      home: const HomeScreen(),
    );
  }
}
 

//HOME SCREEN// 
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

  class HomeScreenState extends State<HomeScreen> { 

    late List<Medication> userMedications; //inside State to let it update when the status of a dose changes 
    late List<Appointment> userAppointments; 
    late HealthProfile  userHealthProfile; 


    @override 
    void initState(){ 
      super.initState(); 
      userMedications = List.from(sampleMedication); 
      userAppointments = List.from(sampleAppointment);
      userHealthProfile = sampleHealthProfile; 
    }

    
    List<TodayDose> get todayDoses {  //list of doses active today 
      final int currentWeekday = DateTime.now().weekday; 
      final List<TodayDose> results = []; 

      for (final med in userMedications){ //iterating through all meds
        if (med.isActive && med.scheduledDays.contains(currentWeekday)){ //
          for (final dose in med.doses){
            results.add(TodayDose(medication : med, dose : dose));
          }
        }
      }

      results.sort((a, b){ //sorts chronologically 
        final aMinutes = a.dose.time.hour*60 + a.dose.time.minute; 
        final bMinutes = b.dose.time.hour*60 + b.dose.time.minute; 
        return aMinutes.compareTo(bMinutes); 
      });

      return results; 

    }

    void toggleDoseTaken(Dose dose) {  //toggle dose taken status 
      setState(() { 
        dose.isTaken = !dose.isTaken; 
      }); 
    }

    bool taskExpanded = false; //controlls if the tasks are being displayed 

    void toggleTaskCompletion(FollowUpTask task) { 
      setState((){
        task.isCompleted = !task.isCompleted; 

      });
    }

  //to connect to medication screen  
  //refresh home screen everytime the medication is updated 
  void openMedications(){
    navigateToScreen(
      MedicationScreen(
        medications : userMedications, 
        onDataChanged: (){
      setState((){});
    }));
  }


    //navigation helper 

    void navigateToScreen(Widget screen) { 
      Navigator.push(
        context, 
        MaterialPageRoute(builder: (context) => screen),);
    }


    List<LinkedFollowUpTask> get activeFollowUpTasks{  //to get incomplete, active follow up tasks linked with parent appointment 
      final List<LinkedFollowUpTask> activeTasks = [] ; 
      for(final appointment in userAppointments){
        for(final task in appointment.followUpTasks){
          if (!task.isCompleted){
            activeTasks.add(LinkedFollowUpTask(appointment: appointment, task: task)); 
          }
        }
      }
      return activeTasks; 
    }

    
    //to get appointments that are upcomingSoon 
    List<Appointment> get upcomingSoonAppointments{ 
      return userAppointments.where((appointment) =>appointment.isUpcomingSoon).toList() ;
    }
      
    
    //to get greeting according to time 
    String get greeting{
      final hour = DateTime.now().hour; 

      if (hour<12) return 'Good morning!'; 
      if (hour<19) return 'Good afternoon!'; 
      return 'Good evening!';

    }

  
//SHORTCUTS WIDGET BUILDER 
Widget buildShortcuts(BuildContext context){
  return Card (
    child : Padding(
      padding: const EdgeInsets.all(12),
      child : Row(children: [
        Expanded (
          child : InkWell(
            onTap : openMedications,

            child : shortcutTile(
            Icons.medication_outlined, 
            'Add medication'),
          ),
        ),
        Expanded (
          child : shortcutTile(
          Icons.calendar_month_outlined, 
          'Add Appointment'), //TODO : Connect to Add Appointment 
          ),

        Expanded (
          child : InkWell(
            onTap : () => navigateToScreen(HealthInfoScreen(
              profile: userHealthProfile, 
              medications: userMedications,),
              ),

          child : shortcutTile(
          Icons.favorite_outline, 
          'Health Info'),
          
          ),
        )
      ],
      ),
      ),
      );
}


Widget shortcutTile(IconData icon, String label,){
  return Padding(
    padding: const EdgeInsets.symmetric(horizontal: 3), 
  child : Column (
    mainAxisSize: MainAxisSize.min, 
    children : [ 
      Icon(
      icon, 
      color : const Color.fromARGB(255, 77, 147, 112), 
      size : 24,
      ),

      const SizedBox(height : 6), 
      Text(
        label, 
        textAlign: TextAlign.center,
        style : const TextStyle(fontSize : 11),
        )
    ],
    ),
   );

}
  

  @override
  Widget build(BuildContext context){
    final currentTodayDoses = todayDoses;
    final currentTasks = activeFollowUpTasks; 
    final currentAppointments = upcomingSoonAppointments;

    return Scaffold( //scaffold - contains everythhing else, it gives page layout 
      body : SafeArea( //safearea provides padding for places with existing UI components like notch or camera 
        child : ListView (

          physics : const ClampingScrollPhysics(), //stops the screen from over stretching when scrolling without it having space
          padding : const EdgeInsets.all(16),
          
          children : [
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children : [
                Text('App Name', 
                style : TextStyle(
                  fontWeight: FontWeight.bold,
                ),
                ),
                Icon (Icons.favorite_outline, 
                color :  Color.fromARGB(255, 77, 147, 112), 
                size : 18,
                ),
              ], 
              ),
            const SizedBox(height : 20),

            //greeting 
            Text(
              greeting,
              style : const TextStyle(
                fontSize : 20, 
                fontWeight: FontWeight.bold,
              ),
              ),

            const SizedBox(height : 16),

            buildShortcuts(context),


            //TODAYS MEDS SEC 
            const Text("Today's Medicines", 
            style : TextStyle(
            fontSize: 20, 
            fontWeight: FontWeight.bold, 
            ),
            ),
            const SizedBox(height : 8),
            

            if (currentTodayDoses.isEmpty)
              const Card(
                child : Padding(padding: EdgeInsets.all(16), 
                child : Row(
                  children: [
                    Icon(
                      Icons.check_circle_outline, 
                      color : Color.fromARGB(255, 77, 147, 112), 
                      size : 26,
                      ), 
                      SizedBox(height : 10 ), 
                      Expanded(child: Text('No medications scheduled for today '),
                      )

                  ],
                ),
              ),
            )

            else 
            ...currentTodayDoses.map(  //ellipse is a 'sopread operator', meaning, it directly maps the values to the children list. its kind of like tuple unpacking
              (item) => buildDoseCard(
                 context : context, 
                 todayDose : item, 
                 onToggle : () => toggleDoseTaken(item.dose,), 
              ),
            ), 
          
          
            const SizedBox(height : 24) ,
          //TODAYS MEDS SEC COMPLETE  
          


            //FOLLOW UP TASKS 
            Card(
                child: Column(
                    children: [
      
                      ListTile(
                       title: Row(
                      children : [
                       const Text(
                         'Follow-up tasks',
                          style: TextStyle(fontWeight: FontWeight.w600),
                           ),

                           const SizedBox(width: 8), 
                           if (currentTasks.isNotEmpty)
                            Container(
                              padding : const EdgeInsets.symmetric(
                                horizontal: 8, 
                                vertical : 2),
                            
                                decoration : BoxDecoration(
                                  color: const Color.fromARGB(255, 77, 147, 112)
                                .withValues(alpha: 0.15), 
                                borderRadius : BorderRadius.circular(10),
                                ), 
                                child : Text(
                                  '${currentTasks.length}', 
                                style : const TextStyle (
                                  fontSize : 12,
                                  fontWeight : FontWeight.bold, 
                                  color : Color.fromARGB(255, 77, 147, 112), 
                                  ), 
                                  ), 
                            ),
                    ],
                ),
                          

                        trailing: Icon(
                          taskExpanded ? 
                          Icons.keyboard_arrow_up 
                          : Icons.keyboard_arrow_down,
                          ),
                        onTap: () {
                          setState(() {
                                taskExpanded = !taskExpanded;
                                });
                              },
                            ),

     
                          if (taskExpanded)
                               Padding(
                                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                                child: currentTasks.isEmpty ? 
                                 const Align(
                                  alignment : Alignment.centerLeft, 
                                  child : Text( 'No Pending follow-up tasks!', 
                                  style : TextStyle(color : Colors.grey),
                                  ), 
                                )
                                : Column (
                                  children : currentTasks.map ((linked) { 
                                    return Padding( 
                                      padding : const EdgeInsets.symmetric(
                                        vertical : 6, 
                                      ), 
                                      child : Row (children: [
                                        Expanded(child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start, 
                                          children : [
                                            Text(linked.task.title, style : const TextStyle(
                                              fontWeight : FontWeight.w500, 
                                              fontSize : 14, 
                                            ), 
                                            ), 
                                          const SizedBox(height : 2), 
                                          Text(
                                            'From ${linked.appointment.docName}', 
                                            style : TextStyle( 
                                              fontSize : 12, 
                                              color : Colors.grey.shade600, 
                                            ), 
                                          ), 
                                          ], 
                                        ), 
                                        ), 
                                        
                                        IconButton(
                                          icon: const Icon(
                                            Icons.radio_button_unchecked, 
                                            color : Color.fromARGB(255, 77, 147, 112),
                                            size : 24, 
                                            ),
                                            onPressed: () => toggleTaskCompletion(linked.task,),
                                            tooltip: 'Mark done',
                                            ), 
                                      ], 
                                      ),
                                    ); 
                                  }).toList(), 
                                 
                                ), 
                              ), 
          ], 
        ),
      ), 


            const SizedBox(height: 24),


            //UPCOMING APPOINTMENTS 
            const Text("Upcoming Appointments", 
            style : TextStyle(fontSize : 20, 
            fontWeight : FontWeight.bold,
            ), 
            ), 
            const SizedBox(height : 8),


            //UPCOMING APPOINTMENTS 
            buildAppointmentSec(currentAppointments),
          ]
           )
           ), 



           //Bottom Navigation Bar 
           bottomNavigationBar: NavigationBar(
            selectedIndex: 0 ,
            onDestinationSelected: (index){

            switch (index){ 
              case 0 : 
              //Already on Home 
              break; 
              case 1 : 
              openMedications();
              break; 
              case 2 : 
              //TODO : navigate to appointment screen
              break; 
              case 3 : 
              navigateToScreen(HealthInfoScreen(
                profile: userHealthProfile, 
                medications: userMedications));
                break; 
            }
            },

            destinations: const[NavigationDestination(
              icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home), 
            label: 'Home'),

            NavigationDestination(
              icon: Icon(Icons.medication_outlined),
            selectedIcon: Icon(Icons.medication), 
            label: 'Medication'),
            
            NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month), 
            label: 'Appointments'),

            NavigationDestination(
              icon: Icon(Icons.favorite_outline),
            selectedIcon: Icon(Icons.favorite), 
            label: 'Health'),
            ],
          ),
      );
  }
  }


Widget buildDoseCard( //one single reusable widget for diff meds/doses
{ required TodayDose todayDose, 
required VoidCallback onToggle, 
required BuildContext context}
){

  final String formattedTime = todayDose.dose.time.format(context);
  return Card( //Card - surface on which the med dosages are displayed on.
    child : Padding(padding: const EdgeInsets.all(22), //padding gives internal space so everything is not smushed together
    child : Row( //arranging time, medname, and icon horizontally 
      children:[
        SizedBox(
          width : 85, 
          child : Text(
            formattedTime, 
            style : const TextStyle(fontWeight : FontWeight.bold,
            ),
            ),
            ),
          Expanded ( //expanded lets the elements occupy the available space
            child: Column(
              crossAxisAlignment : CrossAxisAlignment.start, 

              children: [
                Text(
                  todayDose.medication.name,
                  style : const TextStyle(fontWeight : FontWeight.w600, fontSize : 15,
           ), 
           ),
           const SizedBox(height : 2),
           Text(todayDose.medication.dosage, 
           style : TextStyle(color: Colors.grey.shade700, fontSize : 12),), 
          ],
          ),
          ),

          IconButton(
            icon : Icon(
              todayDose.dose.isTaken ? Icons.check_circle : Icons.radio_button_unchecked, 
              color : const Color.fromARGB(255, 77, 147, 112), 
              size : 26, 
            ), 
            onPressed : onToggle, 
            tooltip : todayDose.dose.isTaken ? 'Mark not taken' : 'Mark taken',
          ),
    ],
    ),
    ),
  );
}


//to get dateTime for display in cards -- mainly to handle null value as it is a nullable data type 






Widget buildAppointmentCard(Appointment appointment) {
  return Card (
    child : Padding(
      padding: 
      EdgeInsets.all(16),
      child : Row(
        children: [const Icon (Icons.calendar_month, 
        color :Color.fromARGB(255, 77, 147, 112), 
        size : 30,),
        const SizedBox(width : 12),


        Expanded(
          child: Column (
          crossAxisAlignment: CrossAxisAlignment.start,
          children : [
            Text(
            appointment.docName, 
            style : const TextStyle(
            fontWeight : FontWeight.bold,
            ),
            ),
            const SizedBox(height:4),
            Text(appointment.formattedDateTime), 
            if (appointment.notes != null) Text(appointment.notes!),
          ],
          ),
          ),

        ],
        ),
        ),
      );
}





Widget buildAppointmentSec(List<Appointment> upcomingAppointments) { //builder widget for appointment section - decideds whether to show app cards or empty state 


      if (upcomingAppointments.isEmpty) //TODO : change condition to check for if the date of app is today or tomorrow 
        {
        //If there are no appointments today or tomorrow : Empty State 
        return const Card (
        child : Padding(padding: EdgeInsets.all(16),
        child : Row(
          children : [ 
            Icon(
              Icons.calendar_month,
              color : Color.fromARGB(255, 77, 147, 112),
              size : 30,
            ),
            SizedBox(width : 12),
            Expanded(child: Text('No appointments upcoming soon!',
            ),
            ),
          ] ,
        ),
      ),
      );
}

      //If there are upcoming appointments in today or tomorrow : 
      return Column( 
        children : upcomingAppointments.map( //... is the spread operator, since the map is to a list, and not a single element, it needs it to 'spread'
        (appointment) => buildAppointmentCard(appointment),
      ).toList(), 
      );
      }
    
    








