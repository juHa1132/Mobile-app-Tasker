import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tasker_ai/models/project_room.dart';
import 'package:tasker_ai/models/task.dart';
import 'package:tasker_ai/models/recurrence.dart';
import 'package:tasker_ai/models/remainder_settings.dart';
import 'package:tasker_ai/providers/project_room_providers.dart';
import 'package:tasker_ai/repositories/implementations/drift/repository_providers.dart';
import 'package:tasker_ai/services/auth_service.dart';
import 'package:tasker_ai/providers/task_providers.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';

class AddScreen extends ConsumerStatefulWidget {
  final ProjectRoom? projectRoom; //to jest przekazany tytuł projec Room, jesli zostal przekazany tzn ze
  //add task jest wywolywany z poziomu project rooma

  const AddScreen({Key? key, this.projectRoom}) : super(key: key);

  @override
  ConsumerState<AddScreen> createState() => _AddScreenState();
}

class _AddScreenState extends ConsumerState<AddScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _uuid = const Uuid();

  DateTime selectedDateStart = DateTime.now();
  DateTime selectedDateEnd = DateTime.now();
  TimeOfDay startTime = TimeOfDay.now();
  TimeOfDay endTime = TimeOfDay(
    hour: DateTime.now().hour + 1,
    minute: DateTime.now().minute,
  );

  TaskPriority selectedPriority = TaskPriority.medium;
  RecurrenceType selectedRecurrence = RecurrenceType.noRecurrence;
  List<String> tags = [];
  List<RemainderSettings> reminders = [];
  ProjectRoom? selectedProjectRoom;
  String? selectedPerson = 'Maciek';
  bool isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Widget _buildTextField(String hint, TextEditingController controller) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        // color: Colors.grey[800],
        color: Color.fromRGBO(84, 65, 86, 1),
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: Color.fromRGBO(196, 196, 196, 1)),
      ),
      child: TextField(
        controller: controller,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.grey[400]),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 16,
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 16),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 20),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownField(String text, {VoidCallback? onTap}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: Color.fromRGBO(1, 11, 22, 1),
                borderRadius: BorderRadius.circular(100),
                border: Border.all(color: Color.fromRGBO(149, 42, 143, 1)),
              ),
              child: Text(text, style: const TextStyle(color: Colors.white)),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Color.fromRGBO(84, 65, 86, 1),
                borderRadius: BorderRadius.circular(100),
                border: Border.all(color: Color.fromRGBO(255, 236, 126, 1)),
              ),
              child: Container(
                child: const Icon(
                  Icons.arrow_drop_down,
                  color: Colors.white,
                  size: 32,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTagField() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: Color.fromRGBO(1, 11, 22, 1),
                borderRadius: BorderRadius.circular(100),
                border: Border.all(color: Color.fromRGBO(149, 42, 143, 1)),
              ),
              child: Text(
                tags.isEmpty ? "Tags" : tags.join(", "),
                style: TextStyle(
                  color: tags.isEmpty ? Colors.grey[400] : Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: _showTagDialog,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Color.fromRGBO(84, 65, 86, 1),
                borderRadius: BorderRadius.circular(100),
                border: Border.all(color: Color.fromRGBO(255, 236, 126, 1)),
              ),
              child: const Icon(
                Icons.arrow_drop_down,
                color: Colors.white,
                size: 32,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriorityField() {
    String priorityText = '${selectedPriority.toString().split('.').last}';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: Color.fromRGBO(1, 11, 22, 1),
                borderRadius: BorderRadius.circular(100),
                border: Border.all(color: Color.fromRGBO(149, 42, 143, 1)),
              ),
              child: Text(
                'Priority',
                style: TextStyle(color: Colors.grey[400]),
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: _showPriorityDialog,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Color.fromRGBO(84, 65, 86, 1),
                borderRadius: BorderRadius.circular(100),
                border: Border.all(color: Color.fromRGBO(255, 236, 126, 1)),
              ),
              child: const Icon(
                Icons.arrow_drop_down,
                color: Colors.white,
                size: 32,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReminderField() {
    List<String> reminderTexts = [];
    for (var reminder in reminders) {
      if (reminder.timeBeforeInMinutes < 60) {
        reminderTexts.add('${reminder.timeBeforeInMinutes} minutes');
      } else if (reminder.timeBeforeInMinutes < 1440) {
        int hours = reminder.timeBeforeInMinutes ~/ 60;
        reminderTexts.add('$hours hour${hours > 1 ? 's' : ''}');
      } else {
        int days = reminder.timeBeforeInMinutes ~/ 1440;
        reminderTexts.add('$days day${days > 1 ? 's' : ''}');
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: Color.fromRGBO(1, 11, 22, 1),
                borderRadius: BorderRadius.circular(100),
                border: Border.all(color: Color.fromRGBO(149, 42, 143, 1)),
              ),
              child: Text(
                reminders.isEmpty ? "Reminder" : reminderTexts.join(", "),
                style: TextStyle(
                  color: reminders.isEmpty ? Colors.grey[400] : Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: _showReminderDialog,
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Color.fromRGBO(84, 65, 86, 1),
                borderRadius: BorderRadius.circular(100),
                border: Border.all(color: Color.fromRGBO(255, 236, 126, 1)),
              ),
              child: const Icon(
                Icons.arrow_drop_down,
                color: Colors.white,
                size: 32,
              ),
            ),
          ),
        ],
      ),
    );
  }

  //funkcja pokazująca dialog dostępnych project roomów i aktualizująca selectedRoom
  Future<void> _selectProjectRoom() async {
    final projectRooms = await ref.read(userProjectRoomsProvider.future);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20)),
            side: BorderSide(color: Color.fromRGBO(196, 196, 196, 1)),
          ),
          backgroundColor: Color.fromRGBO(1, 11, 22, 1),

          title: const Text(
            "Select project",
            style: const TextStyle(color: Colors.white),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: projectRooms.length,
              itemBuilder: (context, index) {
                final room = projectRooms[index];
                return ListTile(
                  title: Text(
                    room.title,
                    style: const TextStyle(color: Colors.white),
                  ),
                  onTap: () {
                    setState(() {
                      selectedProjectRoom = room;
                    });
                    Navigator.pop(context); // zamyka dialog
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                "Anuluj",
                style: TextStyle(color: Color.fromRGBO(149, 42, 143, 1)),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showTagDialog() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(18)),
              side: BorderSide(color: Color.fromRGBO(196, 196, 196, 1)),
            ),
            backgroundColor: Color.fromRGBO(1, 11, 22, 1),
            title: const Text(
              'Add Tags',
              style: TextStyle(color: Colors.white),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Wrap(
                  spacing: 8,
                  children:
                      ['Party', 'Social', 'Work', 'Personal', 'Important'].map((
                        tag,
                      ) {
                        bool isSelected = tags.contains(tag);
                        return FilterChip(
                          label: Text(tag),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                tags.add(tag);
                              } else {
                                tags.remove(tag);
                              }
                            });
                          },
                          selectedColor: Color.fromRGBO(149, 42, 143, 1),
                          checkmarkColor: Colors.black,
                        );
                      }).toList(),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Done',
                  style: TextStyle(color: Color.fromRGBO(149, 42, 143, 1)),
                ),
              ),
            ],
          ),
    );
  }

  void _showPriorityDialog() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(18)),
              side: BorderSide(color: Color.fromRGBO(196, 196, 196, 1)),
            ),
            backgroundColor: Color.fromRGBO(1, 11, 22, 1),
            title: const Text(
              'Select Priority',
              style: TextStyle(color: Colors.white),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children:
                  TaskPriority.values.map((priority) {
                    return ListTile(
                      title: Text(
                        priority.toString().split('.').last.toUpperCase(),
                        style: const TextStyle(color: Colors.white),
                      ),
                      leading: Icon(
                        Icons.flag,
                        color: _getPriorityColor(priority),
                      ),
                      onTap: () {
                        setState(() => selectedPriority = priority);
                        Navigator.pop(context);
                      },
                    );
                  }).toList(),
            ),
          ),
    );
  }

  void _showReminderDialog() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(18)),
              side: BorderSide(color: Color.fromRGBO(196, 196, 196, 1)),
            ),
            backgroundColor: Color.fromRGBO(1, 11, 22, 1),
            title: const Text(
              'Add Reminder',
              style: TextStyle(color: Colors.white),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  title: const Text(
                    '5 minutes before',
                    style: TextStyle(color: Colors.white),
                  ),
                  onTap: () {
                    setState(() {
                      reminders.add(RemainderSettings(timeBeforeInMinutes: 5));
                    });
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  title: const Text(
                    '15 minutes before',
                    style: TextStyle(color: Colors.white),
                  ),
                  onTap: () {
                    setState(() {
                      reminders.add(RemainderSettings(timeBeforeInMinutes: 15));
                    });
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  title: const Text(
                    '1 hour before',
                    style: TextStyle(color: Colors.white),
                  ),
                  onTap: () {
                    setState(() {
                      reminders.add(RemainderSettings(timeBeforeInMinutes: 60));
                    });
                    Navigator.pop(context);
                  },
                ),
                ListTile(
                  title: const Text(
                    '2 hours before',
                    style: TextStyle(color: Colors.white),
                  ),
                  onTap: () {
                    setState(() {
                      reminders.add(
                        RemainderSettings(timeBeforeInMinutes: 120),
                      );
                    });
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
    );
  }

  Future<void> _selectDate(bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStartDate ? selectedDateStart : selectedDateEnd,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color.fromRGBO(149, 42, 143, 1),
              surface: Color.fromRGBO(1, 11, 22, 1),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isStartDate) {
          selectedDateStart = picked;
        } else {
          selectedDateEnd = picked;
        }
      });
    }
  }

  Future<void> _selectTime(bool isStartTime) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: isStartTime ? startTime : endTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color.fromRGBO(149, 42, 143, 1),
              surface: Color.fromRGBO(1, 11, 22, 1),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isStartTime) {
          startTime = picked;
        } else {
          endTime = picked;
        }
      });
    }
  }

  Color _getPriorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return Colors.red;
      case TaskPriority.medium:
        return Colors.orange;
      case TaskPriority.low:
        return Colors.green;
    }
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd.MM.yyyy').format(date);
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  String _getWeekday(DateTime date) {
    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return weekdays[date.weekday - 1];
  }

  Future<void> _saveTask() async {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Task name is required'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final currentUser = await ref.read(currentUserProvider.future);
      if (currentUser == null) {
        throw 'User not logged in';
      }

      // Create the user in the database if it doesn't exist
      final userRepository = ref.read(userRepositoryProvider);
      final existingUser = await userRepository.getUserById(currentUser.id);
      if (existingUser == null) {
        // Create the user in the database
        await userRepository.createUser(currentUser);
      }

      final startDateTime = DateTime(
        selectedDateStart.year,
        selectedDateStart.month,
        selectedDateStart.day,
        startTime.hour,
        startTime.minute,
      );

      final endDateTime = DateTime(
        selectedDateEnd.year,
        selectedDateEnd.month,
        selectedDateEnd.day,
        endTime.hour,
        endTime.minute,
      );

      final task = Task(
        id: _uuid.v4(),
        title: _titleController.text.trim(),
        description:
            _descriptionController.text.trim().isEmpty
                ? null
                : _descriptionController.text.trim(),
        isCompleted: false,
        category: ['General'],
        positionInCategory: 0,
        priority: selectedPriority,
        tag: tags,
        dateStart: startDateTime,
        dateEnd: endDateTime,
        recurrenceType: selectedRecurrence,
        recurrenceCustomType: null,
        remainderSettings: reminders,
        projectId: widget.projectRoom != null
            ? widget.projectRoom!.id
            : selectedProjectRoom?.id,
      );

      final taskRepository = ref.read(taskRepositoryProvider);
      await taskRepository.createTask(
        task,
        currentUser.id,
      ); // Pass the user ID here

      ref.read(taskUpdateNotifierProvider.notifier).state++;

      ref.read(appStateProvider.notifier).incrementTasksVersion();

      if (mounted) {
        // ScaffoldMessenger.of(context).showSnackBar(
        //   const SnackBar(
        //     content: Text('Task created successfully!'),
        //     backgroundColor: Colors.green,
        //   ),
        // );
        Navigator.of(context).pop();
        context.go('/home');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving task: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
        backgroundColor: Colors.grey[900],
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Add new task',
          style: TextStyle(color: Colors.white, fontSize: 24),
        ),
        actions: [
          TextButton(
            onPressed: isLoading ? null : _saveTask,
            child:
                isLoading
                    ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(Colors.orange),
                      ),
                    )
                    : const Text(
                      'Save',
                      style: TextStyle(
                        color: Color.fromRGBO(255, 236, 126, 1),
                        fontSize: 16,
                      ),
                    ),
          ),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/background/background.png',
              fit: BoxFit.fill,
            ),
          ),
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTextField('Task Name...', _titleController),
                _buildTextField('Description...', _descriptionController),

                widget.projectRoom != null ?
                    Opacity(
                      opacity: 0.4,
                      child: AbsorbPointer(
                        absorbing: true,
                        child: Column(
                            children: [_buildSectionHeader('Project-room', Icons.folder),
                                _buildDropdownField(
                                widget.projectRoom!.title,
                                onTap: () async {
                                  await _selectProjectRoom();
                                },
                              ),
                              _buildDropdownField(selectedPerson ?? 'Select Person'),
                            ]
                        ),
                      ),
                    ) : Column(
                    children: [_buildSectionHeader('Project-room', Icons.folder),
                      _buildDropdownField(
                        selectedProjectRoom?.title ?? 'Select Project',
                        onTap: () async {
                          await _selectProjectRoom();
                        },
                      ),
                      _buildDropdownField(selectedPerson ?? 'Select Person'),
                    ]
                ),

                _buildSectionHeader('Calendar', Icons.calendar_today),
                _buildDropdownField(
                  '${_formatDate(selectedDateStart)} ${_formatTime(startTime)} (${_getWeekday(selectedDateStart)})',
                  onTap: () async {
                    await _selectDate(true);
                    await _selectTime(true);
                  },
                ),
                _buildDropdownField(
                  '${_formatDate(selectedDateEnd)} ${_formatTime(endTime)} (${_getWeekday(selectedDateEnd)})',
                  onTap: () async {
                    await _selectDate(false);
                    await _selectTime(false);
                  },
                ),

                _buildSectionHeader('Advanced', Icons.tune),
                _buildTagField(),
                _buildPriorityField(),
                _buildReminderField(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
