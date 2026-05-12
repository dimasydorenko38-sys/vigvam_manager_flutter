import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:vigvam_manager/configurations/constants.dart';

class ButtonAsLoginVigVam extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed; // Null дозволяє кнопці бути "Disabled"
  final Color backgroundColor;
  final Color textColor;
  final double width;
  final bool isLoading;

  // Базовий конструктор (Primary)
  const ButtonAsLoginVigVam({
    super.key,
    required this.text,
    required this.onPressed,
    this.backgroundColor = VigVamColors.primaryThemeColor,
    this.textColor = Colors.white,
    this.width = kIsWeb ? 400 : double.infinity,
    this.isLoading = false,
  });

  const ButtonAsLoginVigVam.white({
    super.key,
    required this.text,
    required this.onPressed,
    this.width = kIsWeb ? 400 : double.infinity,
    this.isLoading = false,
  })  : backgroundColor = Colors.white,
        textColor = const Color.fromRGBO(70, 193, 189, 1);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: 55,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: textColor,
          elevation: backgroundColor == Colors.white ? 2 : 10,
          shadowColor: const Color.fromARGB(175, 0, 0, 0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: isLoading
            ? const SizedBox(
          height: 20,
          width: 20,
          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
        )
            : Text(
          text.toUpperCase(),
          style: GoogleFonts.montserrat(
            fontWeight: FontWeight.bold,
            fontSize: 16
          ),
        ),
      ),
    );
  }
}

class ButtonSaveVigVam extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final IconData icon;

  const ButtonSaveVigVam({
    super.key,
    this.text = "Зберегти",
    required this.onPressed,
    this.isLoading = false,
    this.icon = Icons.check_circle_outline_rounded,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerRight, // Змістимо в кут, щоб зекономити вертикальний простір
      child: SizedBox(
        height: 36, // Дуже низька висота (стандарт — 48-55)
        child: OutlinedButton.icon(
          onPressed: isLoading ? null : onPressed,
          icon: isLoading
              ? const SizedBox.shrink()
              : Icon(icon, size: 18, color: VigVamColors.primaryThemeColor),
          label: isLoading
              ? const SizedBox(
            height: 14,
            width: 14,
            child: CircularProgressIndicator(
                strokeWidth: 2,
                color: VigVamColors.primaryThemeColor
            ),
          )
              : Text(
            text,
            style: GoogleFonts.montserrat(
              fontWeight: FontWeight.w600,
              fontSize: 13, // Трохи менший шрифт
              color: VigVamColors.primaryThemeColor,
            ),
          ),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: VigVamColors.primaryThemeColor, width: 1.5),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12), // Менший радіус для компактності
            ),
            backgroundColor: VigVamColors.primaryThemeColor.withOpacity(0.05),
          ),
        ),
      ),
    );
  }
}