import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

class EditTaskScreen extends ConsumerStatefulWidget {
  final Task task;

  const EditTaskScreen({
    Key? key,
    required this.task,
  }) : super(key: key);

  @override
  ConsumerState<EditTaskScreen> createState() => _EditTaskScreenState();
}

class _EditTaskScreenState extends ConsumerState<EditTaskScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  String id = '';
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
  bool isCompleted = false;

  @override
  void initState() {
    // TODO: implement initState

    _titleController.text = widget.task.title;
    _descriptionController.text = widget.task.description ?? '';
    selectedDateStart = widget.task.dateStart;
    selectedDateEnd = widget.task.dateEnd;
    selectedPriority = widget.task.priority;
    tags = widget.task.tag;
    reminders = widget.task.remainderSettings;
    selectedPriority = widget.task.priority;
    id = widget.task.id;
    isCompleted = widget.task.isCompleted;
  }



  // final task = Task(
  //   id: _uuid.v4(),
  //   title: _titleController.text.trim(),
  //   description: _descriptionController.text.trim().isEmpty
  //       ? null
  //       : _descriptionController.text.trim(),
  //   isCompleted: false,
  //   category: ['General'],
  //   positionInCategory: 0,
  //   priority: selectedPriority,
  //   tag: tags,
  //   dateStart: startDateTime,
  //   dateEnd: endDateTime,
  //   recurrenceType: selectedRecurrence,
  //   recurrenceCustomType: null,
  //   remainderSettings: reminders,
  //   projectId: selectedProjectRoom?.id,
  // );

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
        color: Colors.grey[800],
        borderRadius: BorderRadius.circular(25),
      ),
      child: TextField(
        controller: controller,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: Colors.grey[400]),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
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
                color: Colors.grey[800],
                borderRadius: BorderRadius.circular(25),
              ),
              child: Text(
                text,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.arrow_drop_down,
                color: Colors.black,
                size: 20,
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
                color: Colors.grey[800],
                borderRadius: BorderRadius.circular(25),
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
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.arrow_drop_down,
                color: Colors.black,
                size: 20,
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
                color: Colors.grey[800],
                borderRadius: BorderRadius.circular(25),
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
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.arrow_drop_down,
                color: Colors.black,
                size: 20,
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
                color: Colors.grey[800],
                borderRadius: BorderRadius.circular(25),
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
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(
                Icons.arrow_drop_down,
                color: Colors.black,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }



  void _showTagDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[800],
        title: const Text('Add Tags', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(
              spacing: 8,
              children: ['Party', 'Social', 'Work', 'Personal', 'Important'].map((tag) {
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
                    setState(() {

                    });
                  },
                  selectedColor: Colors.orange,
                  checkmarkColor: Colors.black,
                );
              }).toList(),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done', style: TextStyle(color: Colors.orange)),
          ),
        ],
      ),
    );
  }

  void _showPriorityDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[800],
        title: const Text('Select Priority', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: TaskPriority.values.map((priority) {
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
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[800],
        title: const Text('Add Reminder', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('5 minutes before', style: TextStyle(color: Colors.white)),
              onTap: () {
                setState(() {
                  reminders.add(RemainderSettings(timeBeforeInMinutes: 5));
                });
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('15 minutes before', style: TextStyle(color: Colors.white)),
              onTap: () {
                setState(() {
                  reminders.add(RemainderSettings(timeBeforeInMinutes: 15));
                });
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('1 hour before', style: TextStyle(color: Colors.white)),
              onTap: () {
                setState(() {
                  reminders.add(RemainderSettings(timeBeforeInMinutes: 60));
                });
                Navigator.pop(context);
              },
            ),
            ListTile(
              title: const Text('2 hours before', style: TextStyle(color: Colors.white)),
              onTap: () {
                setState(() {
                  reminders.add(RemainderSettings(timeBeforeInMinutes: 120));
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
              primary: Colors.orange,
              surface: Colors.grey,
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
              primary: Colors.orange,
              surface: Colors.grey,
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
    const weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    return weekdays[date.weekday - 1];
  }

  Future<void> _deleteTask() async {
    // Pokaż dialog i poczekaj na wynik (true = potwierdza usunięcie)
    final bool? shouldDelete = await showDialog<bool>(
      context: context,
      barrierDismissible: false, // nie zamkniesz dialogu klikając na tło
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.grey[800],
          title: const Text('Confirm', style: TextStyle(color: Colors.white)),
          content: const Text('Do you want to delete the Task?',  style: TextStyle(color: Colors.white)),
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
        final taskRepository = ref.read(taskRepositoryProvider);
        await taskRepository.deleteTask(widget.task.id);


        ref.read(appStateProvider.notifier).incrementTasksVersion();

        // Also invalidate the specific task providers to refresh UI
        ref.invalidate(todayTasksProvider);
        ref.invalidate(todayTasksStatsProvider);
        ref.invalidate(
          allTasksProvider,
        ); // Add this line to invalidate allTasksProvider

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
        id: id,
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        isCompleted: isCompleted,
        category: ['General'],
        positionInCategory: 0,
        priority: selectedPriority,
        tag: tags,
        dateStart: startDateTime,
        dateEnd: endDateTime,
        recurrenceType: selectedRecurrence,
        recurrenceCustomType: null,
        remainderSettings: reminders,
        projectId: selectedProjectRoom?.id,
      );

      final taskRepository = ref.read(taskRepositoryProvider);
      await taskRepository.updateTask(task); // Pass the user ID here

      ref.read(taskUpdateNotifierProvider.notifier).state++;

      ref.read(appStateProvider.notifier).incrementTasksVersion();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Task edited successfully!'),
            backgroundColor: Colors.blueAccent,
          ),
        );
        Navigator.of(context).pop();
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
          'Edit task',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
        actions: [
          TextButton(
            onPressed: isLoading ? null : _saveTask,
            child: isLoading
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
              style: TextStyle(color: Colors.orange, fontSize: 16),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTextField(widget.task.title, _titleController),
            _buildTextField(widget.task.description ?? 'Description...', _descriptionController),

            // _buildSectionHeader('Project-room', Icons.folder),
            // _buildDropdownField(selectedProjectRoom?.title ?? 'Select Project',
            //   onTap: () async {
            //     await _selectProjectRoom();
            //   },
            // ),
            //
            // _buildDropdownField(selectedPerson ?? 'Select Person'),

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

            SizedBox(height: 8,),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                icon: Icon(Icons.delete, color: Colors.orange, size: 16),
                label: Text(
                  'Delete Task',
                  style: TextStyle(color: Colors.orange, fontSize: 16),
                ),
                onPressed: () {
                  _deleteTask();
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
    );
  }
}