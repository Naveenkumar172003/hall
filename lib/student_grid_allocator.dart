import 'dart:math';

class Student {
  final String regNo;
  final String name;
  final String department;

  Student({
    required this.regNo,
    required this.name,
    required this.department,
  });
}

class HallAllotmentResult {
  final String hallName;
  final List<List<Student?>> grid;

  HallAllotmentResult({
    required this.hallName,
    required this.grid,
  });
}

class StudentGridAllocator {
  static const int rows = 7;
  static const int cols = 4;

  /// Main function to generate seating grids per hall
  static List<HallAllotmentResult> generateAllotments({
    required List<Student> allStudents,
    required Map<String, List<String>> selectedDepartmentsPerHall,
  }) {
    final results = <HallAllotmentResult>[];

    // Group students by department
    final Map<String, List<Student>> studentsByDept = {};
    for (final student in allStudents) {
      studentsByDept.putIfAbsent(student.department, () => []).add(student);
    }

    for (final hall in selectedDepartmentsPerHall.keys) {
      final selectedDepts = selectedDepartmentsPerHall[hall]!;

      // Create a pool of eligible students for this hall
      List<Student> eligibleStudents = [];
      for (var dept in selectedDepts) {
        if (studentsByDept.containsKey(dept)) {
          eligibleStudents.addAll(studentsByDept[dept]!);
        }
      }

      // Only pick first 28 students
      eligibleStudents = eligibleStudents.take(rows * cols).toList();

      // Try to generate valid grid
      final grid = _generateValidGrid(eligibleStudents);
      results.add(HallAllotmentResult(hallName: hall, grid: grid));

      // Remove allocated students from master list
      for (var student in grid.expand((row) => row)) {
        if (student != null) {
          studentsByDept[student.department]!.remove(student);
        }
      }
    }

    return results;
  }

  /// Generates a valid grid with department separation
  static List<List<Student?>> _generateValidGrid(List<Student> students) {
    final grid = List.generate(rows, (_) => List.generate(cols, (_) => null as Student?));
    final rand = Random();
    final pool = [...students];
    pool.shuffle(rand);

    bool isSafe(int r, int c, Student s) {
      final directions = [
        [-1, 0], // Up
        [1, 0],  // Down
        [0, -1], // Left
        [0, 1],  // Right
      ];
      for (var dir in directions) {
        int nr = r + dir[0];
        int nc = c + dir[1];
        if (nr >= 0 && nr < rows && nc >= 0 && nc < cols) {
          final neighbor = grid[nr][nc];
          if (neighbor != null && neighbor.department == s.department) {
            return false;
          }
        }
      }
      return true;
    }

    bool backtrack(int index) {
      if (index == students.length) return true;

      for (int r = 0; r < rows; r++) {
        for (int c = 0; c < cols; c++) {
          if (grid[r][c] == null) {
            for (int i = 0; i < pool.length; i++) {
              final candidate = pool[i];
              if (isSafe(r, c, candidate)) {
                grid[r][c] = candidate;
                pool.removeAt(i);
                if (backtrack(index + 1)) return true;
                pool.insert(i, candidate);
                grid[r][c] = null;
              }
            }
            return false;
          }
        }
      }
      return false;
    }

    backtrack(0);
    return grid;
  }
}
