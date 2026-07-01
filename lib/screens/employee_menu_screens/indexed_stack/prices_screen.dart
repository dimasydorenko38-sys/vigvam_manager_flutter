import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/components_of_screens/buttons/button_as_login_vigvam.dart';
import 'package:vigvam_manager/components_of_screens/dynamic_update_card.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_input_field.dart';
import 'package:vigvam_manager/configurations/constants.dart';
import 'package:vigvam_manager/configurations/field_metadata.dart';
import 'package:vigvam_manager/configurations/vigvam_dialogs.dart';
import 'package:vigvam_manager/dto/organization/price_organization_response_dto.dart';
import 'package:vigvam_manager/service/employee_service/access_provider.dart';
import 'package:vigvam_manager/service/employee_service/data_provider.dart';
import 'package:vigvam_manager/service/employee_service/mock_data.dart';
import 'package:vigvam_manager/service/employee_service/organization/organization_service.dart';
import 'package:vigvam_manager/service/employee_service/organization/service-type_api_service.dart';

class PricesScreen extends StatefulWidget {
  const PricesScreen({super.key});

  @override
  State<PricesScreen> createState() => _PricesScreenState();
}

class _PricesScreenState extends State<PricesScreen> {
  ServiceTypeApiService serviceTypeApiService = ServiceTypeApiService();
  OrganizationService organizationService = OrganizationService();
  bool _firstLoadDataDone = false;

  void _checkInitialScreen(AccessProvider accessProvider, DataProvider dataProvider) {
    final priceScreenIndex = accessProvider.currentScreens.indexWhere((s) => s is PricesScreen);

    // Перевіряємо умови
    if (accessProvider.selectedScreenIndex == priceScreenIndex && dataProvider.priceList.isEmpty && !_firstLoadDataDone) {
      _firstLoadDataDone = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _getActualPriceList(accessProvider.currentAuditorOrgList.map((org) => org.id).toList());
      });
    }
  }

  void _getActualPriceList(List<int> organizationIdList) async {
    log("Завантажую Прайси");
    // if (mounted) {
    //   AccessProvider accessProvider = context.read<AccessProvider>();
    //   if (accessProvider.isDevProcess) {
    //     DataProvider dataProvider = context.read<DataProvider>();
    //     dataProvider.priceList = MockData().prices;
    //     dataProvider.allServiceTypes = MockData().allServiceTypes;
    //     setState(() {});
    //     return;
    //   }
    // }

    try {
      DataProvider dataProvider = context.read<DataProvider>();
      if (organizationIdList.isEmpty) {
        dataProvider.priceList = [];
      } else {
        bool priseIsLoad = await dataProvider.loadPiceList(organizationIdList);
        if(!priseIsLoad && mounted){
          VigVamDialogs.showCustomSnackBar(context, "Помилка завантаження прайсу");
        }
      }
    } catch (e) {
      log("$e");
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final AccessProvider accessProvider = context.read<AccessProvider>();
    final DataProvider dataProvider = context.read<DataProvider>();
    _checkInitialScreen(accessProvider, dataProvider);

  }

  @override
  Widget build(BuildContext context) {
    final accessProvider = context.watch<AccessProvider>();
    final dataProvider = context.watch<DataProvider>();
    final theme = Theme.of(context);

    List<PriceOrganizationResponseDto> sortedPrices = dataProvider.priceList
        .where((p) => p.organizationId == accessProvider.selectedOrgId)
        .toList();

    List<CardDataModel> cardPrices = sortedPrices.map((dto) => dto.toCardDataWithProvider(accessProvider, dataProvider)).toList();

    return ListView.builder(
      itemCount: cardPrices.length,
      itemBuilder: (context, index) {
        // if (index == 0) {
        //   return VigVamReloadButton(
        //     onPressed: () {
        //       _getActualPriceList(accessProvider.currentAuditorOrgList.map((org) => org.id).toList());
        //     },
        //   );
        // }
        CardDataModel currentData = cardPrices[index];
        return DynamicViewCard(
          cardDataModel: currentData,
          onPressButton: () => _openDetails(currentData),
          buttonText: "Редагувати",
          viewId: true,
        );
      },
    );
  }

  void _openDetails(CardDataModel price) {
    if (mounted) {
      showDialog(context: context, useSafeArea: false, builder: (context) => _PriceDetailsDialog(price));
    } else {
      if (mounted) VigVamDialogs.showCustomSnackBar(context, "Не вдалось завантажити дані", isError: true);
    }
  }
}

class _PriceDetailsDialog extends StatefulWidget {
  final CardDataModel price;

  const _PriceDetailsDialog(this.price, {super.key});

  @override
  State<_PriceDetailsDialog> createState() => _UpdatePriceDialogState();
}

class _UpdatePriceDialogState extends State<_PriceDetailsDialog> {
  late TextEditingController onePayController;
  late TextEditingController subPayController;
  late PriceOrganizationResponseDto priceDto;

  @override
  void initState() {
    super.initState();
    final dataProvider = context.read<DataProvider>();
    priceDto = dataProvider.priceList.firstWhere(
      (dto) => dto.id == widget.price.id,
      orElse: () => throw Exception("Послугу не знайдено"),
    );
    onePayController = TextEditingController(text: priceDto.valueOnePay.toString());
    subPayController = TextEditingController(text: priceDto.valueSubscriptionPay.toString());
  }

  @override
  void dispose() {
    onePayController.dispose();
    subPayController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final AccessProvider accessProvider = context.read<AccessProvider>();

    return Scaffold(
      appBar: AppBar(title: Text("Прайс")),
      body: SingleChildScrollView(
        child: Padding(
          padding: VigVamConstants.defaultPaddingScreen,
          child: Column(
            spacing: 20,
            children: [
              _buildInfoCard(context, accessProvider),
              _buildInputContainer(theme, context),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: () {
                      _deletePrice();
                    },
                    icon: Icon(Icons.delete_forever),
                    color: theme.colorScheme.error,
                  ),
                  SizedBox(width: 20),
                  ButtonSaveVigVam(onPressed: _saveChanges, text: "Зберегти", icon: Icons.cloud_upload_outlined),
                ],
              ),
              SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Future<bool> _deletePrice() async {
    try {
      await OrganizationService().deletePrice(priceDto.id);
      if (mounted) VigVamDialogs.showCustomSnackBar(context, "Прайс успішно видалено");
      return true;
    } catch (e) {
      log("Delete error $e");
    }
    return false;
  }

  Container _buildInputContainer(ThemeData theme, BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withOpacity(0.05),
        borderRadius: VigVamConstants.myBorderRadius,
        border: Border.all(color: theme.colorScheme.primary.withOpacity(0.2)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: VigVamInputField(
                  controller: onePayController,
                  labelText: "Разова оплата",
                  prefixIcon: Icon(Icons.payment),
                ),
              ),
              const SizedBox(width: 15), // Відступ між ними
              Expanded(
                child: VigVamInputField(
                  controller: subPayController,
                  labelText: "Абонемент",
                  prefixIcon: Icon(Icons.payments_outlined),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Card _buildInfoCard(BuildContext context, AccessProvider accessProvider) {
    final DataProvider dataProvider = context.read<DataProvider>();
    String dateString = DateFormat('yyyy-MM-dd (HH:mm)').format(priceDto.activatedDate);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Column(
          spacing: 15,
          children: [
            VigVamInputField.getStaticViewField(
              context: context,
              label: FieldMetadata.lookup("organizationId").label,
              value: accessProvider.currentAuditorOrgList.firstWhere((org) => org.id == priceDto.organizationId).organizationName,
              fieldIcon: FieldMetadata.lookup("organizationId").icon,
            ),
            VigVamInputField.getStaticViewField(
              context: context,
              label: FieldMetadata.lookup("serviceTypeId").label,
              value: dataProvider.allServiceTypes.firstWhere((s) => s.id == priceDto.serviceTypeId).displayName,
              fieldIcon: FieldMetadata.lookup("serviceTypeId").icon,
            ),
            VigVamInputField.getStaticViewField(
              context: context,
              label: FieldMetadata.lookup("lessonTypeId").label,
              value: priceDto.lessonType,
              fieldIcon: FieldMetadata.lookup("lessonTypeId").icon,
            ),
            VigVamInputField.getStaticViewField(
              context: context,
              label: FieldMetadata.lookup("activatedDate").label,
              value: dateString,
              fieldIcon: FieldMetadata.lookup("activatedDate").icon,
            ),
          ],
        ),
      ),
    );
  }

  void _saveChanges() async {
    final OrganizationService organizationService = OrganizationService();
    try {
      final updatedPriceDto = priceDto.copyWith(
        valueOnePay: int.tryParse(onePayController.text) ?? 0,
        valueSubscriptionPay: int.tryParse(subPayController.text) ?? 0,
      );

      // 3. Відправляємо на сервер
      log("Зберігаю дані: $updatedPriceDto");
      final success = await organizationService.updatePrice(priceDto.id, updatedPriceDto);
      if (success) {
        if (mounted) {
          VigVamDialogs.showCustomSnackBar(context, "Прайс успішно оновлено");
          Navigator.pop(context); // Закриваємо діалог
        }
        setState(() {});
      }
    } catch (e) {
      VigVamDialogs.showCustomSnackBar(context, "Помилка", isError: true);
    }
  }
}
