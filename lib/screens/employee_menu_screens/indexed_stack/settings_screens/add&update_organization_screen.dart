import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:developer';

import 'package:vigvam_manager/components_of_screens/buttons/button_as_login_vigvam.dart';
import 'package:vigvam_manager/components_of_screens/generic_option_picker.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_design/VigVamAppBar.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_input_field.dart';
import 'package:vigvam_manager/configurations/constants.dart';
import 'package:vigvam_manager/configurations/enum/status_enum.dart';
import 'package:vigvam_manager/configurations/field_metadata.dart';
import 'package:vigvam_manager/configurations/vigvam_dialogs.dart';
import 'package:vigvam_manager/dto/organization/organization_with_all_details_response_dto.dart';
import 'package:vigvam_manager/dto/organization/price_organization_response_dto.dart';
import 'package:vigvam_manager/dto/organization/service-type_response_dto.dart';
import 'package:vigvam_manager/dto/organization/setting_lessons_time_response_dto.dart';
import 'package:vigvam_manager/service/employee_service/access_provider.dart';
import 'package:vigvam_manager/service/employee_service/data_provider.dart';
import 'package:vigvam_manager/service/employee_service/mock_data.dart';
import 'package:vigvam_manager/service/employee_service/organization/organization_service.dart';
import 'package:vigvam_manager/service/employee_service/organization/service-type_api_service.dart';

class AddOrUpdateOrganizationScreen extends StatefulWidget {
  final int? initialOrgId;

  const AddOrUpdateOrganizationScreen({super.key, this.initialOrgId});

  @override
  State<AddOrUpdateOrganizationScreen> createState() => _AddOrUpdateOrganizationScreenState();
}

class _AddOrUpdateOrganizationScreenState extends State<AddOrUpdateOrganizationScreen> {
  final OrganizationService organizationService = OrganizationService();
  OrganizationWithAllDetailsResponseDto? initialData;
  List<String> lessonTypes = [];
  List<ServiceTypeResponseDto> _serviceTypes = [];
  final List<ServiceTypeResponseDto> _selectedServiceTypes = [];

  // Контролери основних полів
  late TextEditingController _nameController;
  late TextEditingController _cityController;
  late TextEditingController _addressController;

  // Динамічні контролери (Тип -> Набір контролерів)
  final Map<String, Map<String, TextEditingController>> _lessonSettings = {};

  // Динамічні контролери прайсів (Ключ: "serviceId_lessonType")
  final Map<String, Map<String, TextEditingController>> _priceControllers = {};
  final List<PriceOrganizationResponseDto> _priceList = [];

