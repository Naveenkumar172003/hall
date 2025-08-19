import 'dart:math';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:excel/excel.dart';

class UploadStudents extends StatefulWidget {
  const UploadStudents({super.key});

  @override
  State<UploadStudents> createState() => _UploadStudentsState();
}

class _UploadStudentsState extends State<UploadStudents>
    with SingleTickerProviderStateMixin {
  List<List<String>> studentData = [];

  late AnimationController _controller;
  late Animation<Color?> _color1;
  late Animation<Color?> _color2;

  late List<Bubble> bubbles;

  final Random _random = Random();

  @override
  void initState() {
    super.initState();

    // 🎨 Gradient animation
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 8))
          ..repeat();

    _color1 =
        ColorTween(begin: Colors.blue.shade400, end: Colors.purple.shade400)
            .animate(_controller);
    _color2 =
        ColorTween(begin: Colors.pink.shade200, end: Colors.orange.shade200)
            .animate(_controller);

    // 🎈 Generate bubbles once
    bubbles = List.generate(20, (_) {
      return Bubble(
        x: _random.nextDouble(),
        y: _random.nextDouble(),
        radius: _random.nextDouble() * 20 + 10,
        speed: _random.nextDouble() * 0.001 + 0.0005,
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx'],
      withData: true,
    );

    if (result != null && result.files.single.bytes != null) {
      Uint8List fileBytes = result.files.single.bytes!;
      var excel = Excel.decodeBytes(fileBytes);

      var sheet = excel.tables[excel.tables.keys.first];
      if (sheet != null) {
        List<List<String>> tempData = sheet.rows
            .map((row) =>
                row.map((cell) => cell?.value.toString().trim() ?? '').toList())
            .toList();

        setState(() {
          studentData = tempData;
        });
      }
    }
  }

  void _submitData() {
    Navigator.pop(context, studentData);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Upload Students'),
        backgroundColor: Colors.blue,
      ),
      body: Stack(
        children: [
          // 🌈 Animated gradient background
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [_color1.value!, _color2.value!],
                  ),
                ),
              );
            },
          ),

          // 🎈 Floating bubbles effect
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return CustomPaint(
                painter: BubblePainter(bubbles, _controller.value),
                child: Container(),
              );
            },
          ),

          // Foreground content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                ElevatedButton(
                  onPressed: _pickFile,
                  style:
                      ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                  child: const Text('Pick Student Excel File'),
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: studentData.isEmpty
                      ? const Center(
                          child: Text("No data uploaded",
                              style: TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold)))
                      : ListView.builder(
                          itemCount: studentData.length,
                          itemBuilder: (context, index) {
                            return AnimatedOpacity(
                              opacity: 1,
                              duration:
                                  Duration(milliseconds: 300 + (index * 100)),
                              child: Transform.translate(
                                offset: const Offset(0, 10),
                                child: Card(
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10)),
                                  margin:
                                      const EdgeInsets.symmetric(vertical: 6),
                                  child: ListTile(
                                    title: Text(studentData[index].join(" | ")),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _submitData,
                  style:
                      ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                  child: const Text('Submit and Continue'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// 🎈 Bubble model
class Bubble {
  double x;
  double y;
  double radius;
  double speed;

  Bubble({
    required this.x,
    required this.y,
    required this.radius,
    required this.speed,
  });
}

// 🎨 Custom Painter for Floating Bubbles
class BubblePainter extends CustomPainter {
  final List<Bubble> bubbles;
  final double progress;
  BubblePainter(this.bubbles, this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withOpacity(0.2);

    for (var bubble in bubbles) {
      double dx = bubble.x * size.width;
      double dy = (bubble.y - (progress * bubble.speed * 100)) % 1 * size.height;

      canvas.drawCircle(Offset(dx, dy), bubble.radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant BubblePainter oldDelegate) => true;
}
