import 'package:flutter/material.dart';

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
      theme: ThemeData( //ensures that the entire app has a cohesive theme.
        colorScheme: .fromSeed(seedColor: const Color.fromARGB(255, 180, 226, 229)),
      ),
      home: const HomeScreen(),
    );
  }
}


//TODO : change all the colors to a more high contrast teal 
//TODO : design icons 
//TODO : change the icons to my designs 


class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context){
    return Scaffold( //scaffold - contains everythhing else, it gives page layout 
      body : SafeArea( //safearea provides padding for places with existing UI components like notch or camera 
        child : ListView (

          physics : const ClampingScrollPhysics(), //stops the screen from over stretching when scrolling without it having space
          padding : const EdgeInsets.all(16),
          
          children : [
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children : [
                Text('Healthcare Companion', 
                style : TextStyle(
                  fontWeight: FontWeight.bold,
                ),
                ),
                Icon (Icons.favorite, 
                color :  Color.fromARGB(255, 180, 226, 229), 
                size : 28,
                ),
              ], 
              ),
            const SizedBox(height : 24),

            //TODO : Add greeting, according to time?

            //TODAYS MEDS SEC 
            const Text("Today's Medicines", 
            style : TextStyle(
            fontSize: 20, 
            fontWeight: FontWeight.bold, 
            ),
            ),
            const SizedBox(height : 8),
            buildDoseCard('8:00 AM', 'Vitamin D', '1 tablet'),
            buildDoseCard('9:30 PM', 'Vitamin D', '1 tablet'),
            const SizedBox(height : 24),

         
            const Text("Upcoming Appointments", 
            style : TextStyle(fontSize : 20, 
            fontWeight : FontWeight.bold,
            ), 
            ), 
            const SizedBox(height : 8),


            //UPCOMING APPOINTMENTS 
            buildAppointmentSec(),
          ]
           )
           ), 

           //Bottom Navigation Bar 
           bottomNavigationBar: NavigationBar(
            selectedIndex: 0 ,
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
  String time, 
  String medName, 
  String dosage,
){
  return Card( //Card - surface on which the med dosages are displayed on.
    child : Padding(padding: const EdgeInsets.all(22), //padding gives internal space so everything is not smushed together
    child : Row( //arranging time, medname, and icon horizontally 
      children:[
        SizedBox(
          width : 85, 
          child : Text(
            time, 
            style : const TextStyle(fontWeight : FontWeight.bold,
            ),
            ),
            ),
          Expanded ( //expanded lets the elements occupy the available space
            child: Column(
              children: [
                Text(
                  medName,
                  style : const TextStyle(fontWeight : FontWeight.w600,
           ), 
           ),
           Text(dosage), 
          ],
          ),
          ),
const Icon( 
  Icons.circle_outlined, 
  color : Color.fromARGB(255, 180, 226, 229),
),
    ],
    ),
    ),
  );
}

Widget buildAppointmentCard(Appointment appointment) {
  return Card (
    child : Padding(
      padding: 
      EdgeInsets.all(16),
      child : Row(
        children: [const Icon (Icons.calendar_month, 
        color :Color.fromARGB(255, 180, 226, 229), 
        size : 30,),
        const SizedBox(width : 12),


        Expanded(
          child: Column (
          crossAxisAlignment: CrossAxisAlignment.start,
          children : [
            Text(appointment.docName, 
            style : const TextStyle(
              fontWeight : FontWeight.bold,
            ),
            ),
            const SizedBox(height:6),
            Text(appointment.dateTime), 
            Text(appointment.reason),
          ],
          ),
          ),

        ],
        ),
        ),
      );
}





Widget buildAppointmentSec() { //builder widget for appointment section - decideds whether to show app cards or empty state 
  


      if (sample.isEmpty) //TODO : change condition to check for if the date of app is today or tomorrow 
        {
        //If there are no appointments today or tomorrow : Empty State 
        return const Card (
        child : Padding(padding: EdgeInsets.all(16),
        child : Row(
          children : [ 
            Icon(
              Icons.calendar_month,
              color : Color.fromARGB(255, 180, 226, 229),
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
        children : sample.map( //... is the spread operator, since the map is to a list, and not a single element, it needs it to 'spread'
        (appointment) => buildAppointmentCard(appointment),
      ).toList(), 
      );
      }
    
    






//APPOINTMENT CLASS 
class Appointment { 
  final String docName ; 
  final String dateTime; 
  final String reason; //TODO : make reason optional field 

const Appointment({
  required this.docName, 
  required this.dateTime, 
  required this.reason,
});
}

const List<Appointment> sample = [
  Appointment(
    docName: 'Dr. Sharma', 
    dateTime: 'Tomorrow . 10:30 AM', 
    reason : 'Routine Check-up',
    ), 
  Appointment(
    docName: 'Dr. Mehta', 
    dateTime: 'Friday . 2:00 PM',
    reason : 'Follow up'
    ),
];