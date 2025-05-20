import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tasker_ai/models/project_room.dart';
import 'package:tasker_ai/repositories/implementations/drift/repository_providers.dart';
import 'package:tasker_ai/services/auth_service.dart';
import 'package:tasker_ai/providers/project_room_providers.dart';
import 'package:uuid/uuid.dart';

class AddProjectRoom extends ConsumerStatefulWidget {
  const AddProjectRoom({super.key});

  @override
  ConsumerState<AddProjectRoom> createState() => _AddProjectRoomState();
}

class _AddProjectRoomState extends ConsumerState<AddProjectRoom> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _uuid = const Uuid();

  List<String> invitedUsers = [];
  bool isTemplate = false;
  bool isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Widget _buildTextField(String hint, TextEditingController controller, {int maxLines = 1}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Color.fromRGBO(84, 65, 86, 1),
        borderRadius: BorderRadius.circular(40),
        border: Border.all(color: Color.fromRGBO(196, 196, 196, 1)),
      ),
      child: TextField(
        controller: controller,
        style: const TextStyle(color: Colors.white),
        maxLines: maxLines,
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

  Widget _buildToggleField(String text, bool value, {required VoidCallback onTap}) {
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
                border: Border.all(
                  color: Color.fromRGBO(149, 42, 143, 1),
                )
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
                color: value ? Colors.green : Color.fromRGBO(84, 65, 86, 1),
                borderRadius: BorderRadius.circular(100),
                border: Border.all(
                  color: Color.fromRGBO(255, 236, 126, 1),
                ),
              ),
              child: Icon(
                value ? Icons.check : Icons.close,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInviteUsersField() {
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
                border: Border.all(
                  color: Color.fromRGBO(149, 42, 143, 1),
                )
              ),
              child: Text(
                invitedUsers.isEmpty
                    ? "Invite users (optional)"
                    : "${invitedUsers.length} user${invitedUsers.length != 1 ? 's' : ''} invited",
                style: TextStyle(
                  color: invitedUsers.isEmpty ? Colors.grey[400] : Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: _showInviteUsersDialog,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Color.fromRGBO(84, 65, 86, 1),
                borderRadius: BorderRadius.circular(100),
                border: Border.all(
                  color: Color.fromRGBO(255, 236, 126, 1),
                ),
              ),
              child: const Icon(
                Icons.person_add,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showInviteUsersDialog() {
    final emailController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Color.fromRGBO(1, 11, 22, 1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
          side: BorderSide(color: Color.fromRGBO(196, 196, 196, 1)),
        ),
        title: const Text('Invite Users', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: emailController,
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                hintText: 'Enter email address',
                hintStyle: TextStyle(color: Colors.grey),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            if (invitedUsers.isNotEmpty) ...[
              const Text(
                'Invited users:',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ...invitedUsers.map((email) => Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(email, style: const TextStyle(color: Colors.white)),
                  IconButton(
                    icon: const Icon(Icons.remove_circle, color: Colors.red),
                    onPressed: () {
                      setState(() {
                        invitedUsers.remove(email);
                      });
                      Navigator.pop(context);
                      _showInviteUsersDialog();
                    },
                  ),
                ],
              )).toList(),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              if (emailController.text.trim().isNotEmpty) {
                setState(() {
                  invitedUsers.add(emailController.text.trim());
                });
              }
              Navigator.pop(context);
            },
            child: const Text('Add', style: TextStyle(color: Color.fromRGBO(149, 42, 143, 1))),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Done', style: TextStyle(color: Color.fromRGBO(149, 42, 143, 1))),
          ),
        ],
      ),
    );
  }

  Future<void> _saveProjectRoom() async {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Project name is required'),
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
        await userRepository.createUser(currentUser);
      }

      // Create the project room
      final projectRoom = ProjectRoom(
        id: _uuid.v4(),
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        tasks: [], // Start with empty tasks - users can add them later
        adminId: currentUser.id,
        invitedUsersId: [currentUser.id, ...invitedUsers], // Include admin in invited users
        acceptedInvitationUsersId: [currentUser.id], // Admin auto-accepts
        isTemplate: isTemplate,
      );

      // Save the project room
      final projectRoomRepository = ref.read(projectRoomRepositoryProvider);
      await projectRoomRepository.createProjectRoom(projectRoom);

      // Trigger a refresh of the project rooms list
      ref.read(appStateProvider.notifier).incrementProjectRoomsVersion();

      if (mounted) {
        // ScaffoldMessenger.of(context).showSnackBar(
        //   const SnackBar(
        //     content: Text('Project room created successfully!'),
        //     backgroundColor: Colors.green,
        //   ),
        // );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error creating project room: $e'),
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
          'Add new Project Room',
          style: TextStyle(color: Colors.white, fontSize: 18),
        ),
        actions: [
          TextButton(
            onPressed: isLoading ? null : _saveProjectRoom,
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
              style: TextStyle(color: Color.fromRGBO(255, 236, 126, 1), fontSize: 16),
            ),
          ),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/background/background.png',
              fit: BoxFit.fill, // Better fill behavior
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight,
                  ),
                  child: IntrinsicHeight(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildTextField('Project Name...', _titleController),
                        _buildTextField('Description...', _descriptionController, maxLines: 3),
                        _buildSectionHeader('Team', Icons.people),
                        _buildInviteUsersField(),
                        _buildSectionHeader('Settings', Icons.settings),
                        _buildToggleField(
                          'Save as template',
                          isTemplate,
                          onTap: () => setState(() => isTemplate = !isTemplate),
                        ),
                        const SizedBox(height: 24),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Color.fromRGBO(1, 11, 22, 1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Color.fromRGBO(196, 196, 196, 1),
                            )
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Project Info',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '• You will be the project administrator\n'
                                    '• Invited users will receive notifications\n'
                                    '• You can add tasks after creating the project\n'
                                    '• Templates can be reused for similar projects',
                                style: TextStyle(
                                  color: Colors.grey[400],
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(), // Pushes content to take full height
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),

    );
  }
}