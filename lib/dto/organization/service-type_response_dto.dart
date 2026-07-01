import 'package:flutter/material.dart';
import 'package:vigvam_manager/components_of_screens/dynamic_update_card.dart';
import 'package:vigvam_manager/configurations/enum/status_enum.dart';

class ServiceTypeResponseDto {
  int id;
  String serviceType;
  String displayName;
  Status? status;


  CardDataModel toCardData() {
    return CardDataModel(
      id: id,
      // Конвертуємо String статус у bool для перемикача/бейджа
      // Припускаємо, що активний статус у тебе називається 'ACTIVE' або 'ENABLED'
      isEnabled: status == Status.ENABLED,
      fields: [
        CardField(
          key: 'serviceType', // Технічна назва (напр. "CORRECTIONAL")
          value: serviceType,
          keyboardType: TextInputType.none, // Якщо це системне поле, яке не треба редагувати як текст
        ),
        CardField(
          key: 'displayName', // Те, що побачить користувач (напр. "Корекційні послуги")
          value: displayName,
          keyboardType: TextInputType.text,
        ),
      ],
    );
  }

  factory ServiceTypeResponseDto.fromCardData(CardDataModel cardDataModel) {
    // Дістаємо значення полів за ключами
    final String sType = cardDataModel.fields
        .firstWhere((f) => f.key == 'serviceType',
        orElse: () => CardField(key: 'serviceType', value: ''))
        .value.toString();

    final String dName = cardDataModel.fields
        .firstWhere((f) => f.key == 'displayName',
        orElse: () => CardField(key: 'displayName', value: ''))
        .value.toString();

    return ServiceTypeResponseDto(
      id: cardDataModel.id,
      serviceType: sType,
      displayName: dName,
      // Конвертуємо bool? назад у твій Enum статус
      // Якщо isEnabled == true -> Status.ENABLED, інакше -> Status.DISABLED
      status: (cardDataModel.isEnabled ?? true) ? Status.ENABLED : Status.DISABLED,
    );
  }

  //<editor-fold desc="Data Methods">
  ServiceTypeResponseDto({
    required this.id,
    required this.serviceType,
    required this.displayName,
    required this.status,
  });


  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          (other is ServiceTypeResponseDto &&
              runtimeType == other.runtimeType &&
              id == other.id &&
              serviceType == other.serviceType &&
              displayName == other.displayName &&
              status == other.status
          );


  @override
  int get hashCode =>
      id.hashCode ^
      serviceType.hashCode ^
      displayName.hashCode ^
      status.hashCode;


  @override
  String toString() {
    return 'ServiceTypeResponseDto{' +
        ' id: $id,' +
        ' serviceType: $serviceType,' +
        ' displayName: $displayName,' +
        ' status: $status,' +
        '}';
  }


  ServiceTypeResponseDto copyWith({
    int? id,
    String? serviceType,
    String? displayName,
    Status? status,
  }) {
    return ServiceTypeResponseDto(
      id: id ?? this.id,
      serviceType: serviceType ?? this.serviceType,
      displayName: displayName ?? this.displayName,
      status: status ?? this.status,
    );
  }


  Map<String, dynamic> toMap() {
    return {
      'id': this.id,
      'serviceType': this.serviceType,
      'displayName': this.displayName,
      'status': this.status?.name,
    };
  }

  factory ServiceTypeResponseDto.fromMap(Map<String, dynamic> map) {
    return ServiceTypeResponseDto(
      id: map['id'] as int,
      serviceType: map['serviceType'] as String,
      displayName: map['displayName'] as String,
      status: map['status'] != null
          ? Status.values.byName(map['status'] as String)
          : null,    );
  }


//</editor-fold>
}