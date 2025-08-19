import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:excel/excel.dart';

class UploadHalls extends StatefulWidget {
  const UploadHalls({super.key});

  @override
  State<UploadHalls> createState() => _UploadHallsState();
}

class _UploadHallsState extends State<UploadHalls>
    with SingleTickerProviderStateMixin {
  Map<String, int> hallsWithBenches = {};
  late AnimationController _controller;
  late Animation<Color?> _colorAnimation1;
  late Animation<Color?> _colorAnimation2;

  @override
  void initState() {
    super.initState();

    // Background animation controller
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 6))
          ..repeat(reverse: true);

    // Gradient color animation
    _colorAnimation1 = ColorTween(
      begin: Colors.deepPurple,
      end: Colors.purpleAccent,
    ).animate(_controller);

    _colorAnimation2 = ColorTween(
      begin: Colors.indigo,
      end: Colors.blueAccent,
    ).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> pickExcelFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx', 'xls'],
    );

    if (result != null && result.files.isNotEmpty) {
      Uint8List fileBytes = result.files.first.bytes!;
      var excel = Excel.decodeBytes(fileBytes);

      Map<String, int> tempData = {};

      for (var table in excel.tables.keys) {
        for (var row in excel.tables[table]!.rows) {
          if (row.length >= 2) {
            String hallName = row[0]?.value.toString().trim() ?? '';
            int benchCount =
                int.tryParse(row[1]?.value.toString().trim() ?? '') ?? 0;
            if (hallName.isNotEmpty && benchCount > 0) {
              tempData[hallName] = benchCount;
            }
          }
        }
      }

      setState(() {
        hallsWithBenches = tempData;
      });
    }
  }

  void _submitData() {
    Navigator.pop(context, hallsWithBenches);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Upload Hall Bench Count'),
            backgroundColor: Colors.deepPurple,
          ),
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [_colorAnimation1.value!, _colorAnimation2.value!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  ElevatedButton(
                    onPressed: pickExcelFile,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple),
                    child: const Text('Pick Hall Excel File'),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: hallsWithBenches.isEmpty
                        ? const Center(
                            child: Text(
                              "No data uploaded",
                              style: TextStyle(color: Colors.white),
                            ),
                          )
                        : ListView(
                            children: hallsWithBenches.entries.map((entry) {
                              return ScaleTransition(
                                scale: Tween<double>(begin: 0.9, end: 1.0)
                                    .animate(CurvedAnimation(
                                        parent: _controller,
                                        curve: Curves.easeInOut)),
                                child: Card(
                                  color: Colors.white.withOpacity(0.8),
                                  margin:
                                      const EdgeInsets.symmetric(vertical: 6),
                                  child: ListTile(
                                    title: Text(
                                      '${entry.key} - ${entry.value} benches',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _submitData,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple),
                    child: const Text('Submit and Continue'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
