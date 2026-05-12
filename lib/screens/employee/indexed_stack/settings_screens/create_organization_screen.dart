import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/components_of_screens/buttons/button_as_login_vigvam.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_design/VigVamAppBar.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_input_field.dart';
import 'package:vigvam_manager/configurations/constants.dart';
import 'package:vigvam_manager/configurations/vigvam_dialogs.dart';
import 'package:vigvam_manager/dto/organization/organization_with_all_details_response_dto.dart';
import 'package:vigvam_manager/dto/organization/setting_lessons_time_response_dto.dart';
import 'dart:developer';

import 'package:vigvam_manager/service/employee_service/access_provider.dart';

class CreateOrganizationScreen extends StatefulWidget {
  final int? initialOrgId;

  const CreateOrganizationScreen({super.key, this.initialOrgId});

  @override
  State<CreateOrganizationScreen> createState() => _CreateOrganizationScreenState();
}

class _CreateOrganizationScreenState extends State<CreateOrganizationScreen> {
  OrganizationWithAllDetailsResponseDto? initialData = null;
  List<String> _allAvailableTypes = [];

  void _getCurrentOrg(int? initialOrgId) {
    if (context.read<AccessProvider>().isDevProcess) {
      initialData = context.read<AccessProvider>().orgData;
    } else {
      // initialData = OrganizationService().getOrganizationWithSettingsById(id);
    }
  }

  void _getAllAvailableTypes() {
    if (context.read<AccessProvider>().isDevProcess) {
      _allAvailableTypes = context.read<AccessProvider>().allAvailableTypes;
    } else {
      // create method FUTURE;
    }
  }

  late TextEditingController _nameController;
  late TextEditingController _cityController;
  late TextEditingController _addressController;

  // Контролери для вкладених налаштувань (Тип -> Набір контролерів)
  final Map<String, Map<String, TextEditingController>> _lessonSettings = {};

  @override
  void initState() {
    super.initState();
    if (widget.initialOrgId != null) {
      _getCurrentOrg(widget.initialOrgId);
    }
    ;
    _getAllAvailableTypes();
    _initializeFields();
  }

  void _initializeFields() {
    _nameController = TextEditingController(text: initialData?.organizationName ?? "");
    _cityController = TextEditingController(text: initialData?.organizationCity ?? "");
    _addressController = TextEditingController(text: initialData?.address ?? "");

    if (initialData?.settingLessons != null && initialData!.settingLessons.isNotEmpty) {
      initialData!.settingLessons.forEach((type, dto) {
        _addLessonType(type, dto: dto);
      });
    } else {
      _allAvailableTypes.map((type) => _addLessonType(type));
    }
  }

  void _addLessonType(String type, {SettingLessonsTimeResponseDto? dto}) {
    setState(() {
      _lessonSettings[type] = {
        "firstHour": TextEditingController(text: dto != null ? _formatTime(dto.firstHourOfWork) : ""),
        "lastHour": TextEditingController(text: dto != null ? _formatTime(dto.lastHourOfWork) : ""),
        "duration": TextEditingController(text: dto?.lessonDurationMinutes?.toString() ?? ""),
        "break": TextEditingController(text: dto?.breakDurationMinutes?.toString() ?? ""),
      };
    });
  }

