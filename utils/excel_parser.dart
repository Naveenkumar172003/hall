import 'dart:typed_data';
import 'package:excel/excel.dart';
import '../models/student.dart';
import '../models/hall.dart';

List<Student> parseStudents(Uint8List fileBytes) {
  final excel = Excel.decodeBytes(fileBytes);
  final sheet = excel.tables[excel.tables.keys.first]!;
  return sheet.rows.skip(1).map((row) {
    return Student(
      name: row[0]?.value.toString() ?? '',
      rollNo: row[1]?.value.toString() ?? '',
    );
  }).toList();
}

List<Hall> parseHalls(Uint8List fileBytes) {
  final excel = Excel.decodeBytes(fileBytes);
  final sheet = excel.tables[excel.tables.keys.first]!;
  return sheet.rows.skip(1).map((row) {
    return Hall(
      name: row[0]?.value.toString() ?? '',
      benches: int.tryParse(row[1]?.value.toString() ?? '0') ?? 0,
    );
  }).toList();
}
