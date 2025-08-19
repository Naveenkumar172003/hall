import 'package:flutter/material.dart';

class SelectDepartmentsScreen extends StatefulWidget {
  final List<String> halls;

  const SelectDepartmentsScreen({
    super.key,
    required this.halls,
  });

  @override
  State<SelectDepartmentsScreen> createState() => _SelectDepartmentsScreenState();
}

class _SelectDepartmentsScreenState extends State<SelectDepartmentsScreen> {
  // Fixed departments in your college
  final List<String> departments = [
    "MECH",
    "CIVIL",
    "EEE",
    "ECE",
    "CSE",
    "AI-DS",
    "IT",
  ];

  final Map<String, Set<String>> selectedDepartments = {};

  @override
  void initState() {
    super.initState();
    for (var hall in widget.halls) {
      selectedDepartments[hall] = {};
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Select Departments for Each Hall"),
        backgroundColor: Colors.blue,
      ),
      body: ListView(
        children: widget.halls.map((hall) {
          return Card(
            margin: const EdgeInsets.all(10),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(hall, style: const TextStyle(fontWeight: FontWeight.bold)),
                  const Divider(),
                  Wrap(
                    spacing: 10,
                    runSpacing: 5,
                    children: departments.map((dept) {
                      return FilterChip(
                        label: Text(dept),
                        selected: selectedDepartments[hall]!.contains(dept),
                        onSelected: (selected) {
                          setState(() {
                            if (selected) {
                              selectedDepartments[hall]!.add(dept);
                            } else {
                              selectedDepartments[hall]!.remove(dept);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.pop(context, selectedDepartments);
        },
        label: const Text("Done"),
        icon: const Icon(Icons.check),
      ),
    );
  }
}
