enum RecurrenceType {
  noRecurrence,
  everyDay,
  everyWeek,
  everyMonth,
  everyYear,
  custom,
}

class CustomRecurrence{
  final EveryType addEveryType;
  final int every;
  final int? endRecurrenceAfterTime;
  final DateTime? endRecurrenceAfterDate;

  CustomRecurrence({
    required this.addEveryType,
    required this.every,
    required this.endRecurrenceAfterTime,
    required this.endRecurrenceAfterDate,
});
}

enum EveryType{
  days,
  weeks,
  months,
  years,
}