import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:tasker_ai/models/task.dart';
import 'package:tasker_ai/providers/project_room_providers.dart';
import 'package:tasker_ai/providers/task_providers.dart';
import 'package:tasker_ai/repositories/repository_providers.dart';
import 'package:tasker_ai/views/edit/edit_task.dart';
import 'package:tasker_ai/views/projectRoom/project_room.dart';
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
          backgroundColor: Colors.transparent,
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
                        
                        //Image.asset('assets/background/background.png'),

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
                                maxLines: 1,
                                _boringQuote,
                                style: const TextStyle(
                                  fontStyle: FontStyle.normal,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 26,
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
                                  shadowColor: Colors.transparent,
                                  // color: Color.fromRGBO(16, 10, 18, 1),
                                  color: Colors.transparent,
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
                                      await taskRepository.markTaskAsCompleted(task.id, value ?? false);

                                      // Notify the app that tasks have changed
                                      ref.read(appStateProvider.notifier).incrementTasksVersion();

                                      // Also invalidate the specific task providers to refresh UI
                                      ref.invalidate(todayTasksProvider);
                                      ref.invalidate(todayTasksStatsProvider);
                                    },
                                    ),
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
                                              task.description!,
                                            style: TextStyle(
                                              color: Colors.grey,
                                              fontSize: 14,
                                            ),
                                          ),
                                        Text(
                                            '$startTime - $endTime',
                                          style: TextStyle(
                                            color: Colors.grey,
                                            fontSize: 14,
                                          ),
                                        ),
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
                                    onTap: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (context) => EditTaskScreen(task: task),
                                        ),
                                      );
                                    },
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
                      height: 170,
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
                    const SizedBox(height: 52),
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
      Color.fromRGBO(255, 236, 126, 1), // yellow
      Color.fromRGBO(131, 197, 253, 1), // blue
      Color.fromRGBO(108, 218, 125, 1), // green
      Color.fromRGBO(255, 255, 255, 1), // white
      Color.fromRGBO(240, 110, 110, 1), // red
    ];

    final gradientColour = [
      Color.fromRGBO(91, 60, 56, 1), // yellow
      Color.fromRGBO(53, 47, 91, 1), // blue
      Color.fromRGBO(64, 61, 69, 1), // green
      Color.fromRGBO(93, 67, 94, 1), // white
      Color.fromRGBO(89, 38, 65, 1), // red
    ];

    final completionPercentage = ref.watch(projectCompletionProvider(projectRoom));

    return Consumer(
      builder: (context, ref, child) {

        return GestureDetector(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => PartyTasksScreen(
                  project: projectRoom,
                  index: index,
                ),
              ),
            );
          },
          child: Card(
            color: const Color.fromRGBO(49, 42, 51, 1),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: borderColour[index % 5],
                width: 2,
              ),
            ),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: LinearGradient(
                  colors:[gradientColour[index % 5], Color.fromRGBO(53, 21, 55, 1)],
                  begin: Alignment.bottomLeft,
                  end: Alignment.topRight,
                  tileMode: TileMode.clamp,
                )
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
                            maxLines: 1,
                            style: const TextStyle(
                              color: Color.fromRGBO(232, 232, 232, 1),
                              fontSize: 20,
                              fontWeight: FontWeight.w400,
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
                      SizedBox(
                        height: 42,
                        child: Text(
                          projectRoom.description!,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 14,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),

                    if (projectRoom.description == null)
                      const SizedBox(height: 42),

                    const SizedBox(height: 12),
                    Column(
                      children: [
                        LinearProgressIndicator(
                          value: completionPercentage / 100,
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
                              '${completionPercentage.round()}% complete',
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
                  ],
                ),
              ),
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