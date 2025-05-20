import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';
import 'package:tasker_ai/models/task.dart';
import 'package:tasker_ai/providers/task_providers.dart';
import 'package:tasker_ai/repositories/repository_providers.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {

  CalendarView calendarView = CalendarView.month;
  CalendarController calendarController = CalendarController();


  List<Task>? _allTasks;
  List<Task>? _tasks;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final tasksAsync = await ref.read(allTasksProvider.future);

    setState(() {
      _allTasks = tasksAsync;
      _tasks = _allTasks;
    });
  }

  // String selectedView = 'month';

//get events for calendar
  List<Appointment> mapTasksToAppointments(List<Task> tasks) {
    return tasks.map((task) {
      return Appointment(
        startTime: task.dateStart,
        endTime: task.dateEnd,
        subject: task.title,
        color: task.priority == TaskPriority.high
            ? Colors.red
            : task.priority == TaskPriority.medium
            ? Colors.yellow
            : Colors.green,
      );
    }).toList();
  }


  @override
  Widget build(BuildContext context) {
    final asyncTasks = ref.watch(allTasksProvider);


    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(

          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Container(
                  // color: Color.fromRGBO(0, 0, 0, 51),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(100),
                    color: Color.fromRGBO(255, 255, 255, 0.2),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Container(
                        margin: EdgeInsets.symmetric(
                            horizontal: 0, vertical: 6),
                        child: SizedBox(
                          width: MediaQuery
                              .of(context)
                              .size
                              .width * 0.28,
                          height: MediaQuery
                              .of(context)
                              .size
                              .height * 0.05,
                          child: OutlinedButton(onPressed:
                              () {
                            setState(() {
                              calendarView = CalendarView.month;
                              calendarController.view = calendarView;
                            });
                          },
                              style: OutlinedButton.styleFrom(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 0, vertical: 0),
                                side: calendarView == CalendarView.month
                                    ? BorderSide(
                                  color: Color(0xFFFFEC7E),
                                  // Border color (yellow)
                                  width: 2, // Border width (2px)
                                )
                                    : null,
                                backgroundColor: calendarView ==
                                    CalendarView.month ? Color.fromRGBO(
                                    128, 55, 140, 1) : Color.fromRGBO(
                                    255, 255, 255, 0.2),
                              ),
                              child: Text("Month View", style: TextStyle(
                                  color: Colors.white, fontSize: 16),)),
                        ),
                      ),
                      SizedBox(
                        width: MediaQuery
                            .of(context)
                            .size
                            .width * 0.28,
                        height: MediaQuery
                            .of(context)
                            .size
                            .height * 0.05,
                        child: OutlinedButton(onPressed:
                            () {
                          setState(() {
                            calendarView = CalendarView.week;
                            calendarController.view = calendarView;
                          });
                        },
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.symmetric(horizontal: 0,
                                  vertical: 0),
                              side: calendarView == CalendarView.week
                                  ? BorderSide(
                                color: Color(0xFFFFEC7E),
                                // Border color (yellow)
                                width: 2, // Border width (2px)
                              )
                                  : null,
                              backgroundColor: calendarView == CalendarView.week
                                  ? Color.fromRGBO(128, 55, 140, 1)
                                  : Color.fromRGBO(255, 255, 255, 0.2),
                            ),
                            child: Text("Week View", style: TextStyle(
                                color: Colors.white, fontSize: 16),)),
                      ),
                      SizedBox(
                        width: MediaQuery
                            .of(context)
                            .size
                            .width * 0.28,
                        height: MediaQuery
                            .of(context)
                            .size
                            .height * 0.05,
                        child: OutlinedButton(onPressed:
                            () {
                          setState(() {
                            calendarView = CalendarView.day;
                            calendarController.view = calendarView;
                          });
                        },
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.symmetric(horizontal: 0,
                                  vertical: 0),
                              side: calendarView == CalendarView.day
                                  ? BorderSide(
                                color: Color(0xFFFFEC7E),
                                // Border color (yellow)
                                width: 2, // Border width (2px)
                              )
                                  : null,
                              backgroundColor: calendarView == CalendarView.day
                                  ? Color.fromRGBO(128, 55, 140, 1)
                                  : Color.fromRGBO(255, 255, 255, 0.2),
                            ),
                            child: Text("Day View", style: TextStyle(
                                color: Colors.white, fontSize: 16),)),
                      )
                    ],
                  ),
                ),
              ),

              // Pick a Date Button (styled to match view buttons)
              Padding(
                padding: const EdgeInsets.only(bottom: 10.0),
                child: SizedBox(
                  width: MediaQuery
                      .of(context)
                      .size
                      .width * 0.9,
                  height: MediaQuery
                      .of(context)
                      .size
                      .height * 0.05,
                  child: OutlinedButton(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: calendarController.selectedDate ??
                            DateTime.now(),
                        firstDate: DateTime(2000),
                        lastDate: DateTime(2100),
                        builder: (context, child) {
                          return Theme(
                            data: Theme.of(context).copyWith(
                              colorScheme: ColorScheme.dark(
                                primary: Color(0xFF80378C),
                                // selected date & header
                                onPrimary: Colors.white,
                                surface: Color(0xFF140B15),
                                onSurface: Colors.white,
                              ),
                              dialogBackgroundColor: Color(0xFF140B15),
                              textTheme: const TextTheme(
                                bodyMedium: TextStyle(color: Colors.white),
                                titleMedium: TextStyle(color: Colors.white),
                              ),
                            ),
                            child: child!,
                          );
                        },
                      );

                      if (picked != null) {
                        setState(() {
                          calendarController.selectedDate = picked;
                          calendarController.displayDate = picked;
                        });
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      backgroundColor: Color(0xFF80378C),
                      side: const BorderSide(
                          color: Color(0xFFFFEC7E), width: 2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(100),
                      ),
                    ),
                    child: const Text(
                      "Pick a Date",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ),

              asyncTasks.when(data: (tasks) {
                return Expanded(
                  child: SfCalendar(
                    timeSlotViewSettings: TimeSlotViewSettings(
                      timeIntervalHeight: 50,
                      startHour: 0,
                      endHour: 24,
                      timeTextStyle: TextStyle(
                        color: Colors.white, // Make time labels white
                        fontSize: 14,
                      ),
                      timeInterval: Duration(minutes: 60),
                      timeFormat: 'h a',

                    ),
                    appointmentBuilder: (BuildContext context,
                        CalendarAppointmentDetails details) {
                      final Appointment appointment = details.appointments
                          .first;

                      return Container(
                        margin: const EdgeInsets.only(left: 3),
                        decoration: BoxDecoration(
                          color: appointment.color.withOpacity(0.7),
                          // 80% transparent
                          borderRadius: BorderRadius.circular(
                              8), // Optional: rounded corners
                        ),

                        child: Text(
                          appointment.subject,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      );
                    },
                    view: calendarView,
                    todayHighlightColor: Color.fromRGBO(128, 55, 140, 1),
                    selectionDecoration: BoxDecoration(
                        border: Border.all(
                          color: Color.fromRGBO(128, 55, 140, 1),
                        )
                    ),
                    showDatePickerButton: false,
                    controller: calendarController,
                    firstDayOfWeek: 1,
                    dataSource: MeetingDataSource(mapTasksToAppointments(tasks)),
                    cellBorderColor: Colors.white.withOpacity(0.2),
                    headerStyle: const CalendarHeaderStyle(
                      backgroundColor: Colors.transparent,
                      // Optional: Set background color
                      textStyle: TextStyle(color: Colors.white,
                          fontSize: 20), // Set text color and size
                    ),
                    viewHeaderStyle: ViewHeaderStyle(
                      backgroundColor: Colors.transparent,
                      dayTextStyle: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                    monthCellBuilder: (BuildContext context,
                        MonthCellDetails details) {
                      final bool isToday = details.date.day == DateTime
                          .now()
                          .day &&
                          details.date.month == DateTime
                              .now()
                              .month &&
                          details.date.year == DateTime
                              .now()
                              .year;

                      return Container(
                        decoration: BoxDecoration(
                          border: Border.all(
                              color: Color.fromRGBO(255, 255, 255, 0.1)),
                          color: Colors.transparent,
                        ),
                        padding: const EdgeInsets.all(6),
                        alignment: Alignment.topCenter,
                        child: isToday ? Container(
                          decoration: BoxDecoration(
                            color: Color.fromRGBO(128, 55, 140, 1),
                            // Blue background for the current day
                            shape: BoxShape.circle,
                            // Make the background circular
                            border: Border.all(
                              color: Color(0xFFFFEC7E), // Outline color
                              width: 2, // Outline width
                            ),
                          ),
                          width: 24,
                          // Dot size (width)
                          height: 24,
                          // Dot size (height)
                          alignment: Alignment.center,
                          // Center the text inside the dot
                          child: Text(
                            details.date.day.toString(),
                            style: TextStyle(
                              color: Colors.white,
                              // White text color for today's number
                              fontWeight: FontWeight.bold,
                              fontSize: 12, // Adjust the font size to fit inside the dot
                            ),
                          ),
                        ) : Text(
                          details.date.day.toString(),
                          style: TextStyle(
                            color: isToday ? Colors.red : Colors.white,
                            fontWeight: isToday ? FontWeight.bold : FontWeight
                                .normal,
                            fontSize: 16,
                            // backgroundColor: isToday ? Colors.red: Colors.transparent,
                          ),
                        ),
                      );
                    },
                  ),
                );
              },

                  error: (error, stackTrace) =>
                      Card(
                        color: const Color.fromRGBO(49, 42, 51, 1),
                        child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Text(
                              'Error loading tasks for calendar: $error',
                              style: const TextStyle(color: Colors.red),
                            )
                        ),
                      ),
                  loading: () =>
                  const SizedBox(
                    height: 80,
                    child: Center(child: CircularProgressIndicator()),
                  ))
              // Expanded(
              //   child: SfCalendar(
              //     timeSlotViewSettings: TimeSlotViewSettings(
              //       timeIntervalHeight: 50,
              //       startHour: 0,
              //       endHour: 24,
              //       timeTextStyle: TextStyle(
              //         color: Colors.white, // Make time labels white
              //         fontSize: 14,
              //       ),
              //       timeInterval: Duration(minutes: 60),
              //       timeFormat: 'h a',
              //
              //     ),
              //     appointmentBuilder: (BuildContext context, CalendarAppointmentDetails details) {
              //       final Appointment appointment = details.appointments.first;
              //
              //       return Container(
              //         margin: const EdgeInsets.only(left: 3),
              //         decoration: BoxDecoration(
              //           color: appointment.color.withOpacity(0.7), // 80% transparent
              //           borderRadius: BorderRadius.circular(8), // Optional: rounded corners
              //         ),
              //
              //         child: Text(
              //           appointment.subject,
              //           style: const TextStyle(
              //             color: Colors.white,
              //             fontSize: 12,
              //           ),
              //         ),
              //       );
              //     },
              //     view: calendarView,
              //     todayHighlightColor: Color.fromRGBO(128, 55, 140, 1),
              //     selectionDecoration: BoxDecoration(
              //       border: Border.all(
              //         color: Color.fromRGBO(128, 55, 140, 1),
              //       )
              //     ),
              //     showDatePickerButton: false,
              //     controller: calendarController,
              //     firstDayOfWeek: 1,
              //     dataSource: MeetingDataSource(getAppointments()),
              //     cellBorderColor: Colors.white.withOpacity(0.2),
              //     headerStyle: const CalendarHeaderStyle(
              //       backgroundColor: Colors.transparent, // Optional: Set background color
              //       textStyle: TextStyle(color: Colors.white, fontSize: 20), // Set text color and size
              //     ),
              //     viewHeaderStyle: ViewHeaderStyle(
              //       backgroundColor: Colors.transparent,
              //       dayTextStyle: TextStyle(
              //         color: Colors.white,
              //         fontSize: 16,
              //       ),
              //     ),
              //     monthCellBuilder: (BuildContext context, MonthCellDetails details) {
              //       final bool isToday = details.date.day == DateTime.now().day &&
              //           details.date.month == DateTime.now().month &&
              //           details.date.year == DateTime.now().year;
              //
              //       return Container(
              //         decoration: BoxDecoration(
              //           border: Border.all(color: Color.fromRGBO(255, 255, 255, 0.1)),
              //           color: Colors.transparent,
              //         ),
              //         padding: const EdgeInsets.all(6),
              //         alignment: Alignment.topCenter,
              //         child: isToday? Container(
              //           decoration: BoxDecoration(
              //             color: Color.fromRGBO(128, 55, 140, 1), // Blue background for the current day
              //             shape: BoxShape.circle, // Make the background circular
              //             border: Border.all(
              //               color: Color(0xFFFFEC7E), // Outline color
              //               width: 2, // Outline width
              //             ),
              //           ),
              //           width: 24, // Dot size (width)
              //           height: 24, // Dot size (height)
              //           alignment: Alignment.center, // Center the text inside the dot
              //           child: Text(
              //             details.date.day.toString(),
              //             style: TextStyle(
              //               color: Colors.white, // White text color for today's number
              //               fontWeight: FontWeight.bold,
              //               fontSize: 12, // Adjust the font size to fit inside the dot
              //             ),
              //           ),
              //         ) : Text(
              //           details.date.day.toString(),
              //           style: TextStyle(
              //             color: isToday ? Colors.red : Colors.white,
              //             fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
              //             fontSize: 16,
              //             // backgroundColor: isToday ? Colors.red: Colors.transparent,
              //           ),
              //         ),
              //       );
              //     },
              //   ),
              // ),
              ,
              const SizedBox(height: 64),
            ],
          )

      ),
    );
  }
}


class MeetingDataSource extends CalendarDataSource {
  MeetingDataSource(List<Appointment> source) {
    appointments = source;
  }
}

