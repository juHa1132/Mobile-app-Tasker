import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tasker_ai/models/project_room.dart';
import 'package:tasker_ai/providers/project_room_providers.dart';
import 'package:tasker_ai/providers/task_providers.dart';
import 'package:tasker_ai/repositories/repository_providers.dart';
import 'package:intl/intl.dart';
import 'package:tasker_ai/models/task.dart';
import 'package:tasker_ai/views/projectRoom/project_room.dart';

class TasksScreen extends ConsumerStatefulWidget {
  const TasksScreen({super.key});

  @override
  ConsumerState<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends ConsumerState<TasksScreen> {
  String _selectedView =
      "Project Rooms"; //wybrany widok tasks lub projects rooms, domyślnie project rooms
  List<ProjectRoom>? _allProjects; //orginalne tablice
  List<Task>? _allTasks;

  List<ProjectRoom>? _projects; //kopie
  List<Task>? _tasks;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final projectsAsync = await ref.read(userProjectRoomsProvider.future);
    final tasksAsync = await ref.read(allTasksProvider.future);

    setState(() {
      _allProjects = projectsAsync;
      _projects = _allProjects;
      _allTasks = tasksAsync;
      _tasks = _allTasks;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_projects == null || _tasks == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              _buildSearchBar(),
              SizedBox(height: 10),
              _buildToggleButtons(),
              SizedBox(height: 10),
              Expanded(
                child:
                    _selectedView == 'Project Rooms'
                        ? _buildBoardGrid()
                        : _buildTaskList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  //search bar
  Widget _buildSearchBar() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            style: TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText:
                  _selectedView == 'Project Rooms'
                      ? "Let's find your board..."
                      : "Let's find your task...",
              hintStyle: TextStyle(color: Colors.white70),
              prefixIcon: Icon(Icons.search, color: Colors.white70),
              filled: true,
              fillColor: Colors.white12,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: searchItem,
          ),
        ),
        SizedBox(width: 10),
        CircleAvatar(
          backgroundColor: Colors.white12,
          child: Icon(Icons.tune, color: Colors.white70),
        ),
      ],
    );
  }

  //funkcja przeszukująca listy _allProjects oraz _allTasks
  void searchItem(String query) {
    if (_selectedView == 'Project Rooms' && _allProjects != null) {
      final suggestions =
          _allProjects!.where((project) {
            final projectTitle = project.title.toLowerCase();
            final input = query.toLowerCase();

            return projectTitle.contains(input);
          }).toList();

      setState(() => _projects = suggestions);
    } else if (_selectedView == "Tasks" && _allTasks != null) {
      final suggestions =
          _allTasks!.where((task) {
            final taskTitle = task.title.toLowerCase();
            final input = query.toLowerCase();

            return taskTitle.contains(input);
          }).toList();

      setState(() => _tasks = suggestions);
    }
  }

  Widget _buildToggleButtons() {
    return Row(
      children: [
        _buildTag(
          'Project Rooms',
          isSelected: _selectedView == 'Project Rooms' ? true : false,
        ),
        SizedBox(width: 8),
        _buildTag('Tasks', isSelected: _selectedView == 'Tasks' ? true : false),
      ],
    );
  }

  Widget _buildTag(String label, {bool isSelected = false}) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedView = label;
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.purple : Colors.white10,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(label, style: TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildTaskList() {
    if (_tasks!.isEmpty) {
      return const Center(
        child: Text(
          'No tasks yet, Create you first task!',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    //all tasks list
    return ListView.builder(
      shrinkWrap: true,
      itemCount: _tasks!.length,
      itemBuilder: (context, index) {
        final task = _tasks![index];
        final timeFormatter = DateFormat('HH:mm');
        final startTime = timeFormatter.format(task.dateStart);
        final endTime = timeFormatter.format(task.dateEnd);

        return Card(
          shadowColor: Colors.transparent,
          color: Colors.transparent,
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            shape: RoundedRectangleBorder(
              side: BorderSide(
                color: Color.fromRGBO(228, 59, 217, 1),
                width: 2,
                strokeAlign: -1.0,
              ),
              borderRadius: BorderRadius.circular(255.0),
            ),
            tileColor: Color.fromRGBO(49, 42, 51, 1),
            //Color.fromARGB(1, 56, 48, 58),
            leading: Checkbox(
              value: task.isCompleted,
              onChanged: (value) async {
                // Update task completion status
                final taskRepository = ref.read(taskRepositoryProvider);
                await taskRepository.markTaskAsCompleted(task.id, value ?? false);

                // Invalidate task providers
                ref.invalidate(allTasksProvider);
                ref.invalidate(todayTasksProvider);

                // Force UI refresh for project rooms
                ref.read(projectRoomUiRefreshProvider.notifier).state++;

                if (task.projectId != null) {
                  ref.invalidate(projectCompletionProvider(task.projectId!));
                }

                // Reload data
                await _loadData();
              },
            ),
            title: Text(
              task.title,
              style: TextStyle(
                color: Color.fromRGBO(212, 212, 212, 1),
                fontWeight: FontWeight.bold,
                decoration:
                    task.isCompleted ? TextDecoration.lineThrough : null,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (task.description != null)
                  Text(
                    task.description!,
                    style: TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                Text(
                  '$startTime - $endTime',
                  style: TextStyle(color: Colors.grey, fontSize: 14),
                ),
              ],
            ),
            trailing: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _getPriorityColor(task.priority),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                task.priority.toString().split('.').last,
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
          ),
        );
      },
    );
  }

  Color _getPriorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return Colors.red;
      case TaskPriority.low:
        return Colors.orange;
      case TaskPriority.medium:
        return Colors.green;
      // fallback
    }
  }

  Widget _buildBoardGrid() {
    if (_projects!.isEmpty) {
      return const Center(
        child: Text(
          'No projects yet, Create you first project!',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1.1,
      ),
      itemCount: _projects!.length,
      itemBuilder: (context, index) {
        final project = _projects![index];
        return Container(child: _buildProjectCard(ref, project, index));
      },
    );
  }

  Widget _buildProjectCard(WidgetRef ref, projectRoom, int index) {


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

    return Consumer(
      builder: (context, ref, child) {
        final completionAsync = ref.watch(
          projectCompletionProvider(projectRoom.id),
        );

        return InkWell(
          onTap: () {Navigator.push(context,
            MaterialPageRoute(
              builder: (context) => PartyTasksScreen(project: projectRoom, index: index), // Twój nowy ekran
            ));},
          child: Card(
            color: const Color.fromRGBO(49, 42, 51, 1),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: borderColour[index % 5], width: 2),
            ),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: LinearGradient(
                  colors: [
                    gradientColour[index % 5],
                    Color.fromRGBO(53, 21, 55, 1),
                  ],
                  begin: Alignment.bottomLeft,
                  end: Alignment.topRight,
                  tileMode: TileMode.clamp,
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
                            maxLines: 1,
                            style: const TextStyle(
                              color: Color.fromRGBO(232, 232, 232, 1),
                              fontSize: 20,
                              fontWeight: FontWeight.w400,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (projectRoom.description != null)
                      Container(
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
                    completionAsync.when(
                      data:
                          (completion) => Column(
                            children: [
                              LinearProgressIndicator(
                                value: completion / 100,
                                minHeight: 8,
                                backgroundColor: const Color.fromRGBO(
                                  53,
                                  21,
                                  55,
                                  1,
                                ),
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
                                      fontSize: 10,
                                    ),
                                  ),
                                  Text(
                                    '${completion.round()}% complete',
                                    style: const TextStyle(
                                      color: Color.fromRGBO(158, 44, 152, 1),
                                      fontSize: 10,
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
            ),
          ),
        );
      },
    );
  }
}

//
