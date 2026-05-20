import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/theme_provider.dart';
import '../theme/app_theme.dart';

class ThemeSelector extends StatelessWidget {
  const ThemeSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? colors.surface
            : colors.surface.withOpacity(0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.outline.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildPill(
              context: context,
              label: 'Light',
              icon: Icons.light_mode_rounded,
              isSelected: themeProvider.themeMode == ThemeMode.light,
              onTap: () => themeProvider.setTheme(ThemeMode.light),
            ),
          ),
          Expanded(
            child: _buildPill(
              context: context,
              label: 'Dark',
              icon: Icons.dark_mode_rounded,
              isSelected: themeProvider.themeMode == ThemeMode.dark,
              onTap: () => themeProvider.setTheme(ThemeMode.dark),
            ),
          ),
          Expanded(
            child: _buildPill(
              context: context,
              label: 'System',
              icon: Icons.settings_brightness_rounded,
              isSelected: themeProvider.themeMode == ThemeMode.system,
              onTap: () => themeProvider.setTheme(ThemeMode.system),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPill({
    required BuildContext context,
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final colors = Theme.of(context).colorScheme;
    final isDarkTheme = Theme.of(context).brightness == Brightness.dark;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? colors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected
                  ? colors.onPrimary
                  : (isDarkTheme
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                color: isSelected
                    ? colors.onPrimary
                    : (isDarkTheme
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
