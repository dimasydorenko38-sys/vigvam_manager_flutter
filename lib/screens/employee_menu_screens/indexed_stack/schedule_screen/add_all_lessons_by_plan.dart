import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/components_of_screens/buttons/button_as_login_vigvam.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_input_field.dart';
import 'package:vigvam_manager/configurations/field_metadata.dart';
import 'package:vigvam_manager/configurations/vigvam_dialogs.dart';
import 'package:vigvam_manager/dto/lessons/planning_lesson_response_dto.dart';
import 'package:vigvam_manager/service/employee_service/access_provider.dart';
import 'package:vigvam_manager/service/employee_service/data_provider.dart';
import 'package:vigvam_manager/service/employee_service/lessons_services/lessons_service.dart';

class AddAllLessonsByPlan extends StatefulWidget {
  final Map<String, Map<DateTime, Map<int, Map<TimeOfDay, List<PlanningLessonResponseDto>>>>> groupedPlanningLessons;

  const AddAllLessonsByPlan(this.groupedPlanningLessons, {super.key});

  @override
  State<AddAllLessonsByPlan> createState() => _AddAllLessonsByPlanState();
}

class _AddAllLessonsByPlanState extends State<AddAllLessonsByPlan> {
  late TextEditingController controller;
  DateTime selectedDate = DateTime.now().add(const Duration(days: 1));
  final Map<int, bool> _selectedPlans = {};

  bool _sortAscending = true;
  int? _sortColumnIndex;

  @override
  void initState() {
    super.initState();
    controller = TextEditingController(text: FieldMetadata.formatDate(selectedDate, viewTime: false, viewDayOfWeek: true));
    _loadData();
    controller.addListener(_handleDateChange);
  }

  Future<void> _loadData() async {
    AccessProvider accessProvider = context.read<AccessProvider>();
    await context.read<DataProvider>().loadEmployeeNamesByOrg(accessProvider.selectedOrgId);
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    controller.removeListener(_handleDateChange);
    controller.dispose();
    super.dispose();
  }

  void _handleDateChange() {
    if (controller.text.isNotEmpty && controller.text.contains('.')) {
      final newDate = FieldMetadata.parseDate(controller.text);
      if (newDate != selectedDate && newDate != null) {
        setState(() {
          selectedDate = newDate;
          controller.text = FieldMetadata.formatDate(selectedDate, viewTime: false, viewDayOfWeek: true);
        });
      }
    }
  }

  List<int> _getSelectedPlanIds() {
    return _currentPlans.where((plan) => _selectedPlans[plan.id] == true).map((plan) => plan.id).toList();
  }

  List<PlanningLessonResponseDto> get _currentPlans {
    List<PlanningLessonResponseDto> resultList = [];
    widget.groupedPlanningLessons.forEach((lessonType, dateMap) {
      dateMap.forEach((date, employeeMap) {
        if (date.year == selectedDate.year && date.month == selectedDate.month && date.day == selectedDate.day) {
          employeeMap.forEach((employeeId, timeMap) {
            timeMap.forEach((timeOfDay, lessonsList) {
              resultList.addAll(lessonsList);
            });
          });
        }
      });
    });
    return resultList;
  }

  bool _isAllSelected(List<PlanningLessonResponseDto> planList) {
    if (planList.isEmpty) return false;
    // Перевіряємо чи всі елементи мають статус true (якщо список порожній або є хоч один false — поверне false)
    return planList.every((plan) => _selectedPlans[plan.id] ?? false);
  }

  void _toggleSelectAll(List<PlanningLessonResponseDto> planList, bool select) {
    setState(() {
      for (var plan in planList) {
        _selectedPlans[plan.id] = select;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    AccessProvider accessProvider = context.read<AccessProvider>();
    final planList = _currentPlans;
    for (var plan in planList) {
      _selectedPlans.putIfAbsent(plan.id, () => false);
    }

    bool allSelected = _isAllSelected(planList);

    return Column(
      spacing: 20,
      mainAxisSize: MainAxisSize.min,
      children: [
        VigVamInputField.getDatePickerField(context, controller, "Дата", initialDate: selectedDate),
        Row(
          spacing: 4,
          children: [
            Expanded(child: Text("Буде додано усі, або тільки обрані", maxLines: 3,)),
            ButtonSaveVigVam(
              onPressed: () async {
                bool success = await LessonsService().createLessonsByPlanDay(
                  context,
                  selectedDate,
                  _getSelectedPlanIds(),
                  accessProvider.selectedOrgId,
                );

                if (success) {
                  if (mounted) VigVamDialogs.showCustomSnackBar(context, "Уроки переведено в Факт");
                  Navigator.pop(context, true);
                } else {
                  if (mounted) VigVamDialogs.showCustomSnackBar(context, "Помилка", isError: true);
                }
              },
            ),
          ],
        ),
        const SizedBox(height: 20),
        _buildTable(allSelected, planList, context),
      ],
    );
  }

  SingleChildScrollView _buildTable(bool allSelected, List<PlanningLessonResponseDto> planList, BuildContext context) {
    DataProvider dataProvider = context.read<DataProvider>();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 900),
        child: DataTable(
          sortAscending: _sortAscending,
          sortColumnIndex: _sortColumnIndex,
          columns: [
            DataColumn(
              label: Row(
                children: [
                  Checkbox(
                    value: allSelected,
                    onChanged: (val) {
                      _toggleSelectAll(planList, val ?? false);
                    },
                  ),
                  const Text("Усі"),
                ],
              ),
            ),
            DataColumn(
              label: const Text("Дитина"),
              onSort: (index, ascending) {
                setState(() {
                  _sortColumnIndex = index;
                  _sortAscending = ascending;
                  planList.sort(
                    (a, b) => ascending ? (a.childId ?? 0).compareTo(b.childId ?? 0) : (b.childId ?? 0).compareTo(a.childId ?? 0),
                  );
                });
              },
            ),
            DataColumn(
              label: const Text("Спеціаліст"),
              onSort: (index, ascending) {
                setState(() {
                  _sortColumnIndex = index;
                  _sortAscending = ascending;
                  planList.sort(
                    (a, b) => ascending ? a.employeeId.compareTo(b.employeeId) : b.employeeId.compareTo(a.employeeId),
                  );
                });
              },
            ),
            DataColumn(
              label: const Text("Послуга"),
              onSort: (index, ascending) {
                setState(() {
                  _sortColumnIndex = index;
                  _sortAscending = ascending;
                  planList.sort(
                    (a, b) => ascending ? a.serviceTypeId.compareTo(b.serviceTypeId) : b.serviceTypeId.compareTo(a.serviceTypeId),
                  );
                });
              },
            ),
            DataColumn(
              label: const Text("Тип уроку"),
              onSort: (index, ascending) {
                setState(() {
                  _sortColumnIndex = index;
                  _sortAscending = ascending;
                  planList.sort(
                    (a, b) => ascending ? a.lessonType.compareTo(b.lessonType) : b.lessonType.compareTo(a.lessonType),
                  );
                });
              },
            ),
            DataColumn(
              label: const Text("Час"),
              onSort: (index, ascending) {
                setState(() {
                  _sortColumnIndex = index;
                  _sortAscending = ascending;
                  planList.sort((a, b) {
                    final timeA = (a.lessonTime?.hour ?? 0) * 60 + (a.lessonTime?.minute ?? 0);
                    final timeB = (b.lessonTime?.hour ?? 0) * 60 + (b.lessonTime?.minute ?? 0);
                    return ascending ? timeA.compareTo(timeB) : timeB.compareTo(timeA);
                  });
                });
              },
            ),
            DataColumn(
              label: const Text("Кінець"),
              onSort: (index, ascending) {
                setState(() {
                  _sortColumnIndex = index;
                  _sortAscending = ascending;
                  planList.sort((a, b) {
                    final timeA = (a.lessonEndTime?.hour ?? 0) * 60 + (a.lessonEndTime?.minute ?? 0);
                    final timeB = (b.lessonEndTime?.hour ?? 0) * 60 + (b.lessonEndTime?.minute ?? 0);
                    return ascending ? timeA.compareTo(timeB) : timeB.compareTo(timeA);
                  });
                });
              },
            ),
            DataColumn(
              label: const Text("День тижня"),
              onSort: (index, ascending) {
                setState(() {
                  _sortColumnIndex = index;
                  _sortAscending = ascending;
                  planList.sort(
                    (a, b) => ascending
                        ? a.lessonDayOfWeek.index.compareTo(b.lessonDayOfWeek.index)
                        : b.lessonDayOfWeek.index.compareTo(a.lessonDayOfWeek.index),
                  );
                });
              },
            ),
            DataColumn(
              label: const Text("Коментар"),
              onSort: (index, ascending) {
                setState(() {
                  _sortColumnIndex = index;
                  _sortAscending = ascending;
                  planList.sort((a, b) => ascending ? a.comments.compareTo(b.comments) : b.comments.compareTo(a.comments));
                });
              },
            ),
          ],
          rows: planList.isEmpty
              ? [
                  DataRow(
                    cells: [
                      const DataCell(Text("Буде додано усі можливі уроки")),
                      for (int i = 0; i < 8; i++) const DataCell(SizedBox()),
                    ],
                  ),
                ]
              : planList.map((plan) {
                  // ЗА ЗАМОВЧУВАННЯМ ПЕРЕВІРЯЄМО НА false
                  final isSelected = _selectedPlans[plan.id] ?? false;
                  return DataRow(
                    selected: isSelected,
                    cells: [
                      DataCell(
                        Checkbox(
                          value: isSelected,
                          onChanged: (val) {
                            setState(() {
                              _selectedPlans[plan.id] = val ?? false;
                            });
                          },
                        ),
                      ),
                      DataCell(Text(dataProvider.getChildName(plan.childId))),
                      DataCell(Text(dataProvider.getEmployeeNameById(plan.employeeId))),
                      DataCell(Text(dataProvider.getServiceType(plan.serviceTypeId)?.displayName ?? "-")),
                      DataCell(Text(FieldMetadata.translateLessonType(plan.lessonType))),
                      DataCell(Text(plan.lessonTime?.format(context) ?? "-")),
                      DataCell(Text(plan.lessonEndTime?.format(context) ?? "-")),
                      DataCell(Text(plan.lessonDayOfWeek.name)),
                      DataCell(Text(plan.comments.isNotEmpty ? plan.comments : "-")),
                    ],
                  );
                }).toList(),
        ),
      ),
    );
  }
}
