import 'package:flutter/material.dart';
import 'dashboard_card.dart'; // If in lib folder

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Home Page'),
        backgroundColor: Colors.blue.shade700,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: const [
              // Logo Image at the Top
              SizedBox(height: 20),
              Image(
                image: AssetImage('assets/logo.png'),
                width: 120,
                height: 120,
              ),
              SizedBox(height: 30),

              // Dashboard Cards
              DashboardCard(
                title: 'Total Students',
                value: '120',
                icon: Icons.people,
                color: Colors.blue,
              ),
              SizedBox(height: 16),
              DashboardCard(
                title: 'Total Halls',
                value: '8',
                icon: Icons.meeting_room,
                color: Colors.teal,
              ),
              SizedBox(height: 16),
              DashboardCard(
                title: 'Remaining Capacity',
                value: '40',
                icon: Icons.event_seat,
                color: Colors.deepPurple,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
