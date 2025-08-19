import 'package:flutter/material.dart';

import 'upload_students.dart';
import 'upload_invigilators.dart';
import 'upload_halls.dart';
import 'allotment_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<List<String>> students = [];
  List<List<String>> invigilators = [];
  Map<String, int> hallsWithBenches = {};

  // Function to navigate and return data
  void _navigateAndStoreData(
      BuildContext context, Widget screen, Function(dynamic) onResult) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => screen),
    );
    if (result != null) {
      setState(() {
        onResult(result);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard"),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            _buildCard(
              context,
              Icons.upload_file,
              "Upload Students",
              () => _navigateAndStoreData(
                context,
                const UploadStudents(),
                (data) => students = data,
              ),
            ),
            _buildCard(
              context,
              Icons.person,
              "Upload Invigilators",
              () => _navigateAndStoreData(
                context,
                const UploadInvigilators(),
                (data) => invigilators = data,
              ),
            ),
            _buildCard(
              context,
              Icons.meeting_room,
              "Upload Halls",
              () => _navigateAndStoreData(
                context,
                const UploadHalls(),
                (data) => hallsWithBenches = data,
              ),
            ),
            _buildCard(
              context,
              Icons.assignment_turned_in,
              "Generate Allotment",
              (students.isNotEmpty &&
                      invigilators.isNotEmpty &&
                      hallsWithBenches.isNotEmpty)
                  ? () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AllotmentScreen(
                            students: students,
                            invigilators: invigilators,
                            hallsWithBenches: hallsWithBenches,
                          ),
                        ),
                      );
                    }
                  : () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content:
                              Text("Please upload all data before allotment."),
                        ),
                      );
                    },
            ),
          ],
        ),
      ),
    );
  }

  /// Reusable Card
  Widget _buildCard(
      BuildContext context, IconData icon, String title, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 4,
        color: Colors.white,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 48, color: Colors.deepPurple),
              const SizedBox(height: 12),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
