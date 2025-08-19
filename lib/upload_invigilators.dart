import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:math';

class UploadInvigilators extends StatefulWidget {
  const UploadInvigilators({super.key});

  @override
  State<UploadInvigilators> createState() => _UploadInvigilatorsState();
}

class _UploadInvigilatorsState extends State<UploadInvigilators>
    with SingleTickerProviderStateMixin {
  List<List<String>> invigilatorData = [];
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();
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
            .map((row) => row
                .map((cell) => cell?.value.toString().trim() ?? '')
                .toList())
            .toList();

        setState(() {
          invigilatorData = tempData;
        });

        debugPrint('✅ Invigilator data loaded: ${invigilatorData.length} rows');
      } else {
        debugPrint('❌ No sheet found in the Excel file.');
      }
    } else {
      debugPrint('❌ No file selected or file is empty.');
    }
  }

  void _submitData() {
    Navigator.pop(context, invigilatorData);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          /// 🌈 Animated Gradient Background
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.green.shade200.withOpacity(
                          0.7 + 0.3 * sin(_controller.value * 2 * pi)),
                      Colors.green.shade700.withOpacity(
                          0.7 + 0.3 * cos(_controller.value * 2 * pi)),
                    ],
                  ),
                ),
              );
            },
          ),

          /// 🌊 Animated Wave Overlay
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return CustomPaint(
                painter: WavePainter(_controller.value, Colors.white),
                size: MediaQuery.of(context).size,
              );
            },
          ),

          /// 📋 Main UI
          Column(
            children: [
              AppBar(
                title: const Text('Upload Invigilators'),
                backgroundColor: Colors.green.shade800,
                elevation: 0,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      ElevatedButton(
                        onPressed: _pickFile,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green.shade800,
                        ),
                        child: const Text('Pick Invigilator Excel File'),
                      ),
                      const SizedBox(height: 20),
                      Expanded(
                        child: invigilatorData.isEmpty
                            ? const Center(
                                child: Text(
                                  "No data uploaded",
                                  style: TextStyle(color: Colors.white),
                                ),
                              )
                            : ListView.builder(
                                itemCount: invigilatorData.length,
                                itemBuilder: (context, index) {
                                  return Card(
                                    color: Colors.white.withOpacity(0.85),
                                    child: ListTile(
                                      title: Text(
                                        invigilatorData[index].join(" | "),
                                      ),
                                    ),
                                  );
                                },
                              ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _submitData,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green.shade800,
                        ),
                        child: const Text('Submit and Continue'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 🎨 Wave Painter for Background Effect
class WavePainter extends CustomPainter {
  final double progress;
  final Color color;

  WavePainter(this.progress, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color.withOpacity(0.2);

    final path = Path();
    path.moveTo(0, size.height * 0.9);

    for (double i = 0; i <= size.width; i++) {
      double y = sin((i / size.width * 2 * pi) + (progress * 2 * pi)) * 20 +
          size.height * 0.9;
      path.lineTo(i, y);
    }

    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
