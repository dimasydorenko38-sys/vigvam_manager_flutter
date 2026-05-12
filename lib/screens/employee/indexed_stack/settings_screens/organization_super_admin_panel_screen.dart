import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_design/VigVamAppBar.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_design/bubble_background.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_design/dynamic_update_card.dart';
import 'package:vigvam_manager/configurations/constants.dart';
import 'package:vigvam_manager/service/employee_service/access_provider.dart';

import 'create_organization_screen.dart';

class OrganizationSuperAdminPanelScreen extends StatelessWidget {
  const OrganizationSuperAdminPanelScreen({super.key});

  @override
  Widget build(BuildContext context) {
    AccessProvider accessProvider = context.watch<AccessProvider>();
    List<CardDataModel> organizationsCards = accessProvider.currentAuditorOrgList.map((dto) => dto.toCardData()).toList();

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const VigVamAppBar(showBubble: true),
      body: Stack(
        children: [
          VigVamBackgroundBubble(),
          ListView.builder(
            padding: const EdgeInsets.fromLTRB(10, 100, 10, 60),
            itemCount: organizationsCards.length + 1,
            itemBuilder: (context, index) {
              if (index == organizationsCards.length) {
                return _buildCreateNewOrganization(context);
              }
              final cardModel = organizationsCards[index];
              return DynamicViewCard(
                cardDataModel: cardModel,
                buttonIcon: Icons.edit_outlined,
                buttonText: "Редагувати",
                onPressButton: () => _openEditDialog(context, cardModel.id),
              );
            },
          )
        ],
      ),
    );
  }


  Widget _buildCreateNewOrganization(BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 20),
        TextButton(
          onPressed: () => _openEditDialog(context), // Без ID = створення
          child: const Text(
            "Створити нову організацію",
            style: TextStyle(color: VigVamColors.accentColorOrange, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 100),
      ],
    );
  }

  void _openEditDialog(BuildContext context, [int? orgId]) {
    showDialog(
      context: context,
      useSafeArea: false,
      builder: (context) => CreateOrganizationScreen(initialOrgId: orgId),
    );
  }

}
