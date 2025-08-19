import 'package:flutter/material.dart';
import 'dart:math';

class AllotmentScreen extends StatefulWidget {
  final List<List<String>> students; // [RegNo, Name, Dept]
  final List<List<String>> invigilators; // [Name, Dept]
  final Map<String, int> hallsWithBenches; // Hall name → total benches

  const AllotmentScreen({
    super.key,
    required this.students,
    required this.invigilators,
    required this.hallsWithBenches,
  });

  @override
  State<AllotmentScreen> createState() => _AllotmentScreenState();
}

class _AllotmentScreenState extends State<AllotmentScreen> {
  final List<String> availableDepartments = [
    "MECH",
    "CIVIL",
    "EEE",
    "ECE",
    "CSE",
    "AI-DS",
    "IT"
  ];
  List<String> selectedDepartments = [];

  @override
  Widget build(BuildContext context) {
    // Filter students based on selected departments
    final filteredStudents = selectedDepartments.isEmpty
        ? widget.students
        : widget.students
        .where((student) => selectedDepartments.contains(student[2]))
        .toList();

    // Generate hall summary for filtered students
    final hallSummary = _generateHallSummary(filteredStudents);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hall Allotment Summary'),
        backgroundColor: Colors.teal,
      ),
      body: ListView(
        children: [
          // =====================
          // DEPARTMENT SELECTION
          // =====================
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Wrap(
              spacing: 8.0,
              children: availableDepartments.map((dept) {
                final isSelected = selectedDepartments.contains(dept);
                return FilterChip(
                  label: Text(dept),
                  selected: isSelected,
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        selectedDepartments.add(dept);
                      } else {
                        selectedDepartments.remove(dept);
                      }
                    });
                  },
                  selectedColor: Colors.teal,
                  checkmarkColor: Colors.white,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : Colors.black,
                  ),
                );
              }).toList(),
            ),
          ),

          // =====================
          // HALL SUMMARY SECTION
          // =====================
          Card(
            color: Colors.teal.shade50,
            margin: const EdgeInsets.all(10),
            elevation: 3,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("📊 Overall Hall Summary",
                      style:
                      TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  const SizedBox(height: 10),
                  Table(
                    border: TableBorder.all(color: Colors.black54),
                    defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                    columnWidths: const {
                      0: FlexColumnWidth(2),
                      1: FlexColumnWidth(1.2),
                      2: FlexColumnWidth(1.5),
                      3: FlexColumnWidth(1.5),
                      4: FlexColumnWidth(1.5),
                    },
                    children: [
                      TableRow(
                        decoration: const BoxDecoration(color: Colors.teal),
                        children: [
                          _tableHeader("Hall Name"),
                          _tableHeader("Capacity"),
                          _tableHeader("Students"),
                          _tableHeader("Invigilators"),
                          _tableHeader("Remaining"),
                        ],
                      ),
                      ...hallSummary.entries.map((entry) {
                        final data = entry.value;
                        return TableRow(
                          children: [
                            _tableCell(entry.key),
                            _tableCell(data['capacity'].toString()),
                            _tableCell(data['studentsCount'].toString()),
                            _tableCell(data['invigilatorsCount'].toString()),
                            _tableCell(
                              (data['capacity'] - data['studentsCount'])
                                  .toString(),
                            ),
                          ],
                        );
                      }).toList(),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // =====================
          // HALL-WISE DETAILED VIEW
          // =====================
          ...widget.hallsWithBenches.entries.map((entry) {
            final hallName = entry.key;
            final benchCount = entry.value;

            // Extract students for this hall from filtered list
            final studentStartIndex = widget.hallsWithBenches.keys
                .takeWhile((key) => key != hallName)
                .map((key) => widget.hallsWithBenches[key]!)
                .fold(0, (a, b) => a + b);
            final assignedStudents = filteredStudents
                .skip(studentStartIndex)
                .take(benchCount)
                .toList();

            // Extract invigilators for this hall
            final invigilatorStartIndex = widget.hallsWithBenches.keys
                .takeWhile((key) => key != hallName)
                .length *
                2;
            final assignedInvigilators = widget.invigilators
                .skip(invigilatorStartIndex)
                .take(2)
                .toList();

            final seatingGrid =
            generateNonAdjacentSeating(assignedStudents);

            return Card(
              margin: const EdgeInsets.all(10),
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('🏫 Hall: $hallName',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 18)),
                    const SizedBox(height: 10),

                    const Text('👨‍🎓 Students (7x4 grid):'),
                    const SizedBox(height: 10),
                    Table(
                      border: TableBorder.all(),
                      defaultVerticalAlignment:
                      TableCellVerticalAlignment.middle,
                      children: seatingGrid.map((row) {
                        return TableRow(
                          children: row.map((student) {
                            final text = student != null
                                ? '${student[0]}\n${student[1]}\n${student[2]}'
                                : '';
                            return Padding(
                              padding: const EdgeInsets.all(6.0),
                              child: Text(
                                text,
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontSize: 12),
                              ),
                            );
                          }).toList(),
                        );
                      }).toList(),
                    ),

                    const SizedBox(height: 15),
                    const Text('🧑‍🏫 Invigilators:',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    ...assignedInvigilators
                        .map((inv) => Text('${inv[0]}, ${inv[1]}')),
                  ],
                ),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  // =====================
  // HELPER: Generate Hall Summary
  // =====================
  Map<String, dynamic> _generateHallSummary(List<List<String>> filteredStudents) {
    Map<String, dynamic> summary = {};

    widget.hallsWithBenches.forEach((hallName, capacity) {
      int studentStartIndex = widget.hallsWithBenches.keys
          .takeWhile((key) => key != hallName)
          .map((key) => widget.hallsWithBenches[key]!)
          .fold(0, (a, b) => a + b);
      int studentsCount =
          filteredStudents.skip(studentStartIndex).take(capacity).length;

      int invigilatorStartIndex =
          widget.hallsWithBenches.keys.takeWhile((key) => key != hallName).length *
              2;
      int invigilatorsCount =
          widget.invigilators.skip(invigilatorStartIndex).take(2).length;

      summary[hallName] = {
        'capacity': capacity,
        'studentsCount': studentsCount,
        'invigilatorsCount': invigilatorsCount,
      };
    });

    return summary;
  }

  // =====================
  // HELPER: Seating Arrangement
  // =====================
  List<List<List<String>?>> generateNonAdjacentSeating(
      List<List<String>> students) {
    const rows = 7;
    const cols = 4;
    final grid = List.generate(rows, (_) => List<List<String>?>.filled(cols, null));
    final remaining = List<List<String>>.from(students)..shuffle();

    bool isSafe(int r, int c, List<String> student) {
      final dept = student[2];
      for (var dir in [
        [0, -1], // left
        [0, 1], // right
        [-1, 0], // up
        [1, 0], // down
      ]) {
        final nr = r + dir[0], nc = c + dir[1];
        if (nr >= 0 && nr < rows && nc >= 0 && nc < cols) {
          final neighbor = grid[nr][nc];
          if (neighbor != null && neighbor[2] == dept) return false;
        }
      }
      return true;
    }

    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        bool placed = false;
        for (int i = 0; i < remaining.length; i++) {
          if (isSafe(r, c, remaining[i])) {
            grid[r][c] = remaining.removeAt(i);
            placed = true;
            break;
          }
        }
        if (!placed && remaining.isNotEmpty) {
          grid[r][c] = remaining.removeLast();
        }
      }
    }

    return grid;
  }

  // =====================
  // WIDGET HELPERS
  // =====================
  static Widget _tableHeader(String text) => Padding(
    padding: const EdgeInsets.all(6.0),
    child: Text(
      text,
      style:
      const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
      textAlign: TextAlign.center,
    ),
  );

  static Widget _tableCell(String text) => Padding(
    padding: const EdgeInsets.all(6.0),
    child: Text(
      text,
      textAlign: TextAlign.center,
    ),
  );
}
