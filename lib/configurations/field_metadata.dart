import 'package:flutter/material.dart';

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
    'address':          FieldMetadata('Адреса', Icons.location_on),
    'phone':            FieldMetadata('Телефон', Icons.phone),
    'serviceType':      FieldMetadata("Послуга", Icons.miscellaneous_services_rounded),
    'displayName':      FieldMetadata('Назва послуги', Icons.mobile_friendly),
    'lessonType':       FieldMetadata('Тип уроку', Icons.play_lesson_outlined ),
    'activatedDate':    FieldMetadata('Дата активації', Icons.calendar_month_outlined),
    'valueOnePay':      FieldMetadata('Разова оплата', Icons.price_change_outlined),
    'valueSubscriptionPay': FieldMetadata('Оплата Абонементу', Icons.price_change_rounded),
    'organizationId':   FieldMetadata("Організація", Icons.business_outlined),
    'serviceTypeId':    FieldMetadata('Тип послуги', Icons.school),
    'role':             FieldMetadata('Роль', Icons.rocket_launch_outlined),
    'name':             FieldMetadata('Імʼя', Icons.accessibility_rounded),
    'lastName':         FieldMetadata('Прізвище', Icons.settings_accessibility),
    'login':            FieldMetadata('Логін', Icons.login),
    'password':         FieldMetadata("Пароль", Icons.password),
    'birthday':         FieldMetadata('День народження', Icons.celebration_outlined),
    'createdDate':      FieldMetadata('Дата створення', Icons.calendar_month_rounded),
    'createdAt':        FieldMetadata('Дата створення', Icons.calendar_month_rounded),
    'createdBy':        FieldMetadata('Створювач', Icons.add_reaction_outlined),
    'lastModifiedBy':   FieldMetadata("Останній редактор", Icons.add_reaction),
    'lastModifiedDate': FieldMetadata("Дата редагування", Icons.calendar_month_rounded),
    'disableDate':      FieldMetadata("Дата вимкнення", Icons.calendar_today),
    'status':           FieldMetadata("Статус", Icons.tips_and_updates_outlined),
    'value':            FieldMetadata("Сума", Icons.monetization_on_outlined),
    'premiumValue':     FieldMetadata("Премія", Icons.monetization_on),
    'masterEmployee':   FieldMetadata('Наставник', Icons.hiking_outlined),
    'contractEmployee': FieldMetadata("Контракт", Icons.library_books_outlined)

  };

  static const Map<String, String> roleUserTranslations = {
    "SUPER_ADMIN" :      "Супер-адмін",
    "ADMIN":             "Адміністратор",
    "CLIENT":            "Клієнт",
    "EMPLOYEE":          "Спеціаліст",
    "MASTER_EMPLOYEE":   "Наставник",
    "DIRECTOR":          "Директор",
  };

  static const Map<String, String> lessonTypeTranslations = {
    "GROUP":      "Група",
    "INDIVIDUAL": "Індивідуально",
    "DOUBLE":     "Парне"
  };

  static FieldMetadata lookup(String key) {
    return config[key] ?? FieldMetadata(key, defaultIcon);
  }

  static String formatDate(DateTime? date) {
    if (date == null) return defaultDash;
    return "${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}";
  }
}