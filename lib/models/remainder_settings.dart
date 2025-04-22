class RemainderSettings {
  final int timeBeforeInMinutes;

  RemainderSettings({
    required this.timeBeforeInMinutes
  });

  // Conversion from JSON
  factory RemainderSettings.fromJson(Map<String, dynamic> json) {
    return RemainderSettings(
      timeBeforeInMinutes: json['timeBeforeInMinutes'],
    );
  }

  // Conversion to JSON
  Map<String, dynamic> toJson() {
    return {
      'timeBeforeInMinutes': timeBeforeInMinutes,
    };
  }

  RemainderSettings copyWith({
    int? timeBeforeInMinutes,
  }) {
    return RemainderSettings(
      timeBeforeInMinutes: timeBeforeInMinutes ?? this.timeBeforeInMinutes,
    );
  }
}