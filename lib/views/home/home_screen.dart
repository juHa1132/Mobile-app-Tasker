import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:tasker_ai/models/task.dart';
import 'package:tasker_ai/providers/project_room_providers.dart';
import 'package:tasker_ai/providers/task_providers.dart';
import 'package:tasker_ai/repositories/repository_providers.dart';
import 'package:tasker_ai/views/components/progress_circle.dart';

import '../../services/auth_service.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  // Przykładowy cytat motywacyjny
  //final String _quote = "Życie jest jak szklanka, czasem pełna, czasem pusta, ale zawsze warto ją napełniać pozytywnymi myślami.";
  final String _boringQuote = "Good to see you again!";
  final String _boringQuote2 = "What will we accomplish today?";

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncUser = ref.watch(currentUserProvider);

    final todayTasks = ref.watch(todayTasksProvider);
    final taskStats = ref.watch(todayTasksStatsProvider);

    final pinnedProject = ref.watch(pinnedProjectRoomProvider);
    final allProjects = ref.watch(userProjectRoomsProvider);

    // final todayTasks = ref.watch(mockTodayTasksProvider);
    // final taskStats = ref.watch(mockTodayTasksStatsProvider);



    return asyncUser.when(
      data: (user) {
        return Scaffold(
          backgroundColor: Color.fromRGBO(16, 10, 18, 1),
          body: SafeArea(
            child: SingleChildScrollView(  // Dodanie SingleChildScrollView tutaj
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Nagłówek z powitaniem, zdjęciem i ustawieniami
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundImage: user?.profileImageUrl != null
                              ? NetworkImage(user!.profileImageUrl!)
                              : null,
                          child: user?.profileImageUrl == null
                              ? const Icon(Icons.person)
                              : null,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            children: [
                              Text(
                                textAlign: TextAlign.center,
                                'Hello, ${user?.name ?? "Użytkowniku"}',
                                style: TextStyle(
                                  color: Color.fromRGBO(230, 230, 230, 1),
                                  fontSize: 16,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              Text(
                                textAlign: TextAlign.center,
                                "Let's make things happen!",
                                style: TextStyle(
                                  color: Color.fromRGBO(158, 158, 158, 1.0),
                                  fontSize: 11,
                                ),
                              )
                            ],
                          ),
                        ),

                        IconButton(
                          icon: const Icon(Icons.logout, color: Color.fromRGBO(206, 206, 206, 1),),
                          onPressed: () async {
                            // Wylogowanie
                            await ref.read(authServiceProvider).logout();
                            ref.invalidate(currentUserProvider);
                          },
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    // Motivational Quote
                    Container(
                    padding: const EdgeInsets.all(16),
                    // height: 105,
                    // width: 380,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Color.fromRGBO(158, 44, 152, 1),
                        width: 4.0,
                      ),
                      color: Color.fromRGBO(53, 21, 55, 1),
                      borderRadius: BorderRadius.circular(255),

                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.all(4.0),
                            child: Column(
                            children: [
                              Text(
                                _boringQuote,
                                style: const TextStyle(
                                  fontStyle: FontStyle.normal,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 28,
                                  color: Color.fromRGBO(244, 244, 244, 1)
                                ),
                              ),
                              Text(
                                _boringQuote2,
                                style: const TextStyle(
                                  fontStyle: FontStyle.normal,
                                  fontSize: 16,
                                  color: Color.fromRGBO(244, 244, 244, 1)
                                ),
                              ),
                            ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    ),

                    const SizedBox(height: 24),

                    // Pinned project section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Pinned board:',
                          style: TextStyle(
                            fontWeight: FontWeight.w400,
                            fontSize: 24,
                            color: Color.fromRGBO(230, 230, 230, 1),
                            // fontFamily:
                          ),
                        ),
                      ],
                    ),


                    const SizedBox(height: 4),

                    pinnedProject.when(
                        data: (project){
                          if (project == null) {
                            return Card(
                              color: const Color.fromRGBO(49, 42, 51, 1),
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'No pinned project',
                                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      'Create a project to get started',
                                      style: TextStyle(color: Colors.grey),
                                    )
                                  ],
                                ),
                              ),
                            );
                          }

                          return _buildProjectCard(ref, project, 0, isPinned: true);
                    },
                        error: (error, stackTrace) => Card(
                          color: const Color.fromRGBO(49, 42, 51, 1),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Text(
                              'Error loading pinned project: $error',
                              style: const TextStyle(color: Colors.red),
                            )
                          ),
                        ),
                        loading: () => const SizedBox(
                          height: 80,
                          child: Center(child: CircularProgressIndicator()),
                        )
                    ),

                    const SizedBox(height: 16),

                    // Today's tasks header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Today\'s deadlines:',
                          style: TextStyle(
                            fontWeight: FontWeight.w400,
                            fontSize: 24,
                            color: Color.fromRGBO(230, 230, 230, 1),
                            // fontFamily:
                          ),
                        ),
                        taskStats.when(
                          data: (stats) => Text(
                            '${stats.completed}/${stats.total} completed',
                            style: const TextStyle(color: Colors.grey),
                          ),
                          loading: () => const SizedBox.shrink(),
                          error: (_, __) => const SizedBox.shrink(),
                        )
                      ],
                    ),


                    const SizedBox(height: 4),

                    // today's tasks list
                    Container(
                      constraints: BoxConstraints(
                        maxHeight: 250
                      ),
                      child: SizedBox(
                        // height: 250,
                        child: todayTasks.when(
                          data: (tasks) {
                            if (tasks.isEmpty) {
                              return const Center(
                                child: Text(
                                  'No tasks for today',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              );
                            }

                            return ListView.builder(
                              shrinkWrap: true,
                              itemCount: tasks.length,
                              itemBuilder: (context, index) {
                                final task = tasks[index];
                                final timeFormatter = DateFormat('HH:mm');
                                final startTime = timeFormatter.format(task.dateStart);
                                final endTime = timeFormatter.format(task.dateEnd);

                                return Card(
                                  color: Color.fromRGBO(16, 10, 18, 1),
                                  margin: const EdgeInsets.only(bottom: 8),
                                  child: ListTile(
                                    shape: RoundedRectangleBorder(side: BorderSide(
                                      color: Color.fromRGBO(228, 59, 217, 1),
                                      width: 2,
                                      strokeAlign: -1.0
                                    ),
                                      borderRadius: BorderRadius.circular(255.0)
                                    ),
                                    tileColor: Color.fromRGBO(49, 42, 51, 1), //Color.fromARGB(1, 56, 48, 58),
                                    leading: Checkbox(value: task.isCompleted, onChanged: (value) async {
                                      // Update task completion status
                                      final taskRepository = ref.read(taskRepositoryProvider);
                                      await taskRepository.markTaskAsCompleted(task.id, value ?? false,);
                                      ref.invalidate(todayTasksProvider);
                                    },),
                                    title: Text(
                                      task.title,
                                      style: TextStyle(
                                        color: Color.fromRGBO(212, 212, 212, 1),
                                        fontWeight: FontWeight.bold,
                                        decoration: task.isCompleted
                                            ? TextDecoration.lineThrough
                                            : null,
                                      ),
                                    ),
                                    subtitle: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        if (task.description != null)
                                          Text(
                                              task.description!
                                          ),
                                        Text('$startTime - $endTime'),
                                      ],
                                    ),
                                    trailing: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _getPriorityColor(task.priority),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        task.priority.toString().split('.').last,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                          loading: () => const Center(child: CircularProgressIndicator()),
                          error: (error, stackTrace) => Center(
                            child: Text('Error loading tasks: $error'),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // // Progress display
                    // taskStats.when(
                    //   data: (stats) => Row(
                    //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    //     children: [
                    //       ProgressCircle(
                    //         percent: stats.percentage,
                    //         size: 96,
                    //         progressColor: Colors.grey,
                    //         backgroundColor: Colors.white60,
                    //         strokeWidth: 12,
                    //         percentTextStyle: const TextStyle(
                    //           fontSize: 20,
                    //           color: Colors.black,
                    //         ),
                    //       ),
                    //       SizedBox(
                    //         width: 200,
                    //         child: Text(
                    //           softWrap: true,
                    //           'You are ${stats.percentage.round()}% done with today\'s tasks!\nKeep going!',
                    //           style: const TextStyle(
                    //             fontSize: 20,
                    //             color: Colors.black,
                    //           ),
                    //         ),
                    //       )
                    //     ],
                    //   ),
                    //   loading: () => const SizedBox.shrink(),
                    //   error: (_, __) => const SizedBox.shrink(),
                    // ),

                    const SizedBox(height: 16),

                    // All projects section
                    const Text(
                      'Your Projects',
                      style: TextStyle(
                        fontWeight: FontWeight.w400,
                        fontSize: 24,
                        color: Color.fromRGBO(230, 230, 230, 1),
                      )
                    ),

                    const SizedBox(height: 8),

                    SizedBox(
                      height: 160,
                      child: allProjects.when(
                          data: (projects) {
                            if (projects.isEmpty) {
                              return const Center(
                                child: Text(
                                  'No projects yet, Create you first project!',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              );
                            }

                            return ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: projects.length,
                              itemBuilder: (context, index) {
                                final project = projects[index];
                                return Container(
                                  width: 200,
                                  margin: const EdgeInsets.only(right: 12),
                                  child: _buildProjectCard(ref, project, index, isPinned: false),
                                );
                              },
                            );
                          },
                        loading: () => const Center(child: CircularProgressIndicator()),
                        error: (error, stackTrace) => Center(
                          child: Text(
                            'Error loading projects: $error',
                            style: const TextStyle(color: Colors.red),
                          ),
                        ),
                      )
                    ),

                    // Dodatkowa przestrzeń na dole
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      loading: () => const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      ),
      error: (error, stackTrace) => Scaffold(
        body: Center(
          child: Text('Error: $error'),
        ),
      ),
    );
  }

  Widget _buildProjectCard(WidgetRef ref, projectRoom, int index, {required bool isPinned}) {

    final borderColour = [
      Color.fromRGBO(141, 202, 255, 1),
      Color.fromRGBO(96, 220, 119, 1),
      Color.fromRGBO(240, 110, 110, 1)
    ];

    return Consumer(
      builder: (context, ref, child) {
        final completionAsync = ref.watch(projectCompletionProvider(projectRoom.id));

        return Card(
          color: const Color.fromRGBO(49, 42, 51, 1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: isPinned
                  ? const Color.fromRGBO(255, 236, 126, 1)
                  : borderColour[index % 4],
              width: 2,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        projectRoom.title,
                        style: const TextStyle(
                          color: Color.fromRGBO(230, 230, 230, 1),
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (isPinned)
                      const Icon(
                        Icons.push_pin,
                        color: Color.fromRGBO(158, 44, 152, 1),
                        size: 20,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                if (projectRoom.description != null)
                  Text(
                    projectRoom.description!,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 14,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                const SizedBox(height: 12),
                completionAsync.when(
                  data: (completion) => Column(
                    children: [
                      LinearProgressIndicator(
                        value: completion / 100,
                        minHeight: 8,
                        backgroundColor: const Color.fromRGBO(53, 21, 55, 1),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          Color.fromRGBO(158, 44, 152, 1),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            '${projectRoom.tasks.length} tasks',
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            '${completion.round()}% complete',
                            style: const TextStyle(
                              color: Color.fromRGBO(158, 44, 152, 1),
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  loading: () => const LinearProgressIndicator(),
                  error: (_, __) => const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Color _getPriorityColor(TaskPriority priority) {
    switch(priority) {
      case TaskPriority.high:
        return Colors.red;
      case TaskPriority.low:
        return Colors.orange;
      case TaskPriority.medium:
        return Colors.green;
    }
  }
}