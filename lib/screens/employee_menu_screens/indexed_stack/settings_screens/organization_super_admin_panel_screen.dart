

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_design/VigVamAppBar.dart';
import 'package:vigvam_manager/components_of_screens/vigvam_design/bubble_background.dart';
import 'package:vigvam_manager/components_of_screens/dynamic_update_card.dart';
import 'package:vigvam_manager/dto/organization/organization_names_response_dto.dart';
import 'package:vigvam_manager/service/employee_service/access_provider.dart';
import 'package:vigvam_manager/service/employee_service/organization/organization_service.dart';

import 'add&update_organization_screen.dart';

class OrganizationSuperAdminPanelScreen extends StatefulWidget {
  const OrganizationSuperAdminPanelScreen({super.key});

  @override
  State<OrganizationSuperAdminPanelScreen> createState() => _OrganizationSuperAdminPanelScreenState();
}

class _OrganizationSuperAdminPanelScreenState extends State<OrganizationSuperAdminPanelScreen> {
  List<CardDataModel> _organizationsCards = [];

  @override
  void initState() {
    super.initState();
    _getAllOrgForSuperAdmin();
  }

  void _getAllOrgForSuperAdmin() async {
    List<CardDataModel> results = [];

    if (context.read<AccessProvider>().isDevProcess) {
      results = context.read<AccessProvider>().currentAuditorOrgList.map((dto) => dto.toCardData()).toList();
    } else {
      List<OrganizationNamesResponseDto> dtoList = await OrganizationService().getAllOrgForSuperAdmin();
      results = dtoList.map((dto) => dto.toCardData()).toList();
    }
    if (mounted) {
      setState(() {
        _organizationsCards = results;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: const VigVamAppBar(showBubble: true),
      body: Stack(
        children: [
          VigVamBackgroundBubble(),
          ListView.builder(
            padding: const EdgeInsets.fromLTRB(10, 100, 10, 60),
            itemCount: _organizationsCards.length + 1,
            itemBuilder: (context, index) {
              if (index == _organizationsCards.length) {
                return _buildCreateNewOrganization(theme, context);
              }
              final cardModel = _organizationsCards[index];
              return DynamicViewCard(
                cardDataModel: cardModel,
                buttonIcon: Icons.edit_outlined,
                buttonText: "Редагувати",
                viewId: true,
                onPressButton: () {
                  _openEditDialog(context, cardModel.id);
                },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCreateNewOrganization(ThemeData theme, BuildContext context) {
    return Column(
      children: [
        const SizedBox(height: 20),
        TextButton(
          onPressed: () => _openEditDialog(context),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_circle_outline, color: theme.colorScheme.secondary),
              const SizedBox(width: 4),
              Text(
                "Створити нову організацію",
                style: TextStyle(color: theme.colorScheme.secondary, fontWeight: FontWeight.bold),
              ),
            ],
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
        builder: (context) => AddOrUpdateOrganizationScreen(initialOrgId: orgId),
      ).then((_) {
        _getAllOrgForSuperAdmin();
      });
  }
}
