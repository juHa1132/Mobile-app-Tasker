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

  // Conversion from JSON
  factory CustomRecurrence.fromJson(Map<String, dynamic> json) {
    return CustomRecurrence(
      addEveryType: EveryType.values.firstWhere(
            (e) => e.toString() == 'EveryType.${json['addEveryType']}',
        orElse: () => EveryType.days,
      ),
      every: json['every'],
      endRecurrenceAfterTime: json['endRecurrenceAfterTime'],
      endRecurrenceAfterDate: json['endRecurrenceAfterDate'] != null
          ? DateTime.parse(json['endRecurrenceAfterDate'])
          : null,
    );
  }

  // Conversion to JSON
  Map<String, dynamic> toJson() {
    return {
      'addEveryType': addEveryType.toString().split('.').last,
      'every': every,
      'endRecurrenceAfterTime': endRecurrenceAfterTime,
      'endRecurrenceAfterDate':
      endRecurrenceAfterDate?.toIso8601String(),
    };
  }

  CustomRecurrence copyWith({
    EveryType? addEveryType,
    int? every,
    int? endRecurrenceAfterTime,
    DateTime? endRecurrenceAfterDate,
  }) {
    return CustomRecurrence(
      addEveryType: addEveryType ?? this.addEveryType,
      every: every ?? this.every,
      endRecurrenceAfterTime: endRecurrenceAfterTime ?? this.endRecurrenceAfterTime,
      endRecurrenceAfterDate: endRecurrenceAfterDate ?? this.endRecurrenceAfterDate,
    );
  }
}

enum EveryType{
  days,
  weeks,
  months,
  years,
}