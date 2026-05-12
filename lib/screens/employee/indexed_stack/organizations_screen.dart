import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_design/dynamic_update_card.dart';
import 'package:vigvam_manager/configurations/vigvam_dialogs.dart';
import 'package:vigvam_manager/dto/organization/organization_with_all_details_response_dto.dart';
import 'package:vigvam_manager/dto/organization/price_organization_response_dto.dart';
import 'package:vigvam_manager/dto/organization/setting_lessons_time_response_dto.dart';
import 'package:vigvam_manager/service/employee_service/access_provider.dart';
import 'package:vigvam_manager/configurations/constants.dart';
import 'package:vigvam_manager/service/organization/organization_service.dart';

class OrganizationsScreen extends StatefulWidget {
  const OrganizationsScreen({super.key});

  @override
  State<OrganizationsScreen> createState() => _OrganizationsScreenState();
}

class _OrganizationsScreenState extends State<OrganizationsScreen> {
  List<CardDataModel> _organizationCardList = [];
  OrganizationWithAllDetailsResponseDto? _orgData;

  void _openDetails(int organizationId) async {
    if (context.read<AccessProvider>().isDevProcess) {
      _orgData = context.read<AccessProvider>().orgData;
    } else {
      final dto = await OrganizationService().getOrganizationWithDetailsById(organizationId);
      if (!mounted) return;
      if (dto != null) {
        setState(() {
          _orgData = dto;
        });
      } else {
        VigVamDialogs.showCustomSnackBar(context, "Не вдалось завантажити дані", isError: true);
        return;
      }
    }
    showDialog(
      context: context,
      useSafeArea: false,
      builder: (context) => OrganizationDetailsDialog(dto: _orgData!),
    );
  }

  @override
  Widget build(BuildContext context) {
    AccessProvider accessProvider = context.watch<AccessProvider>();
    _organizationCardList = accessProvider.currentAuditorOrgList.map((dto) => dto.toCardData()).toList();

    return Material(
      color: Colors.transparent,
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 10, left: 10, right: 10, bottom: 100),
        itemCount: _organizationCardList!.length,
        itemBuilder: (context, index) {
          final CardDataModel cardDataModel = _organizationCardList[index];
          return DynamicViewCard(
            cardDataModel: cardDataModel,
            onPressButton: () {
              _openDetails(cardDataModel.id);
            },
            buttonText: "Деталі",
            buttonIcon: Icons.more_horiz,
          );
        },
      ),
    );
  }
}

class OrganizationDetailsDialog extends StatelessWidget {
  final OrganizationWithAllDetailsResponseDto dto;

  const OrganizationDetailsDialog({super.key, required this.dto});

  @override
  Widget build(BuildContext context) {
    return Dialog.fullscreen(
      backgroundColor: VigVamColors.backgroundColor,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: VigVamColors.backgroundColor,
          elevation: 0,
          scrolledUnderElevation: 0,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(bottom: Radius.circular(20))),
          title: Text(dto.organizationName, style: const TextStyle(color: Colors.black, fontSize: 18)),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.close, color: Colors.black, size: 26),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader("Локація"),
              _buildLocationCard(),

              const SizedBox(height: 25),

              _buildHeader("Налаштування часу"),
              // Ітеруємо по значеннях мапи об'єктів DTO
              ...dto.settingLessons.values.map((item) => _buildTimeCard(context, item)),

              const SizedBox(height: 25),

              _buildHeader("Прайс-лист"),
              // Ітеруємо по списку об'єктів DTO
              ...dto.price.map((item) => _buildPriceCard(item)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.grey.shade600, letterSpacing: 1.2),
      ),
    );
  }

  Widget _buildLocationCard() {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: VigVamConstants.myBorderRadius,
        border: Border.all(color: VigVamColors.primaryThemeColor.withOpacity(0.1)),
      ),
      child: Column(
        children: [
          _buildInfoRow(Icons.location_city, "Місто", dto.organizationCity),
          const Divider(height: 20, thickness: 0.5),
          _buildInfoRow(Icons.map_outlined, "Адреса", dto.address),
        ],
      ),
    );
  }

  Widget _buildTimeCard(BuildContext context, SettingLessonsTimeResponseDto item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: VigVamConstants.myBorderRadius,
        border: Border.all(color: VigVamColors.primaryThemeColor.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                item.lessonType,
                style: const TextStyle(fontWeight: FontWeight.bold, color: VigVamColors.primaryThemeColor),
              ),
              const Icon(Icons.timer_outlined, size: 18, color: Colors.grey),
            ],
          ),
          const Divider(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              // Використовуємо .format(context) для гарного виводу TimeOfDay
              _buildMiniInfo("Робота", "${item.firstHourOfWork.format(context)} - ${item.lastHourOfWork.format(context)}"),
              _buildMiniInfo("Урок", "${item.lessonDurationMinutes} хв"),
              _buildMiniInfo("Перерва", "${item.breakDurationMinutes} хв"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPriceCard(PriceOrganizationResponseDto item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: VigVamConstants.myBorderRadius,
        border: Border.all(color: VigVamColors.primaryThemeColor.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                item.lessonType,
                style: const TextStyle(fontWeight: FontWeight.bold, color: VigVamColors.primaryThemeColor),
              ),
              const Icon(Icons.payments_outlined, size: 18, color: Colors.grey),
            ],
          ),
          const Divider(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatusAndDateInfo(item.activatedDate),
              _buildMiniInfo("Разово", "${item.valueOnePay} ₴"),
              // Обробляємо nullable ціну абонемента
              _buildMiniInfo("Абонемент", "${item.valueSubscriptionPay ?? '—'} ₴"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusAndDateInfo(DateTime activatedDate) {
    String statusText;
    Color statusColor;
    // Форматуємо дату (YYYY-MM-DD)
    String dateSubText = activatedDate.toString().split(' ')[0];

    if (activatedDate.isAfter(DateTime.now())) {
      statusText = "Заплановано";
      statusColor = Colors.blue;
    } else {
      statusText = "Активовано";
      statusColor = Colors.green;
    }

    return Column(
      children: [
        Text(dateSubText, style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
        const SizedBox(height: 2),
        Text(
          statusText.toUpperCase(),
          style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: statusColor),
        ),
      ],
    );
  }

  Widget _buildMiniInfo(String label, String value) {
    return Column(
      children: [
        Text(label, style: TextStyle(fontSize: 10, color: Colors.grey.shade500)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: VigVamColors.primaryThemeColor),
        const SizedBox(width: 12),
        Text("$label: ", style: const TextStyle(fontWeight: FontWeight.w500)),
        Expanded(
          child: Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}
