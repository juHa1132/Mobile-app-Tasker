import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tasker_ai/models/project_room.dart';
import 'package:tasker_ai/models/task.dart';
import 'package:tasker_ai/providers/project_room_providers.dart';
import 'package:tasker_ai/providers/task_providers.dart';
import 'package:tasker_ai/repositories/repository_providers.dart';
import 'package:tasker_ai/views/add/add_screen.dart';
import 'package:tasker_ai/views/components/editable_tite.dart';
import 'package:tasker_ai/views/edit/edit_task.dart';

class PartyTasksScreen extends ConsumerStatefulWidget {
  late ProjectRoom project;
  final int index;

  PartyTasksScreen({
    super.key,
    required this.project,
    required this.index,
  });

  @override
  ConsumerState<PartyTasksScreen> createState() => _PartyTasksScreenState();
}

class _PartyTasksScreenState extends ConsumerState<PartyTasksScreen> {
  List<Task>? _allTasks;
  List<Task>? _tasks;
  List<Task>? _completedTasks;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final projectRoomRepository = ref.read(projectRoomRepositoryProvider);
    final ProjectRoom? projectRoom = await projectRoomRepository
        .getProjectRoomById(widget.project.id);

    setState(() {
      _allTasks = projectRoom!.tasks;
      _tasks = _allTasks!.where((t) => !t.isCompleted).toList();
      _completedTasks = _allTasks!.where((t) => t.isCompleted).toList();
    });
  }

  void _toggleTask(Task task, bool value) async {
    // Get same repository used in other screens
    final taskRepository = ref.read(taskRepositoryProvider);
    await taskRepository.markTaskAsCompleted(task.id, value);

    // Notify the app that tasks have changed - same as other screens
    ref.read(appStateProvider.notifier).incrementTasksVersion();

    // Invalidate ALL the same providers as other screens
    ref.invalidate(todayTasksProvider);
    ref.invalidate(todayTasksStatsProvider);
    ref.invalidate(allTasksProvider);

    // Also invalidate specific project providers
    ref.invalidate(userProjectRoomsProvider);
    ref.invalidate(pinnedProjectRoomProvider);

    // Reload data
    await _loadData();

    // Force UI refresh
    setState(() {});
  }

  Widget _buildTaskCard(Task task, bool isCompleted) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 6),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors:
              isCompleted
                  ? [
                    Colors.green.withOpacity(0.2),
                    Colors.green.withOpacity(0.1),
                  ]
                  : [Colors.purple.withOpacity(0.3), Colors.black12],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCompleted ? Colors.green : Colors.purpleAccent,
          width: 1.5,
        ),
      ),
      child: ListTile(
        leading: Checkbox(
          value: task.isCompleted,
          onChanged: (val) => _toggleTask(task, val ?? false),
        ),
        title: Text(
          task.title,
          style: TextStyle(
            color: isCompleted ? Colors.grey : Colors.white,
            decoration:
                isCompleted ? TextDecoration.lineThrough : TextDecoration.none,
          ),
        ),
        subtitle: Text(
          // "Due: ${DateFormat('dd.MM.yyyy').format(task.dueDate)}",
          "Due: 5:05:2025",
          style: TextStyle(color: isCompleted ? Colors.grey : Colors.white70),
        ),
        onTap: () async {
          await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => EditTaskScreen(task: task),
            ),
          );

          _loadData();
          setState(() {

          });
        },
      ),
    );
  }

  Future<void> _deleteProject() async {
    // Pokaż dialog i poczekaj na wynik (true = potwierdza usunięcie)
    final bool? shouldDelete = await showDialog<bool>(
      context: context,
      barrierDismissible: false, // nie zamkniesz dialogu klikając na tło
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.grey[800],
          title: const Text('Confirm', style: TextStyle(color: Colors.white)),
          content: const Text('Do you want to delete Project Room?',  style: TextStyle(color: Colors.white)),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel',  style: TextStyle(color: Colors.orange)),
              onPressed: () {
                Navigator.of(context).pop(false); // zwróć false
              },
            ),
            TextButton(
              child: const Text('Delete',  style: TextStyle(color: Colors.red)),
              onPressed: () {
                Navigator.of(context).pop(true); // zwróć true
              },
            ),
          ],
        );
      },
    );

    // Jeśli użytkownik potwierdził (true), wykonaj usunięcie
    if (shouldDelete == true) {
      try {
        // tu wrzuć swoją logikę usuwania, np.:
        final taskRepository = ref.read(projectRoomRepositoryProvider);
        await taskRepository.deleteProjectRoom(widget.project.id);

        ref.read(appStateProvider.notifier).incrementProjectRoomsVersion();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Task was deleted!'),
              backgroundColor: Colors.blue,
            ),
          );
          Navigator.of(context).pop();
        }

      } catch (e) {
        // obsłuż błąd usuwania
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error while deleteing: $e')),
        );
      }
    }
  }

  Future<void> _addNewTask(BuildContext context, ProjectRoom project) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => AddScreen(projectRoom: project),
        fullscreenDialog: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // final gradientColour = [
    //   Color.fromRGBO(91, 60, 56, 1), // yellow
    //   Color.fromRGBO(53, 47, 91, 1), // blue
    //   Color.fromRGBO(64, 61, 69, 1), // green
    //   Color.fromRGBO(93, 67, 94, 1), // white
    //   Color.fromRGBO(89, 38, 65, 1), // red
    // ];

    final gradientColour = [
      Colors.yellow, // yellow
      Colors.blueAccent, // blue
      Colors.green, // green
      Colors.white, // white
      Colors.redAccent, // red
    ];

    return Scaffold(
      backgroundColor: Colors.black,

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: ListView(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  icon: Icon(Icons.arrow_back, color: Colors.white),

                  onPressed: () {
                    Navigator.pop(context); // wróć do poprzedniego ekranu
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    colors: [
                      Colors.deepPurple,
                      gradientColour[widget.index % 5],
                    ],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Text(
                    //   widget.project.title,
                    //   style: TextStyle(
                    //     fontSize: 22,
                    //     fontWeight: FontWeight.bold,
                    //     color: Colors.white,
                    //   ),
                    // ),
                    SimpleEditableTitle(title: widget.project.title, onChanged: (newTitle) async{
                      final projectRoomRespository = ref.read(projectRoomRepositoryProvider);
                      final updated = widget.project.copyWith(title: newTitle);
                      await projectRoomRespository.updateProjectRoom(updated);

                      setState(() {
                        widget.project = updated;
                      });

                      ref.read(appStateProvider.notifier).incrementProjectRoomsVersion();
                      // ref.invalidate(projectRoomRepositoryProvider);


                    }),
                    SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: SimpleEditableTitle(title: widget.project.description ?? '', onChanged: (newDescription) async{
                        final projectRoomRespository = ref.read(projectRoomRepositoryProvider);
                        final updated = widget.project.copyWith(description: newDescription);
                        await projectRoomRespository.updateProjectRoom(updated);

                        setState(() {
                          widget.project = updated;
                        });

                        ref.read(appStateProvider.notifier).incrementProjectRoomsVersion();

                        // ref.invalidate(projectRoomRepositoryProvider);

                        // _loadData();
                      },
                      style: const TextStyle(fontSize: 12, color: Colors.white),),


                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // Avatars placeholder
              // Row(
              //   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              //   children: List.generate(
              //     6,
              //     (index) => const CircleAvatar(
              //       radius: 20,
              //       backgroundColor: Colors.grey,
              //     ),
              //   ),
              // ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  icon: Icon(Icons.add, color: Colors.orange, size: 16),
                  label: Text(
                    'Add new Tasks',
                    style: TextStyle(color: Colors.orange, fontSize: 16),
                  ),
                  onPressed: () async {
                    await _addNewTask(context, widget.project);

                    _loadData();
                    setState(() {

                    });
                  },
                  style: TextButton.styleFrom(
                    // usuń padding jeśli chcesz mniejszy przycisk
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  ),
                ),
              ),
              const Text("ToDo", style: TextStyle(color: Colors.white)),
              const SizedBox(height: 8),
              if (_tasks != null)
                ..._tasks!.map((task) => _buildTaskCard(task, false)),
              const SizedBox(height: 16),
              const Text("Completed", style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 8),
              if (_completedTasks != null)
                ..._completedTasks!.map((task) => _buildTaskCard(task, true)),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  icon: Icon(Icons.delete, color: Colors.orange, size: 16),
                  label: Text(
                    'Delete Project Room',
                    style: TextStyle(color: Colors.orange, fontSize: 16),
                  ),
                  onPressed: () {
                    _deleteProject();
                  },
                  style: TextButton.styleFrom(
                    // usuń padding jeśli chcesz mniejszy przycisk
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  ),
                ),
              ),

            ],
          ),
        ),
      ),
    );
  }
}
