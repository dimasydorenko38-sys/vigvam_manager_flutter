import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../configurations/constants.dart';
import '../dto/selectable_item_dto.dart';

class VigVamInputField extends StatefulWidget {
  final TextEditingController controller;
  final String labelText;
  final Icon prefixIcon;
  final bool isPassword;
  final Iterable<String>? autofill;
  final TextInputAction textInputAction;

  const VigVamInputField({
    super.key,
    required this.controller,
    required this.labelText,
    required this.prefixIcon,
    this.isPassword = false,
    this.autofill,
    this.textInputAction = TextInputAction.next,
  });

  @override
  State<VigVamInputField> createState() => _VigVamInputFieldState();

  static InputDecoration getVigVamInputDecoration({required String labelText, required Widget? prefixIcon, Widget? suffixIcon}) {
    return InputDecoration(
      labelText: labelText,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      border: OutlineInputBorder(borderRadius: VigVamConstants.myBorderRadius),
    );
  }

  static Widget getPhoneInput(TextEditingController controller) {
    return SizedBox(
      width: kIsWeb ? 400 : double.infinity,
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.phone,
        autofillHints: const [AutofillHints.telephoneNumber],
        decoration: getVigVamInputDecoration(labelText: 'Введіть номер телефону', prefixIcon: Icon(Icons.phone)),
      ),
    );
  }

  static Widget getDatePickerFieldAndroidStyle(BuildContext context, TextEditingController controller, String labelText) {
    return TextField(
      controller: controller,
      readOnly: true,
      autofillHints: [AutofillHints.birthdayDay],
      decoration: getVigVamInputDecoration(labelText: labelText, prefixIcon: Icon(Icons.calendar_month)),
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

  static Widget getDatePickerField(BuildContext context, TextEditingController controller, String labelText) {
    final DateTime initialDate = DateTime(DateTime.now().year - 3, DateTime.now().month, DateTime.now().day);

    return SizedBox(
      width: kIsWeb ? 400 : double.infinity,
      child: TextField(
        controller: controller,
        readOnly: true,
        style: const TextStyle(fontFamily: 'Montserrat'),
        decoration: getVigVamInputDecoration(labelText: labelText, prefixIcon: const Icon(Icons.calendar_month)),
        onTap: () {
          DateTime tempDate = DateTime.now();

          showCupertinoModalPopup(
            context: context,
            builder: (context) => Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.only(topLeft: Radius.circular(VigVamConstants.myBorderRadiusDouble), topRight: Radius.circular(VigVamConstants.myBorderRadiusDouble)),
                color: VigVamColors.backgroundColor,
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
                      initialDateTime: initialDate,
                      minimumYear: 2000,
                      maximumDate: DateTime.now(),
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
    required String placeholder,
    required Widget icon,
    required T? resultValue,
    required List<SelectableGenericItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return DropdownButtonFormField<T>(
      value: resultValue,
      isExpanded: true,
      decoration: getVigVamInputDecoration(labelText: placeholder, prefixIcon: icon),
      items: items.map((item) {
        return DropdownMenuItem<T>(
          value: item.id,
          child: Tooltip(
            message: item.title,
            triggerMode: TooltipTriggerMode.longPress,
            waitDuration: const Duration(milliseconds: 1),
            showDuration: const Duration(seconds: 3),
            child: Text(item.title, overflow: TextOverflow.ellipsis, maxLines: 2),
          ),
        );
      }).toList(),
      onChanged: onChanged,
      borderRadius: VigVamConstants.myBorderRadius,
      elevation: 8,
      icon: const Icon(Icons.arrow_drop_down_circle_outlined),
      dropdownColor: VigVamColors.backgroundColor,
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
    return SizedBox(
      width: kIsWeb ? 400 : double.infinity,
      child: TextField(
        controller: widget.controller,
        obscureText: _obscureText,
        textInputAction: widget.textInputAction,
        autofillHints: widget.autofill ?? [widget.isPassword ? AutofillHints.password : AutofillHints.username],
        decoration: VigVamInputField.getVigVamInputDecoration(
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
