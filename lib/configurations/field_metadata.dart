import 'package:flutter/material.dart';
import 'package:vigvam_manager/configurations/enum/day_of_week.dart';

class FieldMetadata {
  final String label;
  final IconData icon;

  const FieldMetadata(this.label, this.icon);

  // Дефолтні значення для всієї системи VigVam
  static const String defaultDash = "\u2014"; // Довге тире
  static const IconData defaultIcon = Icons.edit_note;

  static const Map<String, FieldMetadata> config = {
    'organizationName': FieldMetadata('Назва організації', Icons.home_work_outlined),
    'organizationCity': FieldMetadata('Місто філії', Icons.business_sharp),
    'address': FieldMetadata('Адреса', Icons.location_on),
    'phone': FieldMetadata('Телефон', Icons.phone),
    'serviceType': FieldMetadata("Послуга", Icons.miscellaneous_services_rounded),
    'displayName': FieldMetadata('Назва послуги', Icons.mobile_friendly),
    'lessonType': FieldMetadata('Тип уроку', Icons.play_lesson_outlined),
    'activatedDate': FieldMetadata('Дата активації', Icons.calendar_month_outlined),
    'valueOnePay': FieldMetadata('Разова оплата', Icons.price_change_outlined),
    'valueSubscriptionPay': FieldMetadata('Оплата Абонементу', Icons.price_change_rounded),
    'clientId': FieldMetadata("Клієнт", Icons.face),
    'childId': FieldMetadata("Дитина", Icons.child_care_outlined),
    'organizationId': FieldMetadata("Організація", Icons.business_outlined),
    'serviceTypeId': FieldMetadata('Тип послуги', Icons.school),
    'employeeId': FieldMetadata('Спеціаліст', Icons.person_pin_outlined),
    'role': FieldMetadata('Роль', Icons.rocket_launch_outlined),
    'name': FieldMetadata('Імʼя', Icons.accessibility_rounded),
    'lastName': FieldMetadata('Прізвище', Icons.family_restroom),
    'secondName': FieldMetadata('По-батькові', Icons.settings_accessibility),
    'login': FieldMetadata('Логін', Icons.login),
    'password': FieldMetadata("Пароль", Icons.password),
    'birthday': FieldMetadata('День народження', Icons.celebration_outlined),
    'birthdayDate': FieldMetadata('День народження', Icons.celebration_outlined),
    'createdDate': FieldMetadata('Дата створення', Icons.calendar_month_rounded),
    'createdAt': FieldMetadata('Дата створення', Icons.calendar_month_rounded),
    'createdBy': FieldMetadata('Створювач', Icons.add_reaction_outlined),
    'lastModifiedBy': FieldMetadata("Останній редактор", Icons.add_reaction),
    'lastModifiedDate': FieldMetadata("Дата редагування", Icons.calendar_month_rounded),
    'disableDate': FieldMetadata("Дата вимкнення", Icons.calendar_today),
    'status': FieldMetadata("Статус", Icons.tips_and_updates_outlined),
    'value': FieldMetadata("Сума", Icons.monetization_on_outlined),
    'premiumValue': FieldMetadata("Премія", Icons.monetization_on),
    'masterEmployee': FieldMetadata('Наставник', Icons.hiking_outlined),
    'contractEmployee': FieldMetadata("Контракт", Icons.library_books_outlined),
    'weekendValue': FieldMetadata("Доплата на вихідні", Icons.weekend),
    'source': FieldMetadata("Джерело", Icons.lightbulb_outline_sharp),
    'photoPermission': FieldMetadata("Дозвіл на фото дитини", Icons.photo_camera_outlined),
    'interests': FieldMetadata("Інтереси", Icons.interests_rounded),
    'requestForLessons': FieldMetadata("Запит до занять", Icons.quiz_outlined),
    'diagnosis': FieldMetadata("Діагноз", Icons.medical_information),
    'lessonStatus': FieldMetadata("Статус заняття", Icons.playlist_add_check_circle_sharp),
  };

  static const Map<String, String> roleUserTranslations = {
    "SUPER_ADMIN": "Супер-адмін",
    "ADMIN": "Адміністратор",
    "CLIENT": "Клієнт",
    "EMPLOYEE": "Спеціаліст",
    "MASTER_EMPLOYEE": "Наставник",
    "DIRECTOR": "Директор",
  };

  static const Map<String, String> lessonTypeTranslations = {"GROUP": "Група", "INDIVIDUAL": "Індивідуально", "DOUBLE": "Парне"};
  static String translateLessonType(String type) {
    return lessonTypeTranslations[type] ?? type;
  }

  static const Map<String, String> lessonCategoryTranslations = {"WINDOW": "Вікно", "REGULAR": "Регулярні"};
  static String translateCategory(String cat) {
    return lessonCategoryTranslations[cat] ?? cat;
  }

  static FieldMetadata lookup(String key) {
    return config[key] ?? FieldMetadata(key, defaultIcon);
  }

