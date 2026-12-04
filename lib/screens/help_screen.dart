import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

/// ---------------------------------------------------------------------------
/// HelpScreen: Registered Named Route '/help' (Handout Program 2 & Practice Task 2)
/// Demonstrates Help screen navigation and support FAQs.
/// ---------------------------------------------------------------------------
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final faqs = [
      {
        'q': 'How do I request a book swap?',
        'a': 'Find a book in Explore, tap "Request Swap", select one of your listed books to offer, and tap "Send Request".'
      },
      {
        'q': 'Is my address visible to other users?',
        'a': 'No. For safety and privacy, only your City is visible to other readers.'
      },
      {
        'q': 'Where should I meet for the book swap?',
        'a': 'We recommend meeting in public places such as university campus libraries, cafes, or public parks.'
      },
    ];

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        title: const Text('Help & Support'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Frequently Asked Questions',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ...faqs.map((faq) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    faq['q']!,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    faq['a']!,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