  @override
  void initState() {
    super.initState();
    // 1. Спочатку ініціалізуємо порожніми, щоб не було помилок при першому build
    _nameController = TextEditingController();
    _cityController = TextEditingController();
    _addressController = TextEditingController();
    _loadAllData();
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
    for (var innerMap in _priceControllers.values) {
      for (var controller in innerMap.values) {
        controller.dispose();
      }
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 🚀 ПІДКЛЮЧАЄМО ТЕМУ
    final theme = Theme.of(context);
    _serviceTypes = context.read<DataProvider>().activeServiceTypes;

    if (widget.initialOrgId != null && initialData == null) {
      return Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: theme.colorScheme.primary),
        ),
      );
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const VigVamAppBar(showBubble: false),
      body: SingleChildScrollView(
        padding: VigVamConstants.defaultPaddingScreen,
        child: Column(
          children: [
            const SizedBox(height: 120),
            _buildMainInfoCard(theme),
            const SizedBox(height: 18),
            _buildSettingsHeader(theme),
            ..._lessonSettings.entries.map((entry) => _buildLessonSettingCard(theme, entry.key, entry.value)),
            const SizedBox(height: 30),
             ...[
              const SizedBox(height: 50),
              Divider(color: theme.colorScheme.outline),
              _buildPriceHeader(theme),
            ],

              ..._selectedServiceTypes.asMap().entries.map((entry) {
                return _createServiceCardForPrice(theme, entry.key, entry.value);
              }),
            const SizedBox(height: 30),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  if (widget.initialOrgId != null)
                    VigVamInputField.genericSwitch(
                      context: context,
                      initialState: initialData!.status == Status.ENABLED,
                      onActivate: () async => await organizationService.enableOrganization(initialData!.id),
                      onDeactivate: () async => await organizationService.disableOrganization(initialData!.id),
                      onComplete: (success) {
                        if (success) setState(_loadAllData);
                      },
                    ),
                  const Spacer(),
                  ButtonSaveVigVam(
                    text: widget.initialOrgId == null ? "Створити організацію" : "Зберегти зміни",
                    icon: widget.initialOrgId == null ? Icons.cloud_upload_outlined : Icons.save_as_rounded,
                    onPressed: () => _onSavePressed(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }

  Future<void> _loadAllData() async {
    AccessProvider accessProvider = context.read<AccessProvider>();
    DataProvider dataProvider = context.read<DataProvider>();
    lessonTypes = await accessProvider.loadLessonTypes();

      await dataProvider.loadActiveServiceType();
      setState(() {});

    bool isLoadService = await dataProvider.loadActiveServiceType();
    if(!isLoadService){
      if(mounted)VigVamDialogs.showCustomSnackBar(context, "Помилка завантаження послуг (активних)");
    }

    if (widget.initialOrgId != null && mounted) {
      try {
        if (context.read<AccessProvider>().isDevProcess) {

          initialData = MockData().orgData;
        } else {
          initialData = await organizationService.getOrganizationWithDetailsById(widget.initialOrgId!);
          log("${initialData!.organizationName.toString()}, ${initialData!.status.name}");
        }
      } catch (e) {
        log("Помилка завантаження: $e");
      }
    }
    if (mounted) {
      setState(() {
        _fillControllersFromData();
      });
    }
  }

  void _fillControllersFromData() {
    _nameController.text = initialData?.organizationName ?? "";
    _cityController.text = initialData?.organizationCity ?? "";
    _addressController.text = initialData?.address ?? "";

    if (initialData?.settingLessonsTimesList != null) {
      initialData!.settingLessonsTimesList.forEach((type, dto) {
        _addLessonType(type, dto: dto);
      });
    }
  }

  void _addLessonType(String type, {SettingLessonsTimeResponseDto? dto}) {
    // Створюємо набір контролерів для нової картки
    _lessonSettings[type] = {
      "firstHour": TextEditingController(text: dto != null ? _formatTime(dto.firstHourOfWork) : ""),
      "lastHour": TextEditingController(text: dto != null ? _formatTime(dto.lastHourOfWork) : ""),
      "duration": TextEditingController(text: dto?.lessonDurationMinutes.toString() ?? ""),
      "break": TextEditingController(text: dto?.breakDurationMinutes.toString() ?? ""),
    };
  }

  String _formatTime(TimeOfDay? time) {
    if (time == null) return "";
    return "${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}";
  }

  Widget _buildMainInfoCard(ThemeData theme) {
    return Card(
      color: theme.colorScheme.surface,
      elevation: 16,
      shape: RoundedRectangleBorder(borderRadius: VigVamConstants.myBorderRadius),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            VigVamInputField(
              controller: _nameController,
              labelText: "Назва організації",
              prefixIcon: Icon(Icons.business, color: theme.colorScheme.primary),
            ),
            const SizedBox(height: 10),
            VigVamInputField(
              controller: _cityController,
              labelText: "Місто",
              prefixIcon: Icon(Icons.location_city, color: theme.colorScheme.primary),
            ),
            const SizedBox(height: 10),
            VigVamInputField(
              controller: _addressController,
              labelText: "Адреса",
              prefixIcon: Icon(Icons.map, color: theme.colorScheme.primary),
              keyboardType: TextInputType.streetAddress,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsHeader(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              "Додати графік уроків",
              style: theme.textTheme.titleMedium,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
              softWrap: false,
            ),
          ),
          const SizedBox(width: 10),
          IconButton.filled(
            onPressed: () => VigVamOptionPicker.showGeneric<String>(
              context: context,
              title: "Додати тип уроку",
              allItems: lessonTypes,
              alreadySelectedItems: _lessonSettings.keys.toList(),
              getTextLabelOfGenericType: (type) => FieldMetadata.lessonTypeTranslations[type] ?? type,
              onItemSelected: (selectedType) {
                setState(() {
                  _addLessonType(selectedType.toString());
                });
              },
            ),
            icon: const Icon(Icons.add),
            style: IconButton.styleFrom(
              // Використовуємо secondary для акцентної кнопки
              backgroundColor: theme.colorScheme.secondary,
              foregroundColor: theme.colorScheme.onSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLessonSettingCard(ThemeData theme, String type, Map<String, TextEditingController> controllers) {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withOpacity(0.05),
        borderRadius: VigVamConstants.myBorderRadius,
        border: Border.all(color: theme.colorScheme.primary.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                FieldMetadata.lessonTypeTranslations[type] ?? type,
              ),
              IconButton(
                onPressed: () => setState(() => _lessonSettings.remove(type)),
                icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
              ),
            ],
          ),
          Divider(),
          Row(
            children: [
              Expanded(
                child: VigVamInputField.getTimePickerField(
                  context: context,
                  controller: controllers["firstHour"]!,
                  labelText: "Початок",
                  prefixIcon: Icons.timer_outlined,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: VigVamInputField.getTimePickerField(
                  context: context,
                  controller: controllers["lastHour"]!,
                  labelText: "Кінець",
                  prefixIcon: Icons.timer_rounded,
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
                  // 🎨 Додаємо колір іконкам для гармонії з темою
                  prefixIcon: Icon(Icons.access_time_outlined, color: theme.colorScheme.primary),
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: VigVamInputField(
                  controller: controllers["break"]!,
                  labelText: "Перерва (хв)",
                  prefixIcon: Icon(Icons.coffee, color: theme.colorScheme.primary),
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  OrganizationWithAllDetailsResponseDto _collectData() {
    final Map<String, SettingLessonsTimeResponseDto> settingsMap = {};

    _lessonSettings.forEach((typeName, controllers) {
      // Парсимо дані з контролерів у відповідні типи для графіка
      final firstTime = _parseTimeOfDay(controllers["firstHour"]!.text);
      final lastTime = _parseTimeOfDay(controllers["lastHour"]!.text);
      final duration = int.tryParse(controllers["duration"]!.text) ?? 0;
      final breakTime = int.tryParse(controllers["break"]!.text) ?? 0;

      // Створюємо строго типізований об'єкт DTO для кожного типу заняття
      settingsMap[typeName] = SettingLessonsTimeResponseDto(
        lessonType: typeName,
        firstHourOfWork: firstTime,
        lastHourOfWork: lastTime,
        lessonDurationMinutes: duration,
        breakDurationMinutes: breakTime,
      );
    });

    // Прямо перед збереженням витягуємо текст із контролерів у DTO
    for (var priceItem in _priceList) {
      final String priceKey = "${priceItem.serviceTypeId}_${priceItem.lessonType}";
      final controllers = _priceControllers[priceKey];

      if (controllers != null) {
        final onePayText = controllers["valueOnePay"]!.text;
        final subPayText = controllers["valueSubscriptionPay"]!.text;

        // 1. Забираємо текст з обох контролерів
        final dateText = controllers["date"]!.text.trim();
        final timeText = controllers["time"]!.text.trim();

        priceItem.valueOnePay = onePayText.isEmpty ? null : int.tryParse(onePayText);
        priceItem.valueSubscriptionPay = subPayText.isEmpty ? null : int.tryParse(subPayText);

        // 2. Складаємо поле об'єкта activatedDate з даних двох контролерів
        if (dateText.isNotEmpty && timeText.isNotEmpty) {
          try {
            // Розбираємо дату (очікуємо формат DD.MM.YYYY, наприклад "19.05.2026")
            final dateParts = dateText.split('.');
            // Розбираємо час (очікуємо формат HH:mm, наприклад "16:30")
            final timeParts = timeText.split(':');

            if (dateParts.length == 3 && timeParts.length >= 2) {
              final int day = int.parse(dateParts[0]);
              final int month = int.parse(dateParts[1]);
              final int year = int.parse(dateParts[2]);

              final int hour = int.parse(timeParts[0]);
              final int minute = int.parse(timeParts[1]);

              // Записуємо зібраний DateTime в об'єкт
              priceItem.activatedDate = DateTime(year, month, day, hour, minute);
            }
          } catch (e) {
            log("Помилка складання DateTime з двох контролерів: $e");
          }
        }
      }
    }

    return OrganizationWithAllDetailsResponseDto(
      id: widget.initialOrgId ?? 0,
      organizationName: _nameController.text,
      organizationCity: _cityController.text,
      address: _addressController.text.isNotEmpty ? _addressController.text : null,
      settingLessonsTimesList: settingsMap,
      priceList: _priceList,
      status: initialData?.status ?? Status.ENABLED,
    );
  }

  // Допоміжний метод для парсингу часу
  TimeOfDay _parseTimeOfDay(String value) {
    try {
      final parts = value.split(':');
      if (parts.length < 2) return const TimeOfDay(hour: 0, minute: 0);
      return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
    } catch (e) {
      return const TimeOfDay(hour: 0, minute: 0);
    }
  }

  Future<void> _onSavePressed() async {
    if (_nameController.text.isEmpty) {
      VigVamDialogs.showCustomSnackBar(context, "Назва не може бути порожньою");
      return;
    }

    final OrganizationWithAllDetailsResponseDto currentOrg = _collectData();
    try {
      bool success;
      if (widget.initialOrgId != null) {
        log("Оновлюємо існуючу організацію ID ${widget.initialOrgId}: $currentOrg");
        success = await organizationService.updateOrganization(widget.initialOrgId!, currentOrg);
      } else {
        log("Створюю організацію ${currentOrg.toMap()}");
        success = await organizationService.createOrganization(currentOrg);
      }
      if (success && mounted) {
        VigVamDialogs.showCustomSnackBar(context, "Дані успішно збережено!");
        Navigator.pop(context, true);
      }
    } catch (e) {
      log("Помилка при збереженні: $e");
    }
  }

  Widget _buildPriceHeader(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Row(
        children: [
          Expanded(
            child: Text(
              "Додати прайс",
              style: theme.textTheme.titleMedium,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
          const SizedBox(width: 16),
          IconButton.filled(
            onPressed: () => VigVamOptionPicker.showGeneric<ServiceTypeResponseDto>(
              context: context,
              title: "Обрати сервіс",
              allItems: _serviceTypes,
              alreadySelectedItems: _selectedServiceTypes,
              getTextLabelOfGenericType: (s) => s.displayName,
              onItemSelected: (service) {
                setState(() {
                  if (!_selectedServiceTypes.contains(service)) {
                    _selectedServiceTypes.add(service);
                  }
                });
              },
            ),
            icon: const Icon(Icons.add),
            style: IconButton.styleFrom(
              backgroundColor: theme.colorScheme.secondary,
              foregroundColor: theme.colorScheme.onSecondary, // Забезпечує контраст іконки
            ),
          ),
        ],
      ),
    );
  }

  Widget _createServiceCardForPrice(ThemeData theme, int index, ServiceTypeResponseDto currentServiceType) {
    final subPrices = _priceList.where((price) => price.serviceTypeId == currentServiceType.id).toList();

    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withOpacity(0.05),
        borderRadius: VigVamConstants.myBorderRadius,
        border: Border.all(color: theme.colorScheme.primary.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: Text(currentServiceType.displayName, overflow: TextOverflow.ellipsis, maxLines: 1)),
              const Spacer(),
              ButtonSaveVigVam(
                icon: Icons.add_rounded,
                text: "тип уроку",
                onPressed: () => VigVamOptionPicker.showGeneric<String>(
                  context: context,
                  title: "Обрати сервіс",
                  allItems: lessonTypes,
                  alreadySelectedItems: _priceList
                      .where((price) => price.serviceTypeId == currentServiceType.id)
                      .map((price) => price.lessonType)
                      .toList(),
                  getTextLabelOfGenericType: (type) => FieldMetadata.lessonTypeTranslations[type] ?? type,
                  onItemSelected: (lessonType) {
                    final now = DateTime.now();
                    _priceList.add(
                      PriceOrganizationResponseDto(
                        id: 0,
                        activatedDate: DateTime(now.year, now.month, now.day+1, 0, 0),
                        serviceTypeId: currentServiceType.id,
                        lessonType: lessonType,
                        valueOnePay: null,
                        valueSubscriptionPay: null,
                        organizationId: 2
                      ),
                    );
                    setState(() {});
                  },
                ),
              ),
              const SizedBox(width: 10),
              IconButton(
                onPressed: () {
                  setState(() {
                    _priceList.where((priceItem) => priceItem.serviceTypeId == currentServiceType.id).forEach((priceItem) {
                      final String priceKey = "${priceItem.serviceTypeId}_${priceItem.lessonType}";
                      final removed = _priceControllers.remove(priceKey);
                      removed?.values.forEach((c) => c.dispose());
                    });

                    _selectedServiceTypes.removeWhere((service) => service.id == currentServiceType.id);
                    _priceList.removeWhere((priceItem) => priceItem.serviceTypeId == currentServiceType.id);
                  });
                },
                icon: const Icon(Icons.delete_sweep_outlined, color: Colors.red),
              ),
            ],
          ),
          ...subPrices.asMap().entries.map((entry) {
            final int subIndex = entry.key;
            final priceItem = entry.value;
            return _buildPriceCard(subIndex, priceItem);
          }),
        ],
      ),
    );
  }

  Widget _buildPriceCard(int index, PriceOrganizationResponseDto priceItem) {
    final String priceKey = "${priceItem.serviceTypeId}_${priceItem.lessonType}";

    final controllers = _priceControllers.putIfAbsent(priceKey, () {
      String initialDateText = "";
      String initialTimeText = "";

      final d = priceItem.activatedDate;
      initialDateText = "${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}";
      initialTimeText = "${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}";

      return {
        "date": TextEditingController(text: initialDateText),
        "time": TextEditingController(text: initialTimeText),
        "valueOnePay": TextEditingController(text: priceItem.valueOnePay != null ? priceItem.valueOnePay.toString() : ""),
        "valueSubscriptionPay": TextEditingController(
          text: priceItem.valueSubscriptionPay != null ? priceItem.valueSubscriptionPay.toString() : "",
        ),
      };
    });

    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: VigVamColors.primaryThemeColor.withOpacity(0.05),
        borderRadius: VigVamConstants.myBorderRadius,
        border: Border.all(color: VigVamColors.primaryThemeColor.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  FieldMetadata.lessonTypeTranslations[priceItem.lessonType] ?? priceItem.lessonType,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                onPressed: () {
                  setState(() {
                    final removedControllers = _priceControllers.remove(priceKey);
                    removedControllers?.values.forEach((c) => c.dispose());

                    _priceList.remove(priceItem);
                  });
                },
                icon: const Icon(Icons.delete_outline, color: Colors.red),
              ),
            ],
          ),
          const Divider(),
          Row(
            children: [
              Expanded(
                child: VigVamInputField.getDatePickerField(
                  context,
                  controllers["date"]!,
                  "Дата активації",
                  initialDate: DateTime.now()
                ),
              ),
              SizedBox(width: 15),
              Expanded(
                child: VigVamInputField.getTimePickerField(
                  context: context,
                  controller: controllers["time"]!,
                  labelText: "Час активації",
                  initialTimer: Duration(hours: 00, minutes: 00),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: VigVamInputField(
                  controller: controllers["valueOnePay"]!,
                  labelText: "Разово",
                  prefixIcon: const Icon(Icons.payment),
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: VigVamInputField(
                  controller: controllers["valueSubscriptionPay"]!,
                  labelText: "Абонемент",
                  prefixIcon: const Icon(Icons.payments_outlined),
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