  static LessonStatusData getLessonStatusConfig(String lessonStatus) {
    return lessonStatusConfig[lessonStatus] ?? LessonStatusData(lessonStatus, Colors.teal.withAlpha(5));
  }

  static final Map<String, LessonStatusData> lessonStatusConfig = {
    "WAIT": LessonStatusData("Очікує", Color.fromARGB(111, 172, 230, 228)),
    "DONE": LessonStatusData("Завершено", Color.fromARGB(255, 26, 241, 9)),
    "DONE_FREE": LessonStatusData("Завершено (безкоштовно для клієнта)", Color.fromARGB(255, 44, 129, 36)),
    "MISSED_FREE": LessonStatusData("Відміна", Colors.red),
    "MISSED_PAYMENT": LessonStatusData("Пропуск (штраф)", Colors.purpleAccent),
    "CONSULTATION": LessonStatusData("Консультація", Colors.blue),
    "COMMENTATION": LessonStatusData("Коментар", Color.fromARGB(255, 244, 153, 163)),
    "ACCOMPANIMENT": LessonStatusData("Супровід", Colors.yellowAccent),
    "CANCELED": LessonStatusData("Скасовано", Colors.white),
    "PlAN": LessonStatusData("План", Colors.white10),
  };

  static String formatDate(DateTime? pickedDate, {bool viewTime = true, bool viewDayOfWeek = false}) {
    if (pickedDate == null) return defaultDash;
    String day = pickedDate.day.toString().padLeft(2, '0');
    String month = pickedDate.month.toString().padLeft(2, '0');
    String year = pickedDate.year.toString();

    String dayOfWeekStr = "";
    if (viewDayOfWeek) {
      DayOfWeek dayEnum = DayOfWeek.values[pickedDate.weekday - 1];
      dayOfWeekStr = " (${dayEnum.shortName})";
    }

    String time = viewTime
        ? " (${pickedDate.hour.toString().padLeft(2, '0')}:${pickedDate.minute.toString().padLeft(2, '0')})"
        : "";

    return "$day.$month.$year$dayOfWeekStr$time";
  }

  static DateTime? parseDate(String? textDate) {
    if (textDate == null || textDate.trim().isEmpty) return null;

    // Витягуємо першу підстрічку формату дд.мм.рррр (наприклад, з "19.11.2026, четвер")
    final match = RegExp(r'(\d{1,2})\.(\d{1,2})\.(\d{4})').firstMatch(textDate);
    if (match == null) return null;

    final int? day = int.tryParse(match.group(1)!);
    final int? month = int.tryParse(match.group(2)!);
    final int? year = int.tryParse(match.group(3)!);

    if (day == null || month == null || year == null) return null;
    if (month < 1 || month > 12 || day < 1 || day > 31) return null;

    final DateTime parsed = DateTime(year, month, day);

    // Захист від переповнення типу 31.02.2026 -> 03.03.2026
    if (parsed.year != year || parsed.month != month || parsed.day != day) {
      return null;
    }

    return parsed;
  }

  static String formatTimeOfDay(TimeOfDay? timeOfDay, {bool includeSeconds = false}) {
    if (timeOfDay == null) return "";
    String hour = timeOfDay.hour.toString().padLeft(2, '0');
    String minute = timeOfDay.minute.toString().padLeft(2, '0');

    if (includeSeconds) {
      return "$hour:$minute:00"; // TimeOfDay не зберігає секунди, тому додаємо нулі за потреби
    }

    return "$hour:$minute";
  }

  static TimeOfDay? parseTimeOfDay(String? timeString) {
    if (timeString == null || timeString.trim().isEmpty) return null;

    try {
      final parts = timeString.split(':');
      // Має бути щонайменше години та хвилини (можуть бути ще секунди)
      if (parts.length < 2) return null;

      final hour = int.parse(parts[0].trim());
      final minute = int.parse(parts[1].trim());

      // Перевірка на валідність годин та хвилин
      if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;

      return TimeOfDay(hour: hour, minute: minute);
    } catch (e) {
      return null;
    }
  }


  static DateTime combineDateAndTime(String dateStr, String timeStr) {
    try {
      final dateParts = dateStr.split('.');
      if (dateParts.length != 3) return DateTime.now();
      final day = int.parse(dateParts[0]);
      final month = int.parse(dateParts[1]);
      final year = int.parse(dateParts[2]);

      int hour = 0;
      int minute = 0;
      if (timeStr.contains(':')) {
        final timeParts = timeStr.split(':');
        if (timeParts.length == 2) {
          hour = int.tryParse(timeParts[0]) ?? 0;
          minute = int.tryParse(timeParts[1]) ?? 0;
        }
      }

      return DateTime(year, month, day, hour, minute);
    } catch (e) {
      return DateTime.now();
    }
  }
}

class LessonStatusData {
  final String translation;
  final Color color;

  LessonStatusData(this.translation, this.color);
}