  void _showAddTypeBottomSheet() {
    final remainingTypes = _allAvailableTypes.where((type) => !_lessonSettings.containsKey(type)).toList();

    if (remainingTypes.isEmpty) {
      VigVamDialogs.showCustomSnackBar(context, "Усі типи занять вже додані");
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent, // Важливо для закруглених кутів
      builder: (context) {
        return Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            // Фіксуємо ширину: на весь екран, але не більше 600px
            width: MediaQuery.of(context).size.width > 600 ? 600 : MediaQuery.of(context).size.width,
            constraints: const BoxConstraints(
              maxHeight: 600, // Обмеження по висоті, як ти просив
            ),
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A1A).withOpacity(0.65),
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30)),
              border: Border.all(color: Colors.white.withOpacity(0.1)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Хендл для свайпу
                const SizedBox(height: 12),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.3), borderRadius: BorderRadius.circular(2)),
                ),
                const SizedBox(height: 20),

                const Text("Додати тип заняття", style: TextStyle(fontSize: 18, color: Colors.white)),

                const SizedBox(height: 25),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: remainingTypes
                        .map(
                          (type) => ActionChip(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            label: Text(type, style: const TextStyle(color: Colors.black)),
                            backgroundColor: VigVamColors.primaryThemeColor.withOpacity(0.3),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                              side: BorderSide(color: VigVamColors.primaryThemeColor.withOpacity(0.5)),
                            ),
                            onPressed: () {
                              _addLessonType(type);
                              Navigator.pop(context);
                            },
                          ),
                        )
                        .toList(),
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

  String _formatTime(TimeOfDay? time) {
    if (time == null) return "";
    final hours = time.hour.toString().padLeft(2, '0');
    final minutes = time.minute.toString().padLeft(2, '0');
    return "$hours:$minutes";
  }

  @override
  void dispose() {
    _nameController.dispose();
    _cityController.dispose();
    _addressController.dispose();
    for (var innerMap in _lessonSettings.values) {
      for (var controller in innerMap.values) {
        controller.dispose();
      }
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: VigVamAppBar(),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: VigVamConstants.defaultPaddingScreen,
            child: Column(
              children: [
                const SizedBox(height: 120),
                _buildMainInfoCard(),
                const SizedBox(height: 18),

                Padding(
                  padding: const EdgeInsetsGeometry.only(left: 15, right: 15),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          "Налаштування занять",
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: VigVamColors.primaryThemeColor),
                        ),
                      ),
                      const SizedBox(width: 4), // Додай невеликий відступ, щоб текст не лип до кнопки
                      IconButton.filled(
                        onPressed: _showAddTypeBottomSheet,
                        icon: const Icon(Icons.add),
                        style: IconButton.styleFrom(backgroundColor: VigVamColors.accentColorOrange),
                      ),
                    ],
                  ),
                ),

                ..._lessonSettings.entries.map((entry) => _buildLessonSettingCard(entry.key, entry.value)),

                const SizedBox(height: 30),

                ButtonSaveVigVam(
                  text: initialData == null ? "Створити організацію" : "Зберегти зміни",
                  icon: initialData == null ? Icons.cloud_upload_outlined : Icons.save_as_rounded,
                  onPressed: _collectAndSaveData,
                ),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainInfoCard() {
    return Card(
      color: VigVamColors.backgroundColor,
      elevation: 16,
      shape: RoundedRectangleBorder(borderRadius: VigVamConstants.myBorderRadius),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            VigVamInputField(controller: _nameController, labelText: "Назва організації", prefixIcon: const Icon(Icons.business)),
            const SizedBox(height: 10),
            VigVamInputField(controller: _cityController, labelText: "Місто", prefixIcon: const Icon(Icons.location_city)),
            const SizedBox(height: 10),
            VigVamInputField(controller: _addressController, labelText: "Адреса", prefixIcon: const Icon(Icons.map)),
          ],
        ),
      ),
    );
  }

  Widget _buildLessonSettingCard(String type, Map<String, TextEditingController> controllers) {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: VigVamColors.primaryThemeColor.withOpacity(0.05),
        borderRadius: VigVamConstants.myBorderRadius,
        border: Border.all(color: VigVamColors.primaryThemeColor.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Тип занять: $type",
                style: const TextStyle(fontWeight: FontWeight.bold, color: VigVamColors.primaryThemeColor),
              ),
              IconButton(
                onPressed: () {
                  setState(() {
                    _lessonSettings.remove(type);
                  });
                },
                icon: const Icon(Icons.delete_outline, color: Colors.red),
              ),
            ],
          ),
          const Divider(height: 8),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: VigVamInputField(
                  controller: controllers["firstHour"]!,
                  labelText: "Початок",
                  prefixIcon: const Icon(Icons.access_time),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: VigVamInputField(
                  controller: controllers["lastHour"]!,
                  labelText: "Кінець",
                  prefixIcon: const Icon(Icons.access_time_filled),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: VigVamInputField(
                  controller: controllers["duration"]!,
                  labelText: "Урок (хв)",
                  prefixIcon: const Icon(Icons.timer),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: VigVamInputField(
                  controller: controllers["break"]!,
                  labelText: "Перерва (хв)",
                  prefixIcon: const Icon(Icons.coffee),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _collectAndSaveData() {
    try {
      final finalOrgData = OrganizationWithAllDetailsResponseDto(
        id: initialData?.id ?? 0,
        organizationName: _nameController.text,
        organizationCity: _cityController.text,
        address: _addressController.text,
        settingLessons: _lessonSettings.map((type, ctrls) {
          return MapEntry(
            type,
            SettingLessonsTimeResponseDto(
              lessonType: type,
              firstHourOfWork: _parseTime(ctrls["firstHour"]!.text),
              lastHourOfWork: _parseTime(ctrls["lastHour"]!.text),
              lessonDurationMinutes: int.tryParse(ctrls["duration"]!.text) ?? 0,
              breakDurationMinutes: int.tryParse(ctrls["break"]!.text) ?? 0,
            ),
          );
        }),
        price: initialData?.price ?? [],
      );

      log("Об'єкт сформовано: ${finalOrgData.organizationName} (ID: ${finalOrgData.id})");
      // Тут логіка відправки на сервер
    } catch (e) {
      log("Помилка при зборі даних: $e");
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Перевірте формат часу (напр. 09:00)")));
    }
  }

  TimeOfDay _parseTime(String value) {
    if (value.isEmpty) return const TimeOfDay(hour: 0, minute: 0);
    final parts = value.split(":");
    return TimeOfDay(hour: int.parse(parts[0].trim()), minute: int.parse(parts[1].trim()));
  }
}
