import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:excel/excel.dart';
import 'dart:typed_data';

class UploadHalls extends StatefulWidget {
  const UploadHalls({super.key});

  @override
  State<UploadHalls> createState() => _UploadHallsState();
}

class _UploadHallsState extends State<UploadHalls> {
  List<List<String>> hallData = [];

  Future<void> _pickExcelFile() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['xlsx'],
      withData: true, // Ensures compatibility with web/desktop/mobile
    );

    if (result != null && result.files.single.bytes != null) {
      Uint8List fileBytes = result.files.single.bytes!;
      var excel = Excel.decodeBytes(fileBytes);

      List<List<String>> extractedData = [];

      for (var table in excel.tables.keys) {
        for (var row in excel.tables[table]!.rows.skip(1)) {
          String hallName = row[0]?.value.toString().trim() ?? '';
          String benchCount = row[1]?.value.toString().trim() ?? '';

          if (hallName.isNotEmpty && benchCount.isNotEmpty) {
            extractedData.add([hallName, benchCount]);
          }
        }
      }

      setState(() {
        hallData = extractedData;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No file selected or file is empty.')),
      );
    }
  }

  void _submitData() {
    if (hallData.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please upload a valid hall/bench file.')),
      );
      return;
    }

    Navigator.pop(context, hallData);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Upload Hall & Bench Info'),
        backgroundColor: Colors.purple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ElevatedButton.icon(
              onPressed: _pickExcelFile,
              icon: const Icon(Icons.upload_file),
              label: const Text('Upload Excel File'),
            ),
            const SizedBox(height: 20),
            hallData.isNotEmpty
                ? Expanded(
              child: ListView.builder(
                itemCount: hallData.length,
                itemBuilder: (context, index) {
                  return ListTile(
                    leading: const Icon(Icons.meeting_room),
                    title: Text(hallData[index][0]),
                    subtitle: Text('Benches: ${hallData[index][1]}'),
                  );
                },
              ),
            )
                : const Text('No data to display yet.'),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _submitData,
              child: const Text('Submit Data'),
            ),
          ],
        ),
      ),
    );
  }
}
