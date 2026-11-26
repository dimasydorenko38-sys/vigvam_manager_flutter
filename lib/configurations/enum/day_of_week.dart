enum DayOfWeek {
  MONDAY,
  TUESDAY,
  WEDNESDAY,
  THURSDAY,
  FRIDAY,
  SATURDAY,
  SUNDAY,;

  static DayOfWeek fromString(String? value) {
    return DayOfWeek.values.firstWhere(
          (e) => e.name.toUpperCase() == value?.toUpperCase(),
      orElse: () => DayOfWeek.SATURDAY,
    );
  }

  static DayOfWeek fromInt(int? value) {
    switch (value) {
      case 1:
        return DayOfWeek.MONDAY;
      case 2:
        return DayOfWeek.TUESDAY;
      case 3:
        return DayOfWeek.WEDNESDAY;
      case 4:
        return DayOfWeek.THURSDAY;
      case 5:
        return DayOfWeek.FRIDAY;
      case 6:
        return DayOfWeek.SATURDAY;
      case 7:
        return DayOfWeek.SUNDAY;
      default:
        return DayOfWeek.SATURDAY; // На випадок невідомого чи null значення
    }
  }


  static DayOfWeek fromDateTime(DateTime dateTime) {
    switch (dateTime.weekday) {
      case DateTime.monday:
        return DayOfWeek.MONDAY;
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
        return DayOfWeek.SATURDAY;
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
        return 'Понeділок';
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