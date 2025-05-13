import 'package:flutter/material.dart';

class AddScreen extends StatefulWidget {

  const AddScreen({super.key});

  @override
  State<AddScreen> createState() => _AddScreenState();

}

class _AddScreenState extends State<AddScreen> {
  DateTime selectedDate = DateTime.now();

  Future<void> _openDialog() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  String formatDate(DateTime date) {
    return '${_weekdayEN(date.weekday)}, ${date.day} ${_monthEN(date.month)} ${date.year}';
  }

  String _weekdayEN(int weekday) {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return names[weekday - 1];
  }

  String _monthEN(int month) {
    const months = [
      '', 'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return months[month];
  }


  Widget _infoTile(IconData icon, String text, {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Icon(icon, color: Colors.grey),
            const SizedBox(width: 12),
            Text(text, style: const TextStyle(color: Colors.black)),
          ],
        ),
      ),
    );
  }

  Widget _pillButton(String text, {bool selected = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: selected ? Colors.blueGrey : Colors.grey[800],
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(color: selected ? Colors.black : Colors.grey[400]),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(

      appBar: AppBar(

        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text('', style: TextStyle(color: Colors.black)),
        actions: [
          TextButton(
            onPressed: () {},
            child: const Text('Zapisz', style: TextStyle(color: Colors.lightBlueAccent)),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const TextField(
              style: TextStyle(color: Colors.black, fontSize: 24),
              decoration: InputDecoration(
                hintText: 'Task name',
                hintStyle: TextStyle(color: Colors.grey),
                border: InputBorder.none,
              ),
            ),
            const Divider(color: Colors.grey, height: 0),
            const SizedBox(height: 12),
            const TextField(
              style: TextStyle(color: Colors.black, fontSize: 18),
              decoration: InputDecoration(
                hintText: 'Description',
                hintStyle: TextStyle(color: Colors.grey),
                border: InputBorder.none,
              ),
            ),
            // Row(
            //   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            //   children: [
            //     _pillButton('Wydarzenie'),
            //     _pillButton('Zadanie', selected: true),
            //     _pillButton('Urodziny'),
            //   ],
            // ),
            const Divider(color: Colors.grey, height: 0),
            const SizedBox(height: 32),

            Row(
              children: const [
                CircleAvatar(
                  radius: 12,
                  backgroundColor: Colors.orange,
                  child: Text('A', style: TextStyle(fontSize: 12, color: Colors.black)),
                ),
                SizedBox(width: 8),
                Text(
                  'Lista zadań',
                  style: TextStyle(color: Colors.black),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _infoTile(Icons.access_time, formatDate(selectedDate), onTap: () => _openDialog()),
            _infoTile(Icons.repeat, 'Nie powtarza się'),
            _infoTile(Icons.notes, 'Dodaj szczegóły'),
          ],
        ),
      ),
    );
  }
}
