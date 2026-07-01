import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/configurations/field_metadata.dart';
import 'package:vigvam_manager/configurations/vigvam_dialogs.dart';
import 'package:vigvam_manager/dto/organization/organization_with_all_details_response_dto.dart';
import 'package:vigvam_manager/dto/organization/price_organization_response_dto.dart';
import 'package:vigvam_manager/dto/organization/service-type_response_dto.dart';
import 'package:vigvam_manager/dto/organization/setting_lessons_time_response_dto.dart';
import 'package:vigvam_manager/screens/employee_menu_screens/main_employee_screen.dart';
import 'package:vigvam_manager/service/employee_service/access_provider.dart';
import 'package:vigvam_manager/configurations/constants.dart';
import 'package:vigvam_manager/service/employee_service/data_provider.dart';
import 'package:vigvam_manager/service/employee_service/mock_data.dart';
import 'package:vigvam_manager/service/employee_service/organization/organization_service.dart';

class OrganizationsScreen extends StatefulWidget {
  const OrganizationsScreen({super.key});

  @override
  State<OrganizationsScreen> createState() => _OrganizationsScreenState();
}

class _OrganizationsScreenState extends State<OrganizationsScreen> {
  OrganizationWithAllDetailsResponseDto? dto;
  bool _isLoading = true;

  void _loadData(int? organizationId) async {
    log("DidChange is run: $organizationId");
    organizationId ??= 1; //TODO

    final accessProvider = context.read<AccessProvider>();
    final DataProvider dataProvider = context.read<DataProvider>();

    try {
      if(!await dataProvider.loadActiveServiceType()){
       if(mounted)VigVamDialogs.showCustomSnackBar(context, "Помилка завантаження послуг", isError: true);
      }
      if (accessProvider.isDevProcess) {
        dto = MockData().orgData;
      } else {
        dto = await OrganizationService().getOrganizationWithDetailsById(organizationId);
      }
    } catch (e) {
      log("Error loading details: $e");
    }
    finally {
      if (mounted) {
        setState(() => _isLoading = false); // Завершили
      }
    }
  }


  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final AccessProvider accessProvider = context.watch<AccessProvider>();

    final screenIndex = accessProvider.currentScreens.indexWhere((s) => s is OrganizationsScreen);

    if (screenIndex == accessProvider.selectedScreenIndex) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _loadData(accessProvider.selectedOrgId);
      });    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || dto == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final theme = Theme.of(context);

    DataProvider dataProvider = context.watch<DataProvider>();
    List<ServiceTypeResponseDto> serviceTypes = dataProvider.activeServiceTypes;

    return Material(
      color: Colors.transparent,
      child: VigVamIndexStackPage(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(theme, "Локація"),
              _buildLocationCard(theme),

              const SizedBox(height: 30),
              const Divider(),

              _buildHeader(theme, "Налаштування часу"),
              // Ітеруємо по значеннях мапи об'єктів DTO
              if (dto!.settingLessonsTimesList.isNotEmpty)
                ...dto!.settingLessonsTimesList.values.map((item) => _buildTimeCard(theme, context, item)),

              const SizedBox(height: 25),

              const Divider(),

              _buildHeader(theme, "Прайс-лист"),

              ...(dto?.priceList
                      ?.where((priceItem) {
                        // Залишаємо тільки ті прайси, чий ID сервісу знайдено в списку сервісів
                        return serviceTypes.any((s) => s.id == priceItem.serviceTypeId);
                      })
                      .map((item) {
                        // Тепер map працює тільки з валідними даними
                        return _buildPriceCard(theme, item, serviceTypes);
                      }) ??
                  []),
              SizedBox(height: 200),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme, String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8),
      child: Text(title.toUpperCase(), style: theme.textTheme.titleSmall),
    );
  }

  Widget _buildLocationCard(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: theme.colorScheme.onPrimary,
        borderRadius: VigVamConstants.myBorderRadius,
        border: Border.all(color: theme.colorScheme.primary.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          _buildInfoRow(theme, Icons.location_city, "Місто", dto?.organizationCity),
          const Divider(height: 20, thickness: 0.5),
          _buildInfoRow(theme, Icons.map_outlined, "Адреса", dto?.address),
        ],
      ),
    );
  }

  Widget _buildTimeCard(ThemeData theme, BuildContext context, SettingLessonsTimeResponseDto item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: theme.colorScheme.onPrimary,
        borderRadius: VigVamConstants.myBorderRadius,
        border: Border.all(color: theme.colorScheme.primary.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(FieldMetadata.lessonTypeTranslations[item.lessonType]!),
              Icon(Icons.timer_outlined, size: 18, color: theme.colorScheme.surfaceVariant),
            ],
          ),
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              // Використовуємо .format(context) для гарного виводу TimeOfDay
              _buildMiniInfo(theme, "Графік", "${item.firstHourOfWork.format(context)} - ${item.lastHourOfWork.format(context)}"),
              _buildMiniInfo(theme, "Урок", "${item.lessonDurationMinutes} хв"),
              _buildMiniInfo(theme, "Перерва", "${item.breakDurationMinutes} хв"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPriceCard(ThemeData theme, PriceOrganizationResponseDto item, List<ServiceTypeResponseDto> serviceTypes) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: theme.colorScheme.onPrimary,
        borderRadius: VigVamConstants.myBorderRadius,
        border: Border.all(color: theme.colorScheme.primary.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                // 1. Додаємо Expanded, щоб текст знав межі доступного простору
                child: Text(
                  "${FieldMetadata.lessonTypeTranslations[item.lessonType]} - ${serviceTypes.firstWhere((type) => type.id == item.serviceTypeId).displayName}",
                  overflow: TextOverflow.ellipsis, // 2. Додаємо трикрапку
                  maxLines: 1, // 3. Обмежуємо одним рядком
                ),
              ),
              Icon(Icons.payments_outlined, size: 18, color: theme.colorScheme.surfaceVariant),
            ],
          ),
          const Divider(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatusAndDateInfo(theme, item.activatedDate),
              _buildMiniInfo(theme, "Разово", "${item.valueOnePay} ₴"),
              _buildMiniInfo(theme, "Абонемент", "${item.valueSubscriptionPay ?? '—'} ₴"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusAndDateInfo(ThemeData theme, DateTime activatedDate) {
    String statusText;
    Color statusColor;
    // Форматуємо дату (YYYY-MM-DD)
    String datePart = activatedDate.toString().substring(0, 10); // "2026-05-13"
    String timePart = activatedDate.toString().substring(11, 16); // "14:30"

    String dateSubText = "$datePart ($timePart)";
    if (activatedDate.isAfter(DateTime.now())) {
      statusText = "Заплановано";
      statusColor = Colors.blue;
    } else {
      statusText = "Активовано";
      statusColor = Colors.green;
    }

    return Column(
      children: [
        Text(dateSubText, style: theme.textTheme.displaySmall),
        const SizedBox(height: 2),
        Text(
          statusText.toUpperCase(),
          style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: statusColor),
        ),
      ],
    );
  }

  Widget _buildMiniInfo(ThemeData theme, String label, String value) {
    return Column(
      children: [
        Text(label, style: theme.textTheme.displaySmall),
        const SizedBox(height: 2),
        Text(value, style: TextStyle(fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildInfoRow(ThemeData theme, IconData icon, String label, String? value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: 12),
        Text("$label:  "),
        Expanded(
          child: Text(
            value ?? "не вказано",
            style: const TextStyle(fontWeight: FontWeight.bold),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
