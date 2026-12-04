import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

/// ---------------------------------------------------------------------------
/// CitySelectionScreen: Demonstrates Student Handout Bonus Task: Return Data from a Screen
/// Returns the selected city String back to the caller screen via Navigator.pop(context, selectedCity)
/// ---------------------------------------------------------------------------
class CitySelectionScreen extends StatelessWidget {
  const CitySelectionScreen({super.key});

  final List<String> cities = const [
    'Islamabad',
    'Rawalpindi',
    'Lahore',
    'Karachi',
    'Peshawar',
    'Faisalabad',
    'Multan',
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        title: const Text('Select City Location'),
        centerTitle: true,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: cities.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final city = cities[index];
          return ListTile(
            leading: const Icon(Icons.location_city_rounded, color: AppColors.primary),
            title: Text(
              city,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
              ),
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () {
              // Handout Bonus Concept: Return data back to caller page
              Navigator.pop(context, city);
            },
          );
        },
      ),
    );
  }
}
