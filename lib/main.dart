// lib/main.dart

import 'package:flutter/material.dart';
import 'services/storage_services.dart';
import 'models/medication.dart';
import 'models/appointments.dart';
import 'models/health_info.dart';
import 'screens/home_screen.dart'; 
import 'screens/medication_screen.dart';
import 'screens/appointment_screen.dart';
import 'screens/health_info_screen.dart';
import 'services/notification_services.dart';

// Helper to make the dose be linked properly with the medication to pass onto card 
class TodayDose {
  final Medication medication;
  final Dose dose;

  TodayDose({
    required this.medication,
    required this.dose,
  });
}

class LinkedFollowUpTask { //to connect task to parent appointment 
  final Appointment appointment;
  final FollowUpTask task;

  LinkedFollowUpTask({
    required this.appointment,
    required this.task,
  });
}

void main() {
  runApp(const MyApp()); //root widget - the thing everything else is on 
}

class MyApp extends StatelessWidget { //stateless widget means it does not have 'state' aka it does not change due to user input 
  const MyApp({super.key}); //super.key() is the ID card of the app 

  @override 
  Widget build(BuildContext context) { //root widget of the application 

    return MaterialApp(
      title: 'Healthcare Companion',
      debugShowCheckedModeBanner: false,
      scrollBehavior: const NoStretchScrollBehavior(),
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color.fromARGB(255, 77, 147, 112),
        ),
        scaffoldBackgroundColor: const Color.fromARGB(255, 235, 244, 235),
      ),
      home: const AppShell(),
    );
  }
}

class NoStretchScrollBehavior extends MaterialScrollBehavior{
  const NoStretchScrollBehavior();

  @override
  Widget buildOverscrollIndicator(
    BuildContext context, 
    Widget child, 
    ScrollableDetails details,
    )
    {return child;} //returns child without stretching 

}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => AppShellState();
}

class AppShellState extends State<AppShell> {
  int currentIndex = 0;
  final GlobalKey<AppointmentsScreenState> appointmentsKey = GlobalKey<AppointmentsScreenState>();
  final StorageService storage = StorageService(); 
  final NotificationService notifications = NotificationService();

  bool isLoading = true; 

  late List<Medication> userMedications;
  late List<Appointment> userAppointments;
  late HealthProfile userHealthProfile;

  @override
  void initState() {
    super.initState();
    initializeAppData();
  }

  Future<void> initializeAppData() async {

    await notifications.init();

    final loadedMeds = await storage.loadMedications();
    final loadedApps = await storage.loadAppointments();
    final loadedProfile = await storage.loadHealthProfile();

    // Reset dose completion checkboxes if it's a new day
    await storage.resetDosesIfNewDay(loadedMeds);

    await notifications.syncAllReminders( //cancells all previous and reschedules to prevent leftover or duplicate alerts. 
      medications: loadedMeds, 
      appointments: loadedApps,
    );

    setState(() {
      userMedications = loadedMeds;
      userAppointments = loadedApps;
      userHealthProfile = loadedProfile;
      isLoading = false;
    });
  }

  void handleDataChanged() {
    setState(() {});
    storage.saveMedications(userMedications);
    storage.saveAppointments(userAppointments);
    storage.saveHealthProfile(userHealthProfile);

    notifications.syncAllReminders( //to updates the notificatiosn when data is changed. 
      medications: userMedications, 
      appointments: userAppointments);
  }

  void triggerAddMedicationShortcut() {
    setState(() {
      currentIndex = 1;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder: (ctx) => AddMedicationSheet(
          onSave: (newMed) {
            setState(() {
              userMedications.add(newMed);
            });

            handleDataChanged();
          },
        ),
      );
    });
  }

  void triggerAddAppointmentShortcut() {
    setState(() {
      currentIndex = 2;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      appointmentsKey.currentState?.openAddAppointmentModal();
    });
  }

  @override
  Widget build(BuildContext context) {

    if (isLoading){
      return const Scaffold(
        body : Center(child: CircularProgressIndicator(color:Color.fromARGB(255, 77, 147, 112)),)

      );

    }  
    return Scaffold(
      body: IndexedStack(
        index: currentIndex,
        children: [
          HomeScreen(
            userMedications: userMedications,
            userAppointments: userAppointments,
            onDataChanged: handleDataChanged,
            onAddMedicationShortcut: triggerAddMedicationShortcut,
            onAddAppointmentShortcut: triggerAddAppointmentShortcut,
            onHealthInfoShortcut: () => setState(() => currentIndex = 3),
          ),
          MedicationScreen(
            medications: userMedications,
            onDataChanged: handleDataChanged,
          ),
          AppointmentsScreen(
            key: appointmentsKey,
            appointments: userAppointments,
            onDataChanged: handleDataChanged,
          ),
          HealthInfoScreen(
            profile: userHealthProfile,
            medications: userMedications,
            onDataChanged: handleDataChanged,
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.medication_outlined),
            selectedIcon: Icon(Icons.medication),
            label: 'Medication',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Appointments',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_outline),
            selectedIcon: Icon(Icons.favorite),
            label: 'Health',
          ),
        ],
      ),
    );
  }
}