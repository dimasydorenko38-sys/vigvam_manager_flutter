import 'package:flutter/material.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_input_field.dart';

import '../configurations/constants.dart';

class ChildrenDynamicList extends StatefulWidget {
  final List<ChildControllers> controllers; // Передаємо посилання на список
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
    return Column(
      children: [
        // 1. Список карток дітей
        ...widget.controllers.asMap().entries.map((entry) {
          return _buildChildForm(entry.key, entry.value);
        }),

        // 2. Кнопка додавання
        if (widget.controllers.length < widget.maxChildren)
          TextButton.icon(
            onPressed: _addChild,
            icon: const Icon(Icons.add_circle_outline, color: Colors.orange),
            label: const Text("Додати ще одну дитину", style: TextStyle(color: Colors.orange)),
          ),
      ],
    );
  }

  Widget _buildChildForm(int index, ChildControllers controllers) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.teal.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Дитина №${index + 1}", style: const TextStyle(fontWeight: FontWeight.bold)),
              if (widget.controllers.length > 1)
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => _removeChild(index),
                ),
            ],
          ),
          const SizedBox(height: 10),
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