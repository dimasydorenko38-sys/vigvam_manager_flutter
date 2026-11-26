import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/components_of_screens/buttons/button_as_login_vigvam.dart';
import 'package:vigvam_manager/components_of_screens/generic_option_picker.dart';
import 'package:vigvam_manager/configurations/constants.dart';
import 'package:vigvam_manager/configurations/field_metadata.dart';
import 'package:vigvam_manager/dto/organization/service-type_response_dto.dart';
import 'package:vigvam_manager/service/employee_service/access_provider.dart';
import 'package:vigvam_manager/service/employee_service/data_provider.dart';

class VigVamServiceListUI extends StatelessWidget {
  final Map<ServiceTypeResponseDto, List<String>> serviceTypesMap;

  /// Мапа з даними, яку ми міняємо напряму по посиланню
  final VoidCallback runSetState;

  /// Функція, яку батько передає для оновлення (наприклад, () => setState(() {}))
  final Widget Function(ServiceTypeResponseDto service, String lesson) widgetBuilder;

  /// Ваш візуал для картки уроку

  const VigVamServiceListUI({super.key, required this.serviceTypesMap, required this.runSetState, required this.widgetBuilder});

  @override
  Widget build(BuildContext context) {
    final AccessProvider accessProvider = context.read<AccessProvider>();
    return Padding(
      padding: VigVamConstants.defaultPaddingScreen,
      child: Column(
        children: [
          // Заголовок (з кнопкою додавання, якщо треба)
          _buildHeader(context, serviceTypesMap),

          // Список послуг
          ...serviceTypesMap.keys.map((service) => _buildServiceContainer(context, service, accessProvider)),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, Map<ServiceTypeResponseDto, List<String>> serviceTypesMap) {
    final DataProvider dataProvider = context.read<DataProvider>();
    final theme = Theme.of(context);
    return Padding(
      padding: VigVamConstants.defaultPaddingScreen,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text("Додати послугу", style: theme.textTheme.titleMedium),
          IconButton.filled(
            onPressed: () {
              VigVamOptionPicker.showGeneric<ServiceTypeResponseDto>(
                context: context,
                title: "Додати послугу",
                allItems: dataProvider.getActiveServiceTypes(),
                alreadySelectedItems: serviceTypesMap.keys.toList(),
                getTextLabelOfGenericType: (service) => service.displayName,
                onItemSelected: (service) => {serviceTypesMap[service] = [], runSetState()},
              );
            },
            icon: const Icon(Icons.add),
            style: IconButton.styleFrom(
              backgroundColor: theme.colorScheme.secondary,
              foregroundColor: theme.colorScheme.onSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceContainer(BuildContext context, ServiceTypeResponseDto service, AccessProvider accessProvider) {
    final theme = Theme.of(context);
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
              Text(service.displayName, style: theme.textTheme.titleSmall), // Замініть на вашу назву
              const Spacer(),
              ButtonSaveVigVam(
                text: "тип уроку",
                icon: Icons.add,
                onPressed: () {
                  VigVamOptionPicker.showGeneric(
                    context: context,
                    title: "Тип уроку",
                    allItems: accessProvider.lessonTypes,
                    alreadySelectedItems: serviceTypesMap[service]!.toList(),
                    getTextLabelOfGenericType: (type) => FieldMetadata.lessonTypeTranslations[type] ?? type,
                    onItemSelected: (type) => {serviceTypesMap[service]?.add(type), runSetState()},
                  );
                },
              ),
              IconButton(
                onPressed: () {
                  serviceTypesMap.remove(service);
                  runSetState();
                },
                icon: const Icon(Icons.delete_sweep, color: Colors.red),
              ),
            ],
          ),
          // Рендеримо список уроків
          ...(serviceTypesMap[service] ?? []).map((lesson) => _buildLessonContainer(theme, service, lesson)),
        ],
      ),
    );
  }

  Widget _buildLessonContainer(ThemeData theme, ServiceTypeResponseDto service, String lessonType) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: VigVamColors.primaryThemeColor.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20.0),
        border: Border.all(color: VigVamColors.primaryThemeColor.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(FieldMetadata.lessonTypeTranslations[lessonType] ?? lessonType, style: theme.textTheme.titleSmall,),
              IconButton(
                onPressed: () {
                  serviceTypesMap[service]?.remove(lessonType);
                  runSetState();
                },
                icon: const Icon(Icons.delete_outline, color: Colors.red),
              ),
            ],
          ),
          const Divider(),
          // ТУТ ВАШ ВІДЖЕТ З ІНПУТАМИ
          widgetBuilder(service, lessonType),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}