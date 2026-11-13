// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import '../models/medication.dart';
import '../models/appointments.dart';
import '../main.dart'; // Needed to access TodayDose and LinkedFollowUpTask

class HomeScreen extends StatefulWidget {
  final List<Medication> userMedications;
  final List<Appointment> userAppointments;
  final VoidCallback onDataChanged;
  final VoidCallback onAddMedicationShortcut;
  final VoidCallback onAddAppointmentShortcut;
  final VoidCallback onHealthInfoShortcut;

  const HomeScreen({
    super.key,
    required this.userMedications,
    required this.userAppointments,
    required this.onDataChanged,
    required this.onAddMedicationShortcut,
    required this.onAddAppointmentShortcut,
    required this.onHealthInfoShortcut,
  });

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  bool taskExpanded = false;

  List<TodayDose> get todayDoses {
    final int currentWeekday = DateTime.now().weekday;
    final List<TodayDose> results = [];

    for (final med in widget.userMedications) {
      if (med.isActive && med.scheduledDays.contains(currentWeekday)) {
        for (final dose in med.doses) {
          results.add(TodayDose(medication: med, dose: dose));
        }
      }
    }

    results.sort((a, b) {
      final aMinutes = a.dose.time.hour * 60 + a.dose.time.minute;
      final bMinutes = b.dose.time.hour * 60 + b.dose.time.minute;
      return aMinutes.compareTo(bMinutes);
    });

    return results;
  }

  void toggleDoseTaken(Dose dose) {
    setState(() {
      dose.isTaken = !dose.isTaken;
    });
    widget.onDataChanged();
  }

  void toggleTaskCompletion(FollowUpTask task) {
    setState(() {
      task.isCompleted = !task.isCompleted;
    });
    widget.onDataChanged();
  }

  List<LinkedFollowUpTask> get activeFollowUpTasks {
    final List<LinkedFollowUpTask> activeTasks = [];
    for (final appointment in widget.userAppointments) {
      for (final task in appointment.followUpTasks) {
        if (!task.isCompleted) {
          activeTasks.add(LinkedFollowUpTask(appointment: appointment, task: task));
        }
      }
    }
    return activeTasks;
  }

  List<Appointment> get upcomingSoonAppointments {
    return widget.userAppointments.where((appointment) => appointment.isUpcomingSoon).toList();
  }

  String get greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning!';
    if (hour < 19) return 'Good afternoon!';
    return 'Good evening!';
  }

  @override
  Widget build(BuildContext context) {
    final currentTodayDoses = todayDoses;
    final currentTasks = activeFollowUpTasks;
    final currentAppointments = upcomingSoonAppointments;

    return SafeArea(
      child: ListView(
        physics: const ClampingScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'App Name',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Icon(
                Icons.favorite_outline,
                color: Color.fromARGB(255, 77, 147, 112),
                size: 18,
              ),
            ],
          ),
          const SizedBox(height: 20),

          Text(
            greeting,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          buildShortcuts(),
          const SizedBox(height: 20),

          // TODAY'S MEDICINES
          const Text(
            "Today's Medicines",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),

          if (currentTodayDoses.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle_outline,
                      color: Color.fromARGB(255, 77, 147, 112),
                      size: 26,
                    ),
                    SizedBox(width: 10),
                    Expanded(child: Text('No medications scheduled for today')),
                  ],
                ),
              ),
            )
          else
            ...currentTodayDoses.map(
              (item) => buildDoseCard(
                context: context,
                todayDose: item,
                onToggle: () => toggleDoseTaken(item.dose),
              ),
            ),

          const SizedBox(height: 24),

          // FOLLOW-UP TASKS
          Card(
            child: Column(
              children: [
                ListTile(
                  title: Row(
                    children: [
                      const Text(
                        'Follow-up tasks',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(width: 8),
                      if (currentTasks.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color.fromARGB(255, 77, 147, 112).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${currentTasks.length}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color.fromARGB(255, 77, 147, 112),
                            ),
                          ),
                        ),
                    ],
                  ),
                  trailing: Icon(
                    taskExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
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
                    child: currentTasks.isEmpty
                        ? const Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'No pending follow-up tasks!',
                              style: TextStyle(color: Colors.grey),
                            ),
                          )
                        : Column(
                            children: currentTasks.map((linked) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 6),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            linked.task.title,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.w500,
                                              fontSize: 14,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            'From ${linked.appointment.docName}',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey.shade600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.radio_button_unchecked,
                                        color: Color.fromARGB(255, 77, 147, 112),
                                        size: 24,
                                      ),
                                      onPressed: () => toggleTaskCompletion(linked.task),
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

          // UPCOMING APPOINTMENTS
          const Text(
            "Upcoming Appointments",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),

          buildAppointmentSec(currentAppointments),
        ],
      ),
    );
  }

  Widget buildShortcuts() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: widget.onAddMedicationShortcut,
                child: shortcutTile(Icons.medication_outlined, 'Add medication'),
              ),
            ),
            Expanded(
              child: InkWell(
                onTap: widget.onAddAppointmentShortcut,
                child: shortcutTile(Icons.calendar_month_outlined, 'Book a visit'),
              ),
            ),
            Expanded(
              child: InkWell(
                onTap: widget.onHealthInfoShortcut,
                child: shortcutTile(Icons.favorite_outline, 'Health info'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget shortcutTile(IconData icon, String label) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: const Color.fromARGB(255, 77, 147, 112),
            size: 24,
          ),
          const SizedBox(height: 6),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget buildDoseCard({
    required BuildContext context,
    required TodayDose todayDose,
    required VoidCallback onToggle,
  }) {
    final String formattedTime = todayDose.dose.time.format(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            SizedBox(
              width: 85,
              child: Text(
                formattedTime,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    todayDose.medication.name,
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    todayDose.medication.dosage,
                    style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(
                todayDose.dose.isTaken ? Icons.check_circle : Icons.radio_button_unchecked,
                color: const Color.fromARGB(255, 77, 147, 112),
                size: 26,
              ),
              onPressed: onToggle,
              tooltip: todayDose.dose.isTaken ? 'Mark not taken' : 'Mark taken',
            ),
          ],
        ),
      ),
    );
  }

  Widget buildAppointmentCard(Appointment appointment) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(
              Icons.calendar_month,
              color: Color.fromARGB(255, 77, 147, 112),
              size: 30,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    appointment.docName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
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

  Widget buildAppointmentSec(List<Appointment> upcomingAppointments) {
    if (upcomingAppointments.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(
                Icons.calendar_month,
                color: Color.fromARGB(255, 77, 147, 112),
                size: 30,
              ),
              SizedBox(width: 12),
              Expanded(
                child: Text('No appointments upcoming soon!'),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: upcomingAppointments.map((app) => buildAppointmentCard(app)).toList(),
    );
  }
}