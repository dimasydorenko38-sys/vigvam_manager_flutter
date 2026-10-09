enum DayOfWeek {
  MONDAY,
  TUESDAY,
  WEDNESDAY,
  THURSDAY,
  FRIDAY,
  SATURDAY,
  SUNDAY;

  static DayOfWeek fromString(String? value) {
    return DayOfWeek.values.firstWhere(
          (e) => e.name.toUpperCase() == value?.toUpperCase(),
      orElse: () => DayOfWeek.MONDAY,
    );
  }

  static DayOfWeek fromDateTime(DateTime dateTime) {
    // dateTime.weekday: 1 = Понеділок, 2 = Вівторок, ..., 7 = Неділя
    switch (dateTime.weekday) {
      case DateTime.monday:
        return DayOfWeek.MONDAY; // Заміни на назви твого енума (наприклад, Monday, mon тощо)
      case DateTime.tuesday:
        return DayOfWeek.TUESDAY;
      case DateTime.wednesday:
        return DayOfWeek.WEDNESDAY;
      case DateTime.thursday:
        return DayOfWeek.THURSDAY;
      case DateTime.friday:
        return DayOfWeek.FRIDAY;
      case DateTime.saturday:
        return DayOfWeek.SATURDAY;
      case DateTime.sunday:
        return DayOfWeek.SUNDAY;
      default:
        return DayOfWeek.MONDAY;
    }
  }

  String get shortName {
    switch (this) {
      case DayOfWeek.MONDAY:
        return 'Пн';
      case DayOfWeek.TUESDAY:
        return 'Вт';
      case DayOfWeek.WEDNESDAY:
        return 'Ср';
      case DayOfWeek.THURSDAY:
        return 'Чт';
      case DayOfWeek.FRIDAY:
        return 'Пт';
      case DayOfWeek.SATURDAY:
        return 'Сб';
      case DayOfWeek.SUNDAY:
        return 'Нд';
    }
  }

  String get fullName {
    switch (this) {
      case DayOfWeek.MONDAY:
        return 'Понуділок';
      case DayOfWeek.TUESDAY:
        return 'Вівторок';
      case DayOfWeek.WEDNESDAY:
        return 'Середа';
      case DayOfWeek.THURSDAY:
        return 'Четвер';
      case DayOfWeek.FRIDAY:
        return 'Пʼятниця';
      case DayOfWeek.SATURDAY:
        return 'Субота';
      case DayOfWeek.SUNDAY:
        return 'Неділя';
    }
  }
}