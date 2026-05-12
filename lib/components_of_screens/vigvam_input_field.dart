import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../configurations/constants.dart';
import '../dto/selectable_item_dto.dart';

class VigVamInputField extends StatefulWidget {
  // final TextEditingController controller;
  // final String labelText;
  // final Icon prefixIcon;
  // final bool isPassword;
  // final Iterable<String>? autofill;
  // final TextInputAction textInputAction;
  //
  // const VigVamInputField({
  //   super.key,
  //   required this.controller,
  //   required this.labelText,
  //   required this.prefixIcon,
  //   this.isPassword = false,
  //   this.autofill,
  //   this.textInputAction = TextInputAction.next,
  // });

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

  static Widget getStaticViewField({required String label, required String value, required IconData fieldIcon}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.15),
        borderRadius: VigVamConstants.myBorderRadius,
        border: Border.all(color: Colors.black.withOpacity(0.8), width: 0.5),
      ),
      child: Row(
        children: [
          Icon(fieldIcon, color: VigVamColors.primaryThemeColor),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label, // Назва поля зверху
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                  ),
                ),
                Text(
                  value, // Значення
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static InputDecoration getVigVamInputDecoration({
    required String labelText,
    required Widget? prefixIcon,
    Widget? suffixIcon,
    double fontSize = 16,
  }) {
    return InputDecoration(
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      filled: false,
      labelStyle: TextStyle(fontSize: fontSize),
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
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(VigVamConstants.myBorderRadiusDouble),
                  topRight: Radius.circular(VigVamConstants.myBorderRadiusDouble),
                ),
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
                      minimumYear: 1950,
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
    double fontSize = 16,
  }) {
    return DropdownButtonFormField<T>(
      value: resultValue,
      isExpanded: true,
      decoration: getVigVamInputDecoration(labelText: placeholder, prefixIcon: icon, fontSize: fontSize),
      style: TextStyle(fontSize: fontSize, color: Colors.black),
      selectedItemBuilder: (BuildContext context) {
        return items.map<Widget>((item) {
          return Text(
            item.title,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            style: TextStyle(fontSize: fontSize),
          );
        }).toList();
      },
      items: items.map((item) {
        return DropdownMenuItem<T>(
          value: item.id,
          child: Tooltip(
            message: item.title,
            triggerMode: TooltipTriggerMode.longPress,
            waitDuration: const Duration(milliseconds: 1),
            showDuration: const Duration(seconds: 3),
            child: Text(
              item.title,
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
              style: TextStyle(fontSize: fontSize,),
            ),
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

// class _VigVamInputFieldState extends State<VigVamInputField> {
//   late bool _obscureText;
//
//   @override
//   void initState() {
//     super.initState();
//     _obscureText = widget.isPassword;
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return SizedBox(
//       width: kIsWeb ? 400 : double.infinity,
//       child: TextField(
//         controller: widget.controller,
//         obscureText: _obscureText,
//         textInputAction: widget.textInputAction,
//         autofillHints: widget.autofill ?? [widget.isPassword ? AutofillHints.password : AutofillHints.username],
//         decoration: VigVamInputField.getVigVamInputDecoration(
//           labelText: widget.labelText,
//           prefixIcon: widget.prefixIcon,
//           suffixIcon: widget.isPassword
//               ? IconButton(
//                   icon: Icon(_obscureText ? Icons.visibility_off : Icons.visibility, color: Colors.grey),
//                   onPressed: () {
//                     setState(() {
//                       _obscureText = !_obscureText;
//                     });
//                   },
//                 )
//               : null,
//         ),
//       ),
//     );
//   }
// }


class _VigVamInputFieldState extends State<VigVamInputField> {
  late bool _obscureText;

  @override
  void initState() {
    super.initState();
    _obscureText = widget.isPassword;
  }

  @override
  Widget build(BuildContext context) {
    // Визначаємо тип клавіатури: пріоритет у переданого keyboardType,
    // інакше перевіряємо чи це пароль.
    final effectiveKeyboardType = widget.keyboardType ??
        (widget.isPassword ? TextInputType.visiblePassword : TextInputType.text);

    return SizedBox(
      width: kIsWeb ? 400 : double.infinity,
      child: TextField(
        controller: widget.controller,
        obscureText: _obscureText,
        textInputAction: widget.textInputAction,
        keyboardType: effectiveKeyboardType, // Використовуємо тут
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
