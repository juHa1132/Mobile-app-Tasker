import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../add/add_screen.dart';
import '../calendar/calendar_screen.dart';
import '../task/tasks_screen.dart';
import 'home_screen.dart';

final selectedTabProvider = StateProvider<int>((ref) => 0);

class MainNavigationScreen extends ConsumerWidget {
  const MainNavigationScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedTab = ref.watch(selectedTabProvider);

    // List of main screens - AddScreen is handled separately as a modal
    final screens = [
      const HomeScreen(),
      const TasksScreen(),
      const CalendarScreen(),
    ];

    return Scaffold(
      body: Stack(
        children: [
          // Display the selected screen (ensure selectedTab doesn't exceed array bounds)
          screens[selectedTab >= 3 ? 0 : selectedTab],
          Positioned(
            bottom: 16, // Distance from bottom of screen
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: MediaQuery.of(context).size.width * 0.90, // 90% of screen width
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(64),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 10,
                      spreadRadius: 1,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.only(left: 8.0, right: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildNavItem(context, ref, 0, Icons.home, selectedTab),
                      _buildNavItem(context, ref, 1, Icons.task, selectedTab),
                      _buildNavItem(context, ref, 2, Icons.calendar_today, selectedTab),
                      _buildNavItem(context, ref, 3, Icons.add_circle_outline, selectedTab),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, WidgetRef ref, int index, IconData icon, int selectedTab) {
    final isSelected = selectedTab == index;
    return GestureDetector(
      onTap: () {
        if (index == 3) {
          // Navigate to AddScreen as a modal for the add button
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const AddScreen(),
              fullscreenDialog: true, // This makes it slide up from bottom
            ),
          );
        } else {
          // For other tabs, just update the selected tab
          ref.read(selectedTabProvider.notifier).state = index;
        }
      },
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: isSelected ? Theme.of(context).colorScheme.primaryContainer : Colors.transparent,
          borderRadius: BorderRadius.circular(44),
        ),
        child: Icon(
          icon,
          size: 44,
          color: isSelected ? Theme.of(context).colorScheme.primary : Colors.white,
        ),
      ),
    );
  }
}