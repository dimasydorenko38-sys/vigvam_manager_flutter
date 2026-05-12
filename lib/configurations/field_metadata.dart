import 'package:flutter/material.dart';

class FieldMetadata {
  final String label;
  final IconData icon;

  const FieldMetadata(this.label, this.icon);

  // Дефолтні значення для всієї системи VigVam
  static const String defaultDash = "\u2014"; // Довге тире
  static const IconData defaultIcon = Icons.edit_note;

  static const Map<String, FieldMetadata> config = {
    'organizationName': FieldMetadata('Назва організації', Icons.add_business_sharp),
    'organizationCity': FieldMetadata('Місто філії', Icons.business_sharp),
    'address':          FieldMetadata('Адреса', Icons.location_on),
    'phone':            FieldMetadata('Телефон', Icons.phone),
    'serviceType':      FieldMetadata("Системна назва", Icons.miscellaneous_services_rounded),
    'displayName':      FieldMetadata('Назва послуги', Icons.mobile_friendly)
  };

  // Якщо ключа немає в мапі, повертаємо сам ключ як назву (щоб ти бачив, що поле прийшло)
  // та стандартну іконку.
  static FieldMetadata lookup(String key) {
    return config[key] ?? FieldMetadata(key, defaultIcon);
  }
}