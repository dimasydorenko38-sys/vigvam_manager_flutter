
import 'package:flutter/material.dart';
import 'package:vigvam_manager/components_of_screens/buttons/button_as_login_vigvam.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_input_field.dart';
import 'package:vigvam_manager/configurations/constants.dart';
import 'package:vigvam_manager/configurations/field_metadata.dart';
import 'package:vigvam_manager/dto/selectable_item_dto.dart';

class CardDataModel {
  final int id;
  bool? isEnabled;
  final List<CardField> fields;
  CardDataModel({required this.id, required this.fields, this.isEnabled,});
}

class CardField {
  final String key;
  dynamic value;
  final TextInputType keyboardType; // Одразу передаємо тип клавіатури
  final bool isDatePicker; // Лишаємо тільки цей прапорець, бо дата - це не тип клавіатури, а окремий віджет
  final bool isDropdown;
  final List<SelectableGenericItem>? dropdownItems;

  CardField({
    required this.key,
    required this.value,
    this.keyboardType = TextInputType.text,
    this.isDatePicker = false,
    this.isDropdown = false,
    this.dropdownItems,
  });
}

class DynamicUpdateCard extends StatefulWidget {
  final CardDataModel cardDataModel;
  final Function(CardDataModel) onPressButton; // Повертаємо оновлену модель
  final String buttonText;
  final IconData buttonIcon;
  final bool viewButton;
  final bool viewId;
  final bool viewInfo;
  final VoidCallback? onPressInfo;
  final Widget? customStatusWidget;



  const DynamicUpdateCard({
    super.key,
    required this.cardDataModel,
    required this.onPressButton,
    this.buttonText = "Зберегти",
    this.buttonIcon = Icons.cloud_upload,
    this.viewButton = true,
    this.viewInfo = false,
    this.viewId = false,
    this.onPressInfo,
    this.customStatusWidget,
  });

  @override
  State<DynamicUpdateCard> createState() => _DynamicUpdateCardState();
}

class _DynamicUpdateCardState extends State<DynamicUpdateCard> {
  late Map<String, TextEditingController> _controllers;
  late bool _currentStatus;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  void _initializeData() {
    _currentStatus = widget.cardDataModel.isEnabled ?? true;
    _controllers = {
      for (var field in widget.cardDataModel.fields) field.key: TextEditingController(text: field.value.toString()),
    };
  }

