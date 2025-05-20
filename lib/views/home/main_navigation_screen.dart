import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tasker_ai/providers/project_room_providers.dart';
import 'package:tasker_ai/providers/task_providers.dart';
import 'package:tasker_ai/views/add/add_project_room.dart';

import '../../providers/notification_providers.dart';
import '../add/add_screen.dart';
import '../calendar/calendar_screen.dart';
import '../task/tasks_screen.dart';
import 'home_screen.dart';

final selectedTabProvider = StateProvider<int>((ref) => 0);

class MainNavigationScreen extends ConsumerStatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  _MainNavigationScreenState createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends ConsumerState<MainNavigationScreen> {



  Widget _buildNavItem(BuildContext context, WidgetRef ref, int index, IconData icon, int selectedTab) {
    final isSelected = selectedTab == index;


    return GestureDetector(

      onTap: () {
        if (index == 3) {


          showDialog(
            context: context,
            builder: (BuildContext dialogContext) {
              return Dialog(
                backgroundColor: Color.fromRGBO(1, 11, 22, 1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(20)),
                  side: BorderSide(color: Color.fromRGBO(196, 196, 196, 1)),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ListTile(
                        leading: const Icon(Icons.task, color: Colors.white),
                        title: const Text("Add new Task", style:  TextStyle(color: Colors.white)),
                        onTap: () async {
                          Navigator.of(dialogContext).pop();
                          await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const AddScreen(),
                              fullscreenDialog: true,
                            ),
                          );

                          ref.invalidate(allTasksProvider);

                          setState(() {

                          });
                        },
                      ),
                      const Divider(),
                      ListTile(
                        leading: const Icon(Icons.group, color: Colors.white),
                        title: const Text("Add new Project Room", style: TextStyle(color: Colors.white)),
                        onTap: () {
                          Navigator.of(dialogContext).pop();
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const AddProjectRoom(),
                              fullscreenDialog: true,
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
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





  @override
  Widget build(BuildContext context) {
    final selectedTab = ref.watch(selectedTabProvider);

    ref.listen<AsyncValue<String?>>(
      selectedNotificationProvider,
          (_, next) {
        next.whenData((String? taskId) {
          if (taskId != null) {
            ref.read(selectedTabProvider.notifier).state = 1; // Navigate to tasks tab

          }
        });
      },
    );


    // List of main screens - AddScreen is handled separately as a modal
    final screens = [
      const HomeScreen(),
      const TasksScreen(),
      const CalendarScreen(),
    ];

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(child:
            Image(image:
              AssetImage('assets/background/background.png'),
              fit: BoxFit.fill,
            )
          ),
          // Display the selected screen (ensure selectedTab doesn't exceed array bounds)
          screens[selectedTab >= 3 ? 0 : selectedTab],
          // Image.asset('assets/background/background.png'),
          Positioned(
            bottom: 8, // Distance from bottom of screen
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: MediaQuery.of(context).size.width * 0.90, // 90% of screen width
                height: 60,
                decoration: BoxDecoration(
                  color: Color.fromRGBO(228, 221, 221, 0.4),
                  borderRadius: BorderRadius.circular(64),
                  boxShadow: [
                    BoxShadow(
                      color: Color.fromRGBO(0, 0, 0, 0.25),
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


  }
