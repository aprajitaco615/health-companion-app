import 'package:flutter/material.dart';
import '../models/appointments.dart';

class AppointmentsScreen extends StatefulWidget {
  final List<Appointment> appointments;
  final VoidCallback onDataChanged;

  const AppointmentsScreen({
    super.key,
    required this.appointments,
    required this.onDataChanged,
  });

  @override
  State<AppointmentsScreen> createState() => AppointmentsScreenState();
}

class AppointmentsScreenState extends State<AppointmentsScreen> {
  static const brandGreen = Color.fromARGB(255, 77, 147, 112);

  // Filter helper getters for the 3 tabs : To Book, Upcoming, and Visited 
  List<Appointment> get toBookAppointments =>
      widget.appointments.where((a) => a.status == AppointmentStatus.toBook).toList();

  List<Appointment> get upcomingAppointments =>
      widget.appointments.where((a) => a.status == AppointmentStatus.upcoming).toList();

  List<Appointment> get visitedAppointments =>
      widget.appointments.where((a) => a.status == AppointmentStatus.visited).toList();

  //Add Appointment (for Home shortcut)
  void openAddAppointmentModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => AddAppointmentSheet(
        onSave: (newApp) {
          setState(() {
            widget.appointments.add(newApp);
          });
          widget.onDataChanged();
        },
      ),
    );
  }

  // Convert "To Book" to "Upcoming"
  Future<void> markAsBooked(Appointment app) async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (pickedDate != null && mounted) {
      final pickedTime = await showTimePicker(
        context: context,
        initialTime: const TimeOfDay(hour: 10, minute: 0),
      );

      if (pickedTime != null) {
        setState(() {
          app.markAsBooked(
            DateTime(
              pickedDate.year,
              pickedDate.month,
              pickedDate.day,
              pickedTime.hour,
              pickedTime.minute,
            ),
          );
        });
        widget.onDataChanged();
      }
    }
  }

  //Visit Complete (Post-Visit Action Planner) //NOVELTY FEATURE 
  void openVisitCompleteModal(Appointment app) {
    final notesController = TextEditingController();
    final taskController = TextEditingController();
    DateTime? taskDueDate;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          return Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 20,
              bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Visit Completed',
                    style: TextStyle(fontSize: 11, letterSpacing: 1.1, color: Colors.grey),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Anything to remember from ${app.docName}?',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 14),

                  // Consultation notes
                  TextField(
                    controller: notesController,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Add visit notes',
                      hintText: 'Save anything you want to refer back to!.',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Follow-up task creation
                  const Text(
                    'Add a follow-up task',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  ),
                  const Text(
                    '(It will appear on your Home screen)',
                    style: TextStyle(color: Colors.grey, fontSize: 9),
                  ),
                  const SizedBox(height: 8),

                  TextField(
                    controller: taskController,
                    decoration: const InputDecoration(
                      labelText: 'Task title',
                      hintText: 'e.g. Schedule check-up / Blood test',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Optional due date picker for task
                  Row(
                    children: [
                      OutlinedButton.icon(
                        icon: const Icon(Icons.event, size: 16),
                        label: Text(
                          taskDueDate == null
                              ? 'Set due date (optional)'
                              : 'Due: ${taskDueDate!.day}/${taskDueDate!.month}/${taskDueDate!.year}',
                          style: const TextStyle(fontSize: 12),
                        ),
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now().add(const Duration(days: 7)),
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now().add(const Duration(days: 365)),
                          );
                          if (picked != null) {
                            setModalState(() {
                              taskDueDate = picked;
                            });
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Save & Finish
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Skip'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            final List<FollowUpTask> createdTasks = [];
                            if (taskController.text.trim().isNotEmpty) {
                              createdTasks.add(
                                FollowUpTask(
                                  appointmentId: app.id,
                                  title: taskController.text.trim(),
                                  dueDate: taskDueDate,
                                ),
                              );
                            }

                            setState(() {
                              app.markAsVisited(
                                consultationNotes: notesController.text.trim(),
                                newTasks: createdTasks,
                              );
                            });
                            widget.onDataChanged();
                            Navigator.pop(ctx);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: brandGreen,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Save and finish'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false, // Prevents back button
          title: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              
              Text(
                'Appointments',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
              ),
            ],
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: ElevatedButton.icon(
                onPressed: openAddAppointmentModal,
                style: ElevatedButton.styleFrom(
                  backgroundColor: brandGreen,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Add appointment', style: TextStyle(fontSize: 12)),
              ),
            ),
          ],
          bottom: const TabBar(
            indicatorColor: brandGreen,
            labelColor: brandGreen,
            unselectedLabelColor: Colors.grey,
            tabs: [
              Tab(text: 'To book'),
              Tab(text: 'Upcoming'),
              Tab(text: 'Visited'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: To Book
            buildAppointmentList(
              items: toBookAppointments,
              emptyMessage: 'No appointments to book.',
              cardBuilder: (app) => buildToBookCard(app),
            ),
            // Tab 2: Upcoming
            buildAppointmentList(
              items: upcomingAppointments,
              emptyMessage: 'No upcoming visits scheduled.',
              cardBuilder: (app) => buildUpcomingCard(app),
            ),
            // Tab 3: Visited
            buildAppointmentList(
              items: visitedAppointments,
              emptyMessage: 'No visited appointments recorded yet.',
              cardBuilder: (app) => buildVisitedCard(app),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildAppointmentList({
    required List<Appointment> items,
    required String emptyMessage,
    required Widget Function(Appointment) cardBuilder,
  }) {
    if (items.isEmpty) {
      return Center(
        child: Text(emptyMessage, style: const TextStyle(color: Colors.grey)),
      );
    }
    return ListView.builder(
      //ClampingScrollPhysics avoids stretch
      physics: const ClampingScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, index) => cardBuilder(items[index]),
    );
  }

  Widget buildToBookCard(Appointment app) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.edit_calendar, color: brandGreen, size: 24),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        app.appointmentType ?? 'General appointment',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      Text('With ${app.docName}', style: const TextStyle(fontSize: 13, color: Colors.grey)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => markAsBooked(app),
                style: ElevatedButton.styleFrom(
                  backgroundColor: brandGreen,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Mark as booked'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildUpcomingCard(Appointment app) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.calendar_month, color: brandGreen, size: 26),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(app.docName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                      Text('${app.appointmentType ?? 'Visit'} · ${app.formattedDateTime}', style: const TextStyle(fontSize: 13)),
                    ],
                  ),
                ),
              ],
            ),
            if (app.notes != null && app.notes!.isNotEmpty) 
            ...[
              const SizedBox(height: 8),
              Text('Notes: ${app.notes}', style: TextStyle(color: Colors.grey.shade700, fontSize: 12)),
            ],
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity, //ask 
              child: ElevatedButton(
                onPressed: () => openVisitCompleteModal(app),
                style: ElevatedButton.styleFrom(
                  backgroundColor: brandGreen,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Mark visited'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildVisitedCard(Appointment app) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(app.docName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
            Text('${app.appointmentType ?? 'Visit'} · ${app.formattedDateTime}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
            if (app.notes != null && app.notes!.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text('Consultation Notes: ${app.notes}', style: const TextStyle(fontSize: 13)),
            ],
            if (app.followUpTasks.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                'Follow-ups: ${app.followUpTasks.map((t) => t.title).join(', ')}',
                style: const TextStyle(fontSize: 12, color: brandGreen, fontWeight: FontWeight.w600),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// Modal to : Add Appointment
class AddAppointmentSheet extends StatefulWidget {
  final Function(Appointment) onSave;

  const AddAppointmentSheet({super.key, required this.onSave});

  @override
  State<AddAppointmentSheet> createState() => AddAppointmentSheetState();
}

class AddAppointmentSheetState extends State<AddAppointmentSheet> {
  static const brandGreen = Color.fromARGB(255, 77, 147, 112);

  final docController = TextEditingController();
  final typeController = TextEditingController();
  final notesController = TextEditingController();

  bool isAlreadyBooked = false;
  DateTime? selectedDate;
  TimeOfDay? selectedTime;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Add Appointment',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 14),

            TextField(
              controller: docController,
              decoration: const InputDecoration(
                labelText: 'Doctor or Clinic',
                hintText: 'e.g. Dr. Sarah Chen',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),

            TextField(
              controller: typeController,
              decoration: const InputDecoration(
                labelText: 'Appointment Type',
                hintText: 'e.g. Routine Check-up, Dental',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            // Toggle between "To book" task or "Already booked" visit
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Is this visit already booked?', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
              value: isAlreadyBooked,
              activeThumbColor: brandGreen,
              onChanged: (val) {
                setState(() {
                  isAlreadyBooked = val;
                });
              },
            ),

            if (isAlreadyBooked) ...[
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.calendar_today, size: 16),
                      label: Text(
                        selectedDate == null
                            ? 'Pick Date'
                            : '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: DateTime.now().add(const Duration(days: 1)),
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 365)),
                        );
                        if (picked != null) {
                          setState(() => selectedDate = picked);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.access_time, size: 16),
                      label: Text(
                        selectedTime == null ? 'Pick Time' : selectedTime!.format(context),
                        style: const TextStyle(fontSize: 12),
                      ),
                      onPressed: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: const TimeOfDay(hour: 10, minute: 0),
                        );
                        if (picked != null) {
                          setState(() => selectedTime = picked);
                        }
                      },
                    ),
                  ),
                ],
              ),
            ],

            const SizedBox(height: 10),
            TextField(
              controller: notesController,
              decoration: const InputDecoration(
                labelText: 'Notes / Questions to ask',
                hintText: 'e.g. Discuss new symptoms',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      if (docController.text.trim().isEmpty) return;

                      DateTime? fullDateTime;
                      if (isAlreadyBooked && selectedDate != null) {
                        final t = selectedTime ?? const TimeOfDay(hour: 10, minute: 0);
                        fullDateTime = DateTime(
                          selectedDate!.year,
                          selectedDate!.month,
                          selectedDate!.day,
                          t.hour,
                          t.minute,
                        );
                      }

                      final newApp = Appointment(
                        docName: docController.text.trim(),
                        appointmentType: typeController.text.trim().isEmpty ? null : typeController.text.trim(),
                        status: isAlreadyBooked ? AppointmentStatus.upcoming : AppointmentStatus.toBook,
                        dateTime: fullDateTime,
                        notes: notesController.text.trim().isEmpty ? null : notesController.text.trim(),
                      );

                      widget.onSave(newApp);
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: brandGreen,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Add appointment'),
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