import 'package:flutter/material.dart';

class HallSummaryScreen extends StatelessWidget {
  final Map<String, dynamic> hallData;

  const HallSummaryScreen({super.key, required this.hallData});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Hall Summary"),
        backgroundColor: Colors.blue,
      ),
      body: hallData.isEmpty
          ? const Center(child: Text("No hall data available"))
          : ListView.builder(
        itemCount: hallData.length,
        itemBuilder: (context, index) {
          String hallName = hallData.keys.elementAt(index);
          Map<String, dynamic> data = hallData[hallName];

          return Card(
            margin: const EdgeInsets.all(8),
            elevation: 4,
            child: ListTile(
              title: Text(hallName, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Capacity: ${data['capacity']}"),
                  Text("Students Assigned: ${data['studentsCount']}"),
                  Text("Invigilators Assigned: ${data['invigilatorsCount']}"),
                  Text("Remaining Seats: ${data['capacity'] - data['studentsCount']}"),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
