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

    // Lista głównych ekranów
    final screens = [
      const HomeScreen(),
      const TasksScreen(),
      const CalendarScreen(),
      const AddScreen(),
    ];

    return Scaffold(
      // Usuwamy domyślny bottomNavigationBar
      body: Stack(
        children: [
          // Główna zawartość ekranu
          screens[selectedTab],

          // Nakładamy na to nasz własny pasek nawigacyjny
          Positioned(
            bottom: 16, // Dystans od dołu ekranu
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: MediaQuery.of(context).size.width * 0.90, // 70% szerokości ekranu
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
        ref.read(selectedTabProvider.notifier).state = index;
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