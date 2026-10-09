import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:vigvam_manager/configurations/vigvam_dialogs.dart';
import '../configurations/constants.dart';
import '../dto/selectable_item_dto.dart';

class VigVamInputField extends StatefulWidget {
  final TextEditingController controller;
  final String labelText;
  final Icon prefixIcon;
  final bool isPassword;
  final Iterable<String>? autofill;
  final TextInputAction textInputAction;
  final TextInputType? keyboardType; // Додано необов'язкове поле

  const VigVamInputField({
    super.key,
    required this.controller,
    required this.labelText,
    required this.prefixIcon,
    this.isPassword = false,
    this.autofill,
    this.textInputAction = TextInputAction.next,
    this.keyboardType, // Додано в конструктор
  });

  @override
  State<VigVamInputField> createState() => _VigVamInputFieldState();

  static Widget genericSwitch({
    required BuildContext context,
    required bool initialState,
    required Future<bool> Function() onActivate,
    required Future<bool> Function() onDeactivate,
    required Function(bool success) onComplete,
  }) {
    return StatefulBuilder(
      builder: (context, setState) {
        bool currentValue = initialState;

        return Switch(
          value: currentValue,
          onChanged: (bool newValue) async {
            bool? confirmed = await showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text("УВАГА!"),
                content: Text(newValue ? "Активувати запис?" : "Деактивувати запис?"),
                actions: [
                  TextButton(
                    style: TextButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      shape: RoundedRectangleBorder(borderRadius: VigVamConstants.myBorderRadius),
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                    ),
                    onPressed: () => Navigator.pop(context, false),
                    child: Text("Ні", style: Theme.of(context).textTheme.labelLarge),
                  ),
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: Text("Так", style: Theme.of(context).textTheme.labelMedium),
                  ),
                ],
              ),
            );

            if (confirmed != true) return;

            VigVamDialogs.showLoading(context);
            bool isSuccess = false;
            try {
              if (newValue) {
                isSuccess = await onActivate();
                VigVamDialogs.hideLoading(context);
              } else {
                isSuccess = await onDeactivate();
                VigVamDialogs.hideLoading(context);
              }
            } catch (e) {
              log("Switch Error: $e");
              isSuccess = false;
              VigVamDialogs.hideLoading(context);
            }

            if (context.mounted) {
              // 3. Закриваємо лоадер
              VigVamDialogs.hideLoading(context);

              if (isSuccess) {
                // Оновлюємо стан внутрішнього світча
                setState(() => currentValue = newValue);
                VigVamDialogs.showCustomSnackBar(context, "Дані оновлено");
                VigVamDialogs.hideLoading(context);
              } else {
                VigVamDialogs.showCustomSnackBar(context, "Помилка оновлення", isError: true);
                VigVamDialogs.hideLoading(context);
              }
              onComplete(isSuccess);
            }
          },
        );
      },
    );
  }

  static Widget getTimePickerField({
    required BuildContext context,
    required TextEditingController controller,
    required String labelText,
    Duration? initialTimer,
    IconData prefixIcon = Icons.access_time,
  }) {
    // 🚀 ТЕМА: Отримуємо тему через context
    final theme = Theme.of(context);

    return TextField(
      controller: controller,
      readOnly: true,
      style: const TextStyle(fontFamily: 'Montserrat'),
      // Твій основний шрифт
      decoration: getVigVamInputDecoration(context: context, labelText: labelText, prefixIcon: Icon(prefixIcon)),
      onTap: () {
        Duration initialDuration = const Duration();

        // Якщо в контролері вже є текст типу "14:30", розпарсимо його для пікера
        if (controller.text.contains(':')) {
          final parts = controller.text.split(':');
          if (parts.length == 2) {
            final hours = int.tryParse(parts[0]) ?? 0;
            final minutes = int.tryParse(parts[1]) ?? 0;
            initialDuration = Duration(hours: hours, minutes: minutes);
          }
        } else if (initialTimer != null) {
          initialDuration = initialTimer!;
        }

        Duration tempDuration = initialDuration;

        showCupertinoModalPopup(
          context: context,
          builder: (context) => Container(
            height: 300,
            decoration: BoxDecoration(
              color: theme.colorScheme.surface.withOpacity(0.87),
              borderRadius: BorderRadius.vertical(top: Radius.circular(VigVamConstants.myBorderRadiusDouble)),
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 5),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        labelText,
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 16,
                          fontWeight: FontWeight.normal,
                          decoration: TextDecoration.none,
                        ),
                      ),
                      CupertinoButton(
                        padding: EdgeInsets.zero,
                        child: const Text('Готово'),
                        onPressed: () {
                          final String hours = tempDuration.inHours.toString().padLeft(2, '0');
                          final String minutes = (tempDuration.inMinutes % 60).toString().padLeft(2, '0');
                          controller.text = "$hours:$minutes";
                          Navigator.of(context).pop();
                        },
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: CupertinoTimerPicker(
                    mode: CupertinoTimerPickerMode.hm,
                    initialTimerDuration: initialDuration, // Використовуємо обчислений проміжок
                    onTimerDurationChanged: (Duration newDuration) {
                      tempDuration = newDuration;
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static Widget getStaticViewField({
    required BuildContext context,
    required String label,
    required String value,
    required IconData fieldIcon,
  }) {
    final theme = Theme.of(context);

    return TextField(
      readOnly: true,
      controller: TextEditingController(text: value),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: theme.textTheme.bodySmall?.copyWith(color: Colors.grey),
        floatingLabelStyle: theme.textTheme.bodyMedium,
        floatingLabelBehavior: FloatingLabelBehavior.always,
        prefixIcon: Icon(fieldIcon, color: theme.colorScheme.primary),

        // 🚀 ТЕМА: Рамка, яка тепер відповідає вашій системі
        enabledBorder: OutlineInputBorder(
          borderRadius: VigVamConstants.myBorderRadius,
          borderSide: BorderSide(color: theme.colorScheme.outline.withOpacity(0.5)),
        ),
        focusedBorder: OutlineInputBorder(borderRadius: VigVamConstants.myBorderRadius),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      ),
      style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
    );
  }

  static InputDecoration getVigVamInputDecoration({
    required BuildContext context,
    required String labelText,
    required Widget? prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(labelText: labelText, prefixIcon: prefixIcon, suffixIcon: suffixIcon);
  }

  static Widget getPhoneInput(BuildContext context, TextEditingController controller) {
    return SizedBox(
      width: kIsWeb ? 400 : double.infinity,
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.phone,
        autofillHints: const [AutofillHints.telephoneNumber],
        decoration: getVigVamInputDecoration(context: context, labelText: 'Номер телефону', prefixIcon: const Icon(Icons.phone)),
      ),
    );
  }

  static Widget getDateRangePickerField(
    BuildContext context,
    TextEditingController controller,
    String labelText, {
    required DateTime initialStart,
    required DateTime initialEnd,
    required void Function(DateTime startDate, DateTime endDate) onDatesSelected,
  }) {
    // Якщо контролер порожній, ставимо початкове значення
    if (controller.text.isEmpty) {
      String startStr =
          "${initialStart.day.toString().padLeft(2, '0')}.${initialStart.month.toString().padLeft(2, '0')}.${initialStart.year}";
      String endStr =
          "${initialEnd.day.toString().padLeft(2, '0')}.${initialEnd.month.toString().padLeft(2, '0')}.${initialEnd.year}";
      controller.text = "$startStr - $endStr";
    }

    return InkWell(
      onTap: () async {
        DateTimeRange? pickedRange = await showDateRangePicker(
          context: context,
          initialDateRange: DateTimeRange(start: initialStart, end: initialEnd),
          firstDate: DateTime(2019),
          lastDate: DateTime(initialEnd.year + 2),
        );

        if (pickedRange != null) {
          String startStr =
              "${pickedRange.start.day.toString().padLeft(2, '0')}.${pickedRange.start.month.toString().padLeft(2, '0')}.${pickedRange.start.year}";
          String endStr =
              "${pickedRange.end.day.toString().padLeft(2, '0')}.${pickedRange.end.month.toString().padLeft(2, '0')}.${pickedRange.end.year}";

          controller.text = "$startStr - $endStr";
          onDatesSelected(pickedRange.start, pickedRange.end);
        }
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Theme.of(context).colorScheme.primary.withOpacity(0.5), width: 0.5)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.calendar_month_rounded, size: 16, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 8),
            Text(controller.text, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  static Widget getDatePickerFieldAndroidStyle(BuildContext context, TextEditingController controller, String labelText) {
    return TextField(
      controller: controller,
      readOnly: true,
      autofillHints: const [AutofillHints.birthdayDay],
      decoration: getVigVamInputDecoration(context: context, labelText: labelText, prefixIcon: const Icon(Icons.calendar_month)),
      onTap: () async {
        DateTime? pickedDate = await showDatePicker(
          context: context,
          initialDate: DateTime.now(),
          firstDate: DateTime(1950),
          lastDate: DateTime.now(),
          initialEntryMode: DatePickerEntryMode.input,
        );

        if (pickedDate != null) {
          String day = pickedDate.day.toString().padLeft(2, '0');
          String month = pickedDate.month.toString().padLeft(2, '0');
          String year = pickedDate.year.toString();
          String formattedDate = "$day.$month.$year"; // Тепер буде 22.02.2026
          controller.text = formattedDate;
        }
      },
    );
  }

  static Widget getDatePickerField(
      BuildContext context,
      TextEditingController controller,
      String labelText, {
        DateTime? initialDate,
        TextInputType? keyboardType,
      }) {
    final theme = Theme.of(context);

    return SizedBox(
      width: kIsWeb ? 400 : double.infinity,
      child: TextField(
        controller: controller,
        readOnly: true,
        keyboardType: keyboardType ?? TextInputType.none,
        style: const TextStyle(fontFamily: 'Montserrat'),
        decoration: getVigVamInputDecoration(
          context: context,
          labelText: labelText,
          prefixIcon: const Icon(Icons.calendar_month),
        ),
        onTap: () {
          // 1. Визначаємо початкову дату з пріоритетом на контролер:
          DateTime startingDate = DateTime.now();

          if (controller.text.isNotEmpty && controller.text.contains('.')) {
            final parts = controller.text.split('.');
            if (parts.length == 3) {
              final day = int.tryParse(parts[0]) ?? DateTime.now().day;
              final month = int.tryParse(parts[1]) ?? DateTime.now().month;
              final year = int.tryParse(parts[2]) ?? DateTime.now().year;
              startingDate = DateTime(year, month, day);
            }
          } else if (initialDate != null) {
            startingDate = initialDate;
          }

          // Тимчасова дата для барабана починається з обраної стартової дати
          DateTime tempDate = startingDate;

          showCupertinoModalPopup(
            context: context,
            builder: (context) => Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(VigVamConstants.myBorderRadiusDouble),
                  topRight: Radius.circular(VigVamConstants.myBorderRadiusDouble),
                ),
                color: theme.colorScheme.surface,
              ),
              height: 300,
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Text(
                          labelText,
                          style: const TextStyle(
                            fontWeight: FontWeight.normal,
                            fontSize: 16,
                            color: Colors.grey,
                            decoration: TextDecoration.none,
                          ),
                        ),
                        CupertinoButton(
                          padding: EdgeInsets.zero,
                          child: const Text('Готово', style: TextStyle(fontWeight: FontWeight.normal)),
                          onPressed: () {
                            String day = tempDate.day.toString().padLeft(2, '0');
                            String month = tempDate.month.toString().padLeft(2, '0');
                            String year = tempDate.year.toString();
                            controller.text = "$day.$month.$year";
                            Navigator.of(context).pop();
                          },
                        ),
                      ],
                    ),
                  ),
                  // Барабан вибору дати
                  Expanded(
                    child: CupertinoDatePicker(
                      mode: CupertinoDatePickerMode.date,
                      initialDateTime: startingDate, // Ставимо правильну початкову позицію
                      minimumYear: 1990,
                      onDateTimeChanged: (DateTime newDate) {
                        tempDate = newDate; // Оновлюємо тимчасову дату при скролі
                      },
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  static Widget getDropdownGeneric<T>({
    required BuildContext context,
    required String placeholder,
    required Widget icon,
    required T? startValue,
    required List<SelectableGenericItem<T>> items,
    required ValueChanged<T?> onChanged,
    double fontSize = 14,
  }) {
    final theme = Theme.of(context);

    final itemsPlusNull = List<SelectableGenericItem<T>>.from(items);
    itemsPlusNull.add(SelectableGenericItem(id: null, title: "–"));

    // Виключно перевірка на наявність вхідного елемента
    bool valueExists = startValue == null || itemsPlusNull.any((item) => item.id == startValue);
    if (!valueExists) {
      itemsPlusNull.add(
        SelectableGenericItem(
          id: startValue,
          title: "id: $startValue | не знайдено",
        ),
      );
    }
    if(startValue == 0 || startValue == ''){
      startValue = null;
    }

    return DropdownButtonFormField<T>(
      value: startValue,
      isExpanded: true,
      decoration: getVigVamInputDecoration(
        context: context,
        labelText: placeholder,
        prefixIcon: icon,
      ).copyWith(
        prefixIconConstraints: const BoxConstraints(minWidth: 36, minHeight: 20),
        contentPadding: const EdgeInsets.only(left: 4, right: 1, top: 8, bottom: 8),
      ),
      style: theme.textTheme.bodyMedium,
      selectedItemBuilder: (BuildContext context) {
        return itemsPlusNull.map<Widget>((item) {
          return Row(
            children: [
              if (item.color != null) ...[
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(color: item.color, shape: BoxShape.circle),
                ),
                const SizedBox(width: 1),
              ],
              Expanded(
                child: Text(
                  item.title,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: TextStyle(fontSize: fontSize),
                ),
              ),
            ],
          );
        }).toList();
      },

      // Вигляд елементів у випадаючому списку
      items: itemsPlusNull.map((item) {
        return DropdownMenuItem<T>(
          value: item.id,
          child: Row(
            children: [
              if (item.color != null) ...[
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(color: item.color, shape: BoxShape.circle),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: Text(
                  item.title,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                  style: TextStyle(fontSize: fontSize), // звичайний колір тексту
                ),
              ),
            ],
          ),
        );
      }).toList(),

      onChanged: onChanged,
      borderRadius: VigVamConstants.myBorderRadius,
      elevation: 8,
      icon: const Icon(Icons.arrow_drop_down_circle_outlined),
      dropdownColor: theme.colorScheme.surface,
    );
  }
}

class _VigVamInputFieldState extends State<VigVamInputField> {
  late bool _obscureText;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.isPassword;
  }

  @override
  Widget build(BuildContext context) {
    final effectiveKeyboardType = widget.keyboardType ?? (widget.isPassword ? TextInputType.visiblePassword : TextInputType.text);

    return SizedBox(
      width: kIsWeb ? 400 : double.infinity,
      child: TextField(
        controller: widget.controller,
        obscureText: _obscureText,
        textInputAction: widget.textInputAction,
        onTapOutside: (event) => FocusManager.instance.primaryFocus?.unfocus(),
        keyboardType: effectiveKeyboardType,
        autofillHints: widget.autofill ?? [widget.isPassword ? AutofillHints.password : AutofillHints.username],
        decoration: VigVamInputField.getVigVamInputDecoration(
          context: context,
          labelText: widget.labelText,
          prefixIcon: widget.prefixIcon,
          suffixIcon: widget.isPassword
              ? IconButton(
                  icon: Icon(_obscureText ? Icons.visibility_off : Icons.visibility, color: Colors.grey),
                  onPressed: () {
                    setState(() {
                      _obscureText = !_obscureText;
                    });
                  },
                )
              : null,
        ),
      ),
    );
  }
}
