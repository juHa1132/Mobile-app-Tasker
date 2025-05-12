import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({Key? key}) : super(key: key);

  @override
  _CalendarScreenState createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {

  CalendarView calendarView = CalendarView.month;
  CalendarController calendarController = CalendarController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(

          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    OutlinedButton(onPressed:
                        () {
                      setState(() {
                        calendarView = CalendarView.month;
                        calendarController.view = calendarView;
                      });
                    },
                        child: Text("Month View")),
                    OutlinedButton(onPressed:
                        () {
                      setState(() {
                        calendarView = CalendarView.week;
                        calendarController.view = calendarView;
                      });
                    },
                        child: Text("Week View")),
                    OutlinedButton(onPressed:
                        () {
                      setState(() {
                        calendarView = CalendarView.day;
                        calendarController.view = calendarView;
                      });
                    },
                        child: Text("Day View"))
                  ],
                ),
              ),
              Expanded(
                child: SfCalendar(
                  view: calendarView,
                  showDatePickerButton: true,
                  controller: calendarController,
                  firstDayOfWeek: 1,
                  dataSource: MeetingDataSource(getAppointments()),

                ),
              )
            ],
          )

      ),
    );
  }
}


//get events for calendar
List<Appointment> getAppointments() {
  List<Appointment> meetings = <Appointment>[];
  final DateTime today = DateTime.now();
  final DateTime startTime =
  DateTime(today.year, today.month, today.day, 11, 30, 0);
  final DateTime endTime = startTime.add(const Duration(hours: 10));

  meetings.add(Appointment(
      startTime: startTime,
      endTime: endTime,
      subject: 'WAM TryHard Camp',
      color: Colors.blue
  ));

  return meetings;
}

class MeetingDataSource extends CalendarDataSource {
  MeetingDataSource(List<Appointment> source) {
    appointments = source;
  }
}