  @override
  void dispose() {
    for (var c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<bool> _handleStatusChange(bool newValue) async {
    setState(() => _currentStatus = newValue);
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 700),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(25.0),
            child: Column(
              children: [
                Row(
                  spacing: 4,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (widget.viewId) Text("id: ${widget.cardDataModel.id}", style: theme.textTheme.displaySmall),
                    const Spacer(),
                    if (widget.viewInfo)
                      InkWell(
                        onTap: widget.onPressInfo,
                        borderRadius: BorderRadius.circular(10), // ефект натискання буде круглим
                        child: Padding(
                          padding: EdgeInsets.all(4), // задаєте свій відступ вручну
                          child: Icon(Icons.info_outline, size: 15, color: theme.colorScheme.shadow.withOpacity(0.3)),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                ...widget.cardDataModel.fields.map((field) {
                  final metadata = FieldMetadata.lookup(field.key);

                  Widget inputWidget;

                  // Логіка вибору віджета
                  if (field.isDropdown == true) {
                    // ВАЖЛИВО: для Dropdown використовуйте ваш статичний метод
                    inputWidget = VigVamInputField.getDropdownGeneric(
                      context: context,
                      placeholder: metadata.label,
                      icon: Icon(metadata.icon),
                      startValue: field.value, // Поточне значення
                      items: field.dropdownItems!, // Список елементів
                      onChanged: (val) {
                        // Оновлюємо значення в контролері або стані
                        setState(() => field.value = val);
                      },
                    );
                  } else if (field.isDatePicker == true) {
                    inputWidget = VigVamInputField.getDatePickerField(context, _controllers[field.key]!, metadata.label, initialDate: DateTime.tryParse(field.key));
                  } else {
                    inputWidget = VigVamInputField(
                      controller: _controllers[field.key]!,
                      labelText: metadata.label,
                      prefixIcon: Icon(metadata.icon, color: theme.colorScheme.primary),
                      keyboardType: field.keyboardType,
                      textInputAction: TextInputAction.next,
                    );
                  }


                  return Padding(padding: const EdgeInsets.only(bottom: 12.0), child: inputWidget);
                }),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (widget.cardDataModel.isEnabled != null) ...[
                      Row(
                        children: [
                          const SizedBox(width: 2),
                          // Switch(
                          //   value: _currentStatus,
                          //   onChanged: (val) => setState(() {
                          //     _handleStatusChange(val);
                          //   }),
                          // ),
                          widget.customStatusWidget ?? SizedBox(),
                        ],
                      ),
                    ],

                    const Spacer(), // <--- Ця пружина забере весь вільний простір
                    if(widget.viewButton)
                      ButtonSaveVigVam(
                        text: widget.buttonText,
                        icon: widget.buttonIcon,
                        onPressed: () {
                          FocusScope.of(context).unfocus();

                          // Збираємо дані назад у список CardField
                          final updatedFields = widget.cardDataModel.fields.map((f) {
                            return CardField(key: f.key, value: _controllers[f.key]!.text, keyboardType: f.keyboardType);
                          }).toList();

                          // Створюємо оновлену модель для повернення
                          final updatedModel = CardDataModel(
                            id: widget.cardDataModel.id,
                            fields: updatedFields,
                            isEnabled: _currentStatus,
                          );

                          widget.onPressButton(updatedModel);
                        },
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}



class DynamicViewCard extends StatelessWidget {
  final CardDataModel cardDataModel;
  final VoidCallback onPressButton;
  final String buttonText;
  final IconData buttonIcon;
  final bool viewId;
  final bool viewInfo;
  final VoidCallback? onPressInfo;

  const DynamicViewCard({
    super.key,
    required this.cardDataModel,
    required this.onPressButton,
    this.buttonText = "Редагувати",
    this.buttonIcon = Icons.edit_outlined,
    this.viewId = false,
    this.viewInfo = false,
    this.onPressInfo,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 700),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.only(left: 25, right: 25, bottom: 25, top: 10),
            child: Column(
              children: [
                Row(
                  spacing: 4,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (viewId) Text("id: ${cardDataModel.id}", style: theme.textTheme.displaySmall),
                    const Spacer(),
                    if (viewInfo)
                      InkWell(
                        onTap: onPressInfo,
                        borderRadius: BorderRadius.circular(10), // ефект натискання буде круглим
                        child: Padding(
                          padding: EdgeInsets.all(4), // задаєте свій відступ вручну
                          child: Icon(Icons.info_outline, size: 15, color: theme.colorScheme.shadow.withOpacity(0.3)),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Column(
                  children: [
                    // Вивід статичних полів через ітерацію по моделі
                    ...cardDataModel.fields.map((field) {
                      // Використовуємо твій єдиний метод lookup
                      final metadata = FieldMetadata.lookup(field.key);

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10.0),
                        child: VigVamInputField.getStaticViewField(
                          context: context,
                          label: metadata.label, // Назва з метаданих
                          value: (field.value.toString().isEmpty) ? "—" : field.value.toString(), // Значення з моделі
                          fieldIcon: metadata.icon, // Іконка з метаданих
                        ),
                      );
                    }),
                    const SizedBox(height: 2),
                    // Твоя стандартна кнопка збереження/редагування
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween, // Розштовхує елементи по краях
                      children: [
                        if (cardDataModel.isEnabled != null) ...[
                          Padding(padding: const EdgeInsets.all(10.0), child: _buildStatusBadge(cardDataModel.isEnabled!)),
                        ],

                        const Spacer(), // <--- Ця пружина забере весь вільний простір

                        ButtonSaveVigVam(text: buttonText, icon: buttonIcon, onPressed: onPressButton),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Кольоровий статус-бейдж (візуально відрізняється від Switch у режимі редагування)
  Widget _buildStatusBadge(bool isEnabled) {
    final Color color = isEnabled ? Colors.green : Colors.red;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(isEnabled ? "ENABLED" : "DISABLED", style: TextStyle(color: color, fontSize: 10)),
    );
  }
}









