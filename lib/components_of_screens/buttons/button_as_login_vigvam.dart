import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:vigvam_manager/configurations/constants.dart';

class ButtonAsLoginVigVam extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final Color? backgroundColor; // Робимо nullable, щоб за замовчуванням брати з теми
  final Color? textColor;
  final double width;
  final bool isLoading;

  // Базовий конструктор (Primary Button)
  const ButtonAsLoginVigVam({
    super.key,
    required this.text,
    required this.onPressed,
    this.backgroundColor,
    this.textColor,
    this.width = kIsWeb ? 400 : double.infinity,
    this.isLoading = false,
  });

  // Іменований конструктор (White / Secondary Button)
  const ButtonAsLoginVigVam.white({
    super.key,
    required this.text,
    required this.onPressed,
    this.width = kIsWeb ? 400 : double.infinity,
    this.isLoading = false,
  }) : backgroundColor = Colors.white,
       textColor = VigVamColors.primaryThemeColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Визначаємо фінальні кольори: якщо не передані в конструктор — беремо з глобальної теми
    final finalBgColor = backgroundColor ?? theme.colorScheme.primary;
    final finalTextColor = textColor ?? theme.colorScheme.onPrimary;

    return SizedBox(
      width: width,
      height: 52, // Сучасний акуратний стандарт Material 3 (замість 55)
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: finalBgColor,
          foregroundColor: finalTextColor,
          disabledBackgroundColor: theme.colorScheme.onSurface.withOpacity(0.12),
          disabledForegroundColor: theme.colorScheme.onSurface.withOpacity(0.38),
          elevation: finalBgColor == Colors.white ? 1 : 2,
          // Легка, чиста тінь без бруду
          shadowColor: theme.colorScheme.shadow.withOpacity(0.1),
          shape: const StadiumBorder(), // Чистий нативний круглий бордюр
        ),
        child: isLoading
            ? SizedBox(
                height: 22,
                width: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  // Якщо кнопка біла — лоадер бірюзовий, якщо бірюзова — лоадер білий
                  color: finalBgColor == Colors.white ? theme.colorScheme.primary : theme.colorScheme.onPrimary,
                ),
              )
            : Text(
                text.toUpperCase(),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  letterSpacing: 0.7, // Легкий професійний інтервал для UPPERCASE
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
    final theme = Theme.of(context);

    return SizedBox(
      height: 36, // Збільшено з 30 до 36, щоб кнопка не виглядала "затиснутою" і в неї було легше влучити пальцем
      child: OutlinedButton.icon(
        onPressed: isLoading ? null : onPressed,
        icon: isLoading ? const SizedBox.shrink() : Icon(icon, size: 18), // Колір автоматично підтягнеться з foregroundColor
        label: isLoading
            ? SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2, color: theme.colorScheme.primary))
            : Text(text),
        style: OutlinedButton.styleFrom(
          // Зв'язуємо внутрішні стани кнопки з нашою дизайн-системою
          foregroundColor: theme.colorScheme.primary,
          backgroundColor: theme.colorScheme.primary.withOpacity(0.04),
          // Чистий професійний налив фону
          side: BorderSide(color: theme.colorScheme.primary.withOpacity(0.4), width: 1),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 0),
          shape: RoundedRectangleBorder(borderRadius: VigVamConstants.myBorderRadius),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        ),
      ),
    );
  }
}

class VigVamReloadButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final String title;
  final IconData icon;

  const VigVamReloadButton({this.title = "оновити дані", this.icon = Icons.cached_outlined, super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TextButton(
      style: TextButton.styleFrom(foregroundColor: theme.colorScheme.secondary),
      onPressed: onPressed,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [Icon(icon), SizedBox(width: 4), Text(title)],
      ),
    );
  }
}
