import 'package:flutter/material.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_input_field.dart';
import '../configurations/constants.dart';

class ChildrenDynamicList extends StatefulWidget {
  final List<ChildControllers> controllers;
  final int maxChildren;

  const ChildrenDynamicList({
    super.key,
    required this.controllers,
    this.maxChildren = 3,
  });

  @override
  State<ChildrenDynamicList> createState() => _ChildrenDynamicListState();
}

class _ChildrenDynamicListState extends State<ChildrenDynamicList> {

  void _addChild() {
    if (widget.controllers.length < widget.maxChildren) {
      setState(() {
        widget.controllers.add(ChildControllers());
      });
    }
  }

  void _removeChild(int index) {
    if (widget.controllers.length > 1) {
      setState(() {
        widget.controllers[index].dispose();
        widget.controllers.removeAt(index);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        // 1. Список карток дітей
        ...widget.controllers.asMap().entries.map((entry) {
          return _buildChildForm(entry.key, entry.value, theme);
        }),

        // 2. Кнопка додавання (Помаранчевий акцент тепер береться професійно з secondary)
        if (widget.controllers.length < widget.maxChildren)
          TextButton.icon(
            onPressed: _addChild,
            icon: Icon(Icons.add_circle_outline, color: theme.colorScheme.secondary),
            label: Text(
              "Додати ще одну дитину",
              style: TextStyle(
                color: theme.colorScheme.secondary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildChildForm(int index, ChildControllers controllers, ThemeData theme) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16), // Стандартизований відступ Material 3
      decoration: BoxDecoration(
        // 🚀 Робимо картку повністю матовою білою (surface), щоб крізь неї не просвічувався контент
        color: theme.colorScheme.surface.withOpacity(0.7),
        borderRadius: BorderRadius.circular(20),
        // Замість різких рамок — дуже м'яка тінь у тон primary, яка підкреслює об'єм
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withOpacity(0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
        // Тонкий делікатний бордюр, що реагує на тему організації
        border: Border.all(color: theme.colorScheme.primary.withOpacity(0.15), width: 1),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Дитина №${index + 1}",
                style: theme.textTheme.titleMedium
              ),
              if (widget.controllers.length > 1)
                IconButton(
                  // Іконка видалення зв'язана із системним кольором помилки теми
                  icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
                  onPressed: () => _removeChild(index),
                ),
            ],
          ),
          const SizedBox(height: 14),
          VigVamInputField(controller: controllers.name, labelText: "Ім'я дитини", prefixIcon: const Icon(Icons.child_care)),
          const SizedBox(height: 10),
          VigVamInputField(controller: controllers.secondName, labelText: "По батькові", prefixIcon: const Icon(Icons.person_outline)),
          const SizedBox(height: 10),
          VigVamInputField(controller: controllers.lastName, labelText: "Прізвище дитини", prefixIcon: const Icon(Icons.family_restroom)),
          const SizedBox(height: 10),

          // Твій DatePicker
          SizedBox(
            width: double.infinity,
            child: VigVamInputField.getDatePickerField(context, controllers.birthday, "Дата народження"),
          ),

          const SizedBox(height: 10),
          VigVamInputField(controller: controllers.interests, labelText: "Інтереси", prefixIcon: const Icon(Icons.star_border)),
          const SizedBox(height: 10),
          VigVamInputField(controller: controllers.request, labelText: "Запит на навчання", prefixIcon: const Icon(Icons.question_answer_outlined)),
        ],
      ),
    );
  }
}

class ChildControllers {
  final TextEditingController name = TextEditingController();
  final TextEditingController lastName = TextEditingController();
  final TextEditingController secondName = TextEditingController();
  final TextEditingController birthday = TextEditingController();
  final TextEditingController interests = TextEditingController();
  final TextEditingController request = TextEditingController();

  void dispose() {
    name.dispose();
    lastName.dispose();
    secondName.dispose();
    birthday.dispose();
    interests.dispose();
    request.dispose();
  }
}