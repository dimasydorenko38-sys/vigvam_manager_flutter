import 'package:flutter/material.dart';
import 'package:vigvam_manager/configurations/vigvam_dialogs.dart';

class VigVamOptionPicker {
  /// Універсальний метод для вибору будь-якого типу даних [T]
  static void showGeneric<T>({
    required BuildContext context,
    required String title,                         // Додали кастомний заголовок шторки
    required List<T> allItems,                     // Повний список елементів типу T
    required List<T> alreadySelectedItems,         // Уже вибрані елементи типу T
    required String Function(T item) getTextLabelOfGenericType, // Функція, яка повертає рядок для тексту на Chip
    required ValueChanged<T> onItemSelected,       // Колбек повертає вибраний об'єкт типу T
  }) {
    // Фільтруємо залишок. Працює як для примітивів, так і для об'єктів (якщо перевизначено == або id)
    final remainingItems = allItems.where((item) => !alreadySelectedItems.contains(item)).toList();

    if (remainingItems.isEmpty) {
      VigVamDialogs.showCustomSnackBar(context, "Усі варіанти вже додані");
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final theme = Theme.of(context);

        return Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            width: MediaQuery.of(context).size.width > 600 ? 600 : MediaQuery.of(context).size.width,
            constraints: const BoxConstraints(maxHeight: 400),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1A).withOpacity(0.9),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 20),
                Text(title, style: theme.textTheme.labelMedium),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: remainingItems.map((item) {
                      return ActionChip(
                        label: Text(getTextLabelOfGenericType(item), style: theme.textTheme.bodyMedium,),
                        onPressed: () {
                          onItemSelected(item);
                          Navigator.pop(context);
                        },
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        );
      },
    );
  }
}