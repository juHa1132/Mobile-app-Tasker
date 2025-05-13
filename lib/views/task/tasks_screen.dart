import 'package:flutter/material.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({Key? key}) : super(key: key);

  @override
  _TasksScreenState createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: ProjectRoomsScreen(),
    );
  }
}

class ProjectRoomsScreen extends StatelessWidget {
  final List<Map<String, dynamic>> boards = [
    {'title': 'John Birthday Party', 'color': Colors.deepPurple},
    {'title': 'Groceries and purchases', 'color': Colors.indigo},
    {'title': 'Figma mockups TaskerAI', 'color': Colors.purple},
    {'title': 'Another board idea', 'color': Colors.green},
    {'title': 'Something else ToDo', 'color': Colors.redAccent},
    {'title': 'Another board idea', 'color': Colors.blue},
    {'title': 'John Birthday Party', 'color': Colors.deepOrange},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF1A0F2A),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              _buildSearchBar(),
              SizedBox(height: 10),
              _buildToggleButtons(),
              SizedBox(height: 10),
              Expanded(child: _buildBoardGrid()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            decoration: InputDecoration(
              hintText: "Let's find your board...",
              hintStyle: TextStyle(color: Colors.white70),
              prefixIcon: Icon(Icons.search, color: Colors.white70),
              filled: true,
              fillColor: Colors.white12,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(30),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        SizedBox(width: 10),
        CircleAvatar(
          backgroundColor: Colors.white12,
          child: Icon(Icons.tune, color: Colors.white70),
        )
      ],
    );
  }

  Widget _buildToggleButtons() {
    return Row(
      children: [
        _buildTag('Project Rooms', isSelected: true),
        SizedBox(width: 8),
        _buildTag('Tasks'),
      ],
    );
  }

  Widget _buildTag(String label, {bool isSelected = false}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: isSelected ? Colors.purple : Colors.white10,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label, style: TextStyle(color: Colors.white)),
    );
  }

  Widget _buildBoardGrid() {
    return GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1.2,
      ),
      itemCount: boards.length,
      itemBuilder: (context, index) {
        final board = boards[index];
        return Container(
          decoration: BoxDecoration(
            color: board['color'],
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Due: 05.05.2025', style: TextStyle(color: Colors.white70, fontSize: 12)),
                Spacer(),
                Text(board['title'], style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                Align(
                  alignment: Alignment.bottomRight,
                  child: Icon(Icons.arrow_forward, color: Colors.white),
                )
              ],
            ),
          ),
        );
      },
    );
  }
}

