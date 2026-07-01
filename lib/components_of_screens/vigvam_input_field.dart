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
            VigVamDialogs.showLoading(context);
            bool isSuccess = false;
            try {
              if (newValue) {
                isSuccess = await onActivate();
              } else {
                isSuccess = await onDeactivate();
              }
            } catch (e) {
              log("Switch Error: $e");
              isSuccess = false;
            }

            if (context.mounted) {
              // 3. Закриваємо лоадер
              VigVamDialogs.hideLoading(context);

              if (isSuccess) {
                // Оновлюємо стан внутрішнього світча
                setState(() => currentValue = newValue);
                VigVamDialogs.showCustomSnackBar(context, "Дані оновлено");
              } else {
                VigVamDialogs.showCustomSnackBar(context, "Помилка оновлення", isError: true);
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
        if (controller.text.isEmpty || initialTimer == null) {
          initialTimer = const Duration(hours: 0, minutes: 0);
        }

        Duration? tempDuration = initialTimer;

        showCupertinoModalPopup(
          context: context,
          builder: (context) => Container(
            height: 300,
            decoration: BoxDecoration(
              // 🚀 ТЕМА: Замінюємо константу фону на surface з теми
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
                          final String hours = tempDuration!.inHours.toString().padLeft(2, '0');
                          final String minutes = (tempDuration!.inMinutes % 60).toString().padLeft(2, '0');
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
                    initialTimerDuration: initialTimer!,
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
        focusedBorder: OutlineInputBorder(
          borderRadius: VigVamConstants.myBorderRadius,
        ),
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
    return InputDecoration(
      labelText: labelText,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
    );
  }

  static Widget getPhoneInput(BuildContext context,TextEditingController controller) {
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
    initialDate ??= DateTime(DateTime.now().year - 3, DateTime.now().month, DateTime.now().day);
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
          DateTime tempDate = DateTime.now();

          showCupertinoModalPopup(
            context: context,
            builder: (context) => Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(VigVamConstants.myBorderRadiusDouble),
                  topRight: Radius.circular(VigVamConstants.myBorderRadiusDouble),
                ),
                // 🚀 ТЕМА: Змінюємо константу фону на surface з теми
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
                      initialDateTime: initialDate,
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

    return DropdownButtonFormField<T>(
      value: startValue,
      isExpanded: true,
      decoration: getVigVamInputDecoration(context: context, labelText: placeholder, prefixIcon: icon),
      // style: TextStyle(fontSize: fontSize, color: Colors.black),
      style: theme.textTheme.bodyMedium,
      selectedItemBuilder: (BuildContext context) {
        return items.map<Widget>((item) {
          return Text(
            item.title,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            // style: theme.textTheme.bodyMedium,
            // style: TextStyle(fontSize: fontSize),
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
              style: TextStyle(fontSize: fontSize),
            ),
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

// import 'dart:developer';
//
// import 'package:flutter/cupertino.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:vigvam_manager/configurations/vigvam_dialogs.dart';
// import '../configurations/constants.dart';
// import '../dto/selectable_item_dto.dart';
//
// class VigVamInputField extends StatefulWidget {
//   final TextEditingController controller;
//   final String labelText;
//   final Icon prefixIcon;
//   final bool isPassword;
//   final Iterable<String>? autofill;
//   final TextInputAction textInputAction;
//   final TextInputType? keyboardType; // Додано необов'язкове поле
//
//   const VigVamInputField({
//     super.key,
//     required this.controller,
//     required this.labelText,
//     required this.prefixIcon,
//     this.isPassword = false,
//     this.autofill,
//     this.textInputAction = TextInputAction.next,
//     this.keyboardType, // Додано в конструктор
//   });
//
//   @override
//   State<VigVamInputField> createState() => _VigVamInputFieldState();
//
//   static Widget genericSwitch({
//     required BuildContext context,
//     required bool initialState,
//     required Future<bool> Function() onActivate,
//     required Future<bool> Function() onDeactivate,
//     required Function(bool success) onComplete,
//   }) {
//     return StatefulBuilder(
//       builder: (context, setState) {
//         bool currentValue = initialState;
//
//         return Switch(
//           value: currentValue,
//           activeColor: VigVamColors.primaryThemeColor,
//           activeTrackColor: VigVamColors.primaryThemeColor.withOpacity(0.4),
//           onChanged: (bool newValue) async {
//             VigVamDialogs.showLoading(context);
//
//             bool isSuccess = false;
//             try {
//               if (newValue) {
//                 isSuccess = await onActivate();
//               } else {
//                 isSuccess = await onDeactivate();
//               }
//             } catch (e) {
//               log("Switch Error: $e");
//               isSuccess = false;
//             }
//
//             if (context.mounted) {
//               // 3. Закриваємо лоадер
//               VigVamDialogs.hideLoading(context);
//
//               if (isSuccess) {
//                 // Оновлюємо стан внутрішнього світча
//                 setState(() => currentValue = newValue);
//                 VigVamDialogs.showCustomSnackBar(context, "Дані оновлено");
//               } else {
//                 VigVamDialogs.showCustomSnackBar(context, "Помилка оновлення", isError: true);
//               }
//               onComplete(isSuccess);
//             }
//           },
//         );
//       },
//     );
//   }
//
//   static Widget getTimePickerField({
//     required BuildContext context,
//     required TextEditingController controller,
//     required String labelText,
//     Duration? initialTimer,
//     IconData prefixIcon = Icons.access_time,
//   }) {
//     return TextField(
//       controller: controller,
//       readOnly: true,
//       style: const TextStyle(fontFamily: 'Montserrat'),
//       // Твій основний шрифт
//       decoration: getVigVamInputDecoration(labelText: labelText, prefixIcon: Icon(prefixIcon)),
//       onTap: () {
//         if (controller.text.isEmpty || initialTimer == null) {
//           initialTimer = Duration(hours: 0, minutes: 0);
//         }
//
//         Duration? tempDuration = initialTimer;
//
//         showCupertinoModalPopup(
//           context: context,
//           builder: (context) => Container(
//             height: 300,
//             decoration: BoxDecoration(
//               color: VigVamColors.backgroundColor.withOpacity(0.87),
//               borderRadius: BorderRadius.vertical(top: Radius.circular(VigVamConstants.myBorderRadiusDouble)),
//             ),
//             child: Column(
//               children: [
//                 Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 5),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text(
//                         labelText,
//                         style: const TextStyle(color: Colors.grey, fontSize: 16, fontWeight: FontWeight.normal, decoration: TextDecoration.none),
//                       ),
//                       CupertinoButton(
//                         padding: EdgeInsets.zero,
//                         child: const Text('Готово'),
//                         onPressed: () {
//                           final String hours = tempDuration!.inHours.toString().padLeft(2, '0');
//                           final String minutes = (tempDuration!.inMinutes % 60).toString().padLeft(2, '0');
//                           controller.text = "$hours:$minutes";
//                           Navigator.of(context).pop();
//                         },
//                       ),
//                     ],
//                   ),
//                 ),
//                 Expanded(
//                   child: CupertinoTimerPicker(
//                     mode: CupertinoTimerPickerMode.hm,
//                     initialTimerDuration: initialTimer!,
//                     onTimerDurationChanged: (Duration newDuration) {
//                       tempDuration = newDuration;
//                     },
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }
//
//   static Widget getStaticViewField({required String label, required String value, required IconData fieldIcon}) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
//       decoration: BoxDecoration(
//         color: Colors.grey.withOpacity(0.15),
//         borderRadius: VigVamConstants.myBorderRadius,
//         border: Border.all(color: Colors.black.withOpacity(0.8), width: 0.5),
//       ),
//       child: Row(
//         children: [
//           Icon(fieldIcon, color: VigVamColors.primaryThemeColor),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   label, // Назва поля зверху
//                   style: TextStyle(fontSize: 11, color: Colors.grey),
//                 ),
//                 Text(
//                   value, // Значення
//                   style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   static InputDecoration getVigVamInputDecoration({
//     required String labelText,
//     required Widget? prefixIcon,
//     Widget? suffixIcon,
//     double fontSize = 16,
//   }) {
//     return InputDecoration(
//       isDense: true,
//       contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
//       filled: false,
//       labelStyle: TextStyle(fontSize: fontSize),
//       labelText: labelText,
//       prefixIcon: prefixIcon,
//       suffixIcon: suffixIcon,
//       border: OutlineInputBorder(borderRadius: VigVamConstants.myBorderRadius),
//     );
//   }
//
//   static Widget getPhoneInput(TextEditingController controller) {
//     return SizedBox(
//       width: kIsWeb ? 400 : double.infinity,
//       child: TextField(
//         controller: controller,
//         keyboardType: TextInputType.phone,
//         autofillHints: const [AutofillHints.telephoneNumber],
//         decoration: getVigVamInputDecoration(labelText: 'Введіть номер телефону', prefixIcon: Icon(Icons.phone)),
//       ),
//     );
//   }
//
//   static Widget getDatePickerFieldAndroidStyle(BuildContext context, TextEditingController controller, String labelText) {
//     return TextField(
//       controller: controller,
//       readOnly: true,
//       autofillHints: [AutofillHints.birthdayDay],
//       decoration: getVigVamInputDecoration(labelText: labelText, prefixIcon: Icon(Icons.calendar_month)),
//       onTap: () async {
//         DateTime? pickedDate = await showDatePicker(
//           context: context,
//           initialDate: DateTime.now(),
//           firstDate: DateTime(1950),
//           lastDate: DateTime.now(),
//           initialEntryMode: DatePickerEntryMode.input,
//         );
//
//         if (pickedDate != null) {
//           String day = pickedDate.day.toString().padLeft(2, '0');
//           String month = pickedDate.month.toString().padLeft(2, '0');
//           String year = pickedDate.year.toString();
//           String formattedDate = "$day.$month.$year"; // Тепер буде 22.02.2026
//           controller.text = formattedDate;
//         }
//       },
//     );
//   }
//
//   static Widget getDatePickerField(
//     BuildContext context,
//     TextEditingController controller,
//     String labelText, {
//     DateTime? initialDate,
//   }) {
//     initialDate ??= DateTime(DateTime.now().year - 3, DateTime.now().month, DateTime.now().day);
//
//     return SizedBox(
//       width: kIsWeb ? 400 : double.infinity,
//       child: TextField(
//         controller: controller,
//         readOnly: true,
//         style: const TextStyle(fontFamily: 'Montserrat'),
//         decoration: getVigVamInputDecoration(labelText: labelText, prefixIcon: const Icon(Icons.calendar_month)),
//         onTap: () {
//           DateTime tempDate = DateTime.now();
//
//           showCupertinoModalPopup(
//             context: context,
//             builder: (context) => Container(
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.only(
//                   topLeft: Radius.circular(VigVamConstants.myBorderRadiusDouble),
//                   topRight: Radius.circular(VigVamConstants.myBorderRadiusDouble),
//                 ),
//                 color: VigVamColors.backgroundColor,
//               ),
//               height: 300,
//               child: Column(
//                 children: [
//                   Container(
//                     padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceAround,
//                       children: [
//                         Text(
//                           labelText,
//                           style: const TextStyle(
//                             fontWeight: FontWeight.normal,
//                             fontSize: 16,
//                             color: Colors.grey,
//                             decoration: TextDecoration.none,
//                           ),
//                         ),
//                         CupertinoButton(
//                           padding: EdgeInsets.zero,
//                           child: const Text('Готово', style: TextStyle(fontWeight: FontWeight.normal)),
//                           onPressed: () {
//                             String day = tempDate.day.toString().padLeft(2, '0');
//                             String month = tempDate.month.toString().padLeft(2, '0');
//                             String year = tempDate.year.toString();
//                             controller.text = "$day.$month.$year";
//                             Navigator.of(context).pop();
//                           },
//                         ),
//                       ],
//                     ),
//                   ),
//                   // Барабан вибору дати
//                   Expanded(
//                     child: CupertinoDatePicker(
//                       mode: CupertinoDatePickerMode.date,
//                       initialDateTime: initialDate,
//                       minimumYear: 1950,
//                       maximumDate: DateTime.now(),
//                       onDateTimeChanged: (DateTime newDate) {
//                         tempDate = newDate; // Оновлюємо тимчасову дату при скролі
//                       },
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
//
//   static Widget getDropdownGeneric<T>({
//     required String placeholder,
//     required Widget icon,
//     required T? startValue,
//     required List<SelectableGenericItem<T>> items,
//     required ValueChanged<T?> onChanged,
//     double fontSize = 16,
//   }) {
//     return DropdownButtonFormField<T>(
//       value: startValue,
//       isExpanded: true,
//       decoration: getVigVamInputDecoration(labelText: placeholder, prefixIcon: icon, fontSize: fontSize),
//       style: TextStyle(fontSize: fontSize, color: Colors.black),
//       selectedItemBuilder: (BuildContext context) {
//         return items.map<Widget>((item) {
//           return Text(
//             item.title,
//             overflow: TextOverflow.ellipsis,
//             maxLines: 1,
//             style: TextStyle(fontSize: fontSize),
//           );
//         }).toList();
//       },
//       items: items.map((item) {
//         return DropdownMenuItem<T>(
//           value: item.id,
//           child: Tooltip(
//             message: item.title,
//             triggerMode: TooltipTriggerMode.longPress,
//             waitDuration: const Duration(milliseconds: 1),
//             showDuration: const Duration(seconds: 3),
//             child: Text(
//               item.title,
//               overflow: TextOverflow.ellipsis,
//               maxLines: 2,
//               style: TextStyle(fontSize: fontSize),
//             ),
//           ),
//         );
//       }).toList(),
//       onChanged: onChanged,
//       borderRadius: VigVamConstants.myBorderRadius,
//       elevation: 8,
//       icon: const Icon(Icons.arrow_drop_down_circle_outlined),
//       dropdownColor: VigVamColors.backgroundColor,
//     );
//   }
// }
//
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
//     // Визначаємо тип клавіатури: пріоритет у переданого keyboardType,
//     // інакше перевіряємо чи це пароль.
//     final effectiveKeyboardType = widget.keyboardType ?? (widget.isPassword ? TextInputType.visiblePassword : TextInputType.text);
//
//     return SizedBox(
//       width: kIsWeb ? 400 : double.infinity,
//       child: TextField(
//         controller: widget.controller,
//         obscureText: _obscureText,
//         textInputAction: widget.textInputAction,
//         onTapOutside: (event) => FocusManager.instance.primaryFocus?.unfocus(),
//         keyboardType: effectiveKeyboardType,
//         // Використовуємо тут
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
