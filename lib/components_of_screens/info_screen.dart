import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:vigvam_manager/configurations/constants.dart';
import 'package:vigvam_manager/configurations/field_metadata.dart';

class InfoDialog extends StatelessWidget {
  final Widget widget;

  const InfoDialog({super.key, required this.widget});

  static Widget buildStyleContainer(BuildContext context, List<Widget> styledRowList) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        // color: theme.colorScheme.onSurface.withOpacity(0.05),
        borderRadius: VigVamConstants.myBorderRadius,
        border: Border.all(color: theme.colorScheme.primary.withOpacity(0.2)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: styledRowList.expand((widget) => [widget, const Divider()]).toList()..removeLast(),
      ),
    );
  }

  static Widget buildStyledRow(BuildContext context, String key, String value) {
    final meta = FieldMetadata.lookup(key);
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(meta.icon, color: theme.colorScheme.primary),
          const SizedBox(width: 12),
          Text("${meta.label}:  "),
          // const Spacer(),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight(600)),
              overflow: TextOverflow.clip,
              textAlign: TextAlign.start,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Dialog(
      // backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 30),
      child: ClipRRect(
        borderRadius: BorderRadiusGeometry.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            // color: theme.colorScheme.surface.withOpacity(0.85),
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                Row(
                  children: [
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                      style: IconButton.styleFrom(backgroundColor: theme.colorScheme.shadow.withOpacity(0.04)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Контент
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [widget],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
