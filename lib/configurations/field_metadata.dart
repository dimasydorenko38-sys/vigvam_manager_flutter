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
    "WAIT": LessonStatusData("Очікує", Color.fromARGB(42, 172, 230, 228)),
    "DONE": LessonStatusData("Завершено", Color.fromARGB(255, 26, 241, 9)),
    "DONE_FREE": LessonStatusData("Завершено (безкоштовно для клієнта)", Color.fromARGB(255, 44, 129, 36)),
    "MISSED_FREE": LessonStatusData("Відміна", Colors.red),
    "MISSED_PAYMENT": LessonStatusData("Пропуск (штраф)", Colors.purpleAccent),
    "CANCELED": LessonStatusData("Скасовано", Colors.transparent),
    "CONSULTATION": LessonStatusData("Консультація", Colors.blue),
    "COMMENTATION": LessonStatusData("Коментар", Color.fromARGB(255, 244, 153, 163)),
    "ACCOMPANIMENT": LessonStatusData("Супровід", Colors.yellowAccent),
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
        ? " (${pickedDate.hour.toString().padLeft(2, '0')}:${pickedDate.minute.toString().padLeft(2, '0')}"
        : "";

    return "$day.$month.$year$dayOfWeekStr$time";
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
}

class LessonStatusData {
  final String translation;
  final Color color;

  LessonStatusData(this.translation, this.color);
}
