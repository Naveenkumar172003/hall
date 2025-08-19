import 'dart:math';
import 'package:flutter/material.dart';
import 'upload_students.dart';
import 'upload_invigilators.dart';
import 'upload_halls.dart';
import 'allotment_screen.dart';

// Entry point
void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Exam Hall Allotment',
      theme: ThemeData(primarySwatch: Colors.teal),
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: {
        '/': (context) => const LoginScreen(),
        '/uploadFlow': (context) => const UploadFlowScreen(),
      },
    );
  }
}

/// ------------------ ANIMATED BACKGROUND ------------------
class AnimatedBackground extends StatefulWidget {
  const AnimatedBackground({super.key});

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with TickerProviderStateMixin {
  late AnimationController _gradientController;
  late Animation<Color?> _color1;
  late Animation<Color?> _color2;
  late AnimationController _bubbleController;

  @override
  void initState() {
    super.initState();

    _gradientController =
        AnimationController(vsync: this, duration: const Duration(seconds: 8))
          ..repeat(reverse: true);

    _color1 = TweenSequence<Color?>([
      TweenSequenceItem(
          tween: ColorTween(begin: Colors.deepPurple, end: Colors.blue),
          weight: 1),
      TweenSequenceItem(
          tween: ColorTween(begin: Colors.blue, end: Colors.teal), weight: 1),
      TweenSequenceItem(
          tween: ColorTween(begin: Colors.teal, end: Colors.deepPurple),
          weight: 1),
    ]).animate(_gradientController);

    _color2 = TweenSequence<Color?>([
      TweenSequenceItem(
          tween: ColorTween(begin: Colors.orange, end: Colors.pink), weight: 1),
      TweenSequenceItem(
          tween: ColorTween(begin: Colors.pink, end: Colors.redAccent),
          weight: 1),
      TweenSequenceItem(
          tween: ColorTween(begin: Colors.redAccent, end: Colors.orange),
          weight: 1),
    ]).animate(_gradientController);

    _bubbleController =
        AnimationController(vsync: this, duration: const Duration(seconds: 20))
          ..repeat();
  }

  @override
  void dispose() {
    _gradientController.dispose();
    _bubbleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_gradientController, _bubbleController]),
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                _color1.value ?? Colors.blue,
                _color2.value ?? Colors.red,
              ],
            ),
          ),
          child: CustomPaint(
            size: MediaQuery.of(context).size,
            painter: BubblePainter(_bubbleController.value),
          ),
        );
      },
    );
  }
}

/// Bubble Painter
class BubblePainter extends CustomPainter {
  final double progress;
  BubblePainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withOpacity(0.15);

    for (int i = 0; i < 12; i++) {
      final dx = (size.width / 12) * i + 40 * sin(progress * 2 * pi + i);
      final dy = size.height -
          ((progress * size.height + i * 100) % size.height);

      canvas.drawCircle(Offset(dx, dy), 15 + (i % 4) * 6.0, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

/// ------------------ LOGIN SCREEN ------------------
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  String? _errorMessage;

  void _login() {
    if (_formKey.currentState!.validate()) {
      String username = _usernameController.text.trim();
      String password = _passwordController.text.trim();

      if (username == "admin" && password == "1234") {
        Navigator.pushReplacementNamed(context, '/uploadFlow');
      } else {
        setState(() {
          _errorMessage = "Invalid username or password";
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          const AnimatedBackground(),
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 350),
                child: Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 8,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text("🎓", style: TextStyle(fontSize: 64)),
                          const SizedBox(height: 12),
                          const Text(
                            "Exam Hall Allotment",
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 20),
                          TextFormField(
                            controller: _usernameController,
                            decoration: InputDecoration(
                              labelText: "Username",
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            validator: (val) =>
                                val!.isEmpty ? "Enter username" : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _passwordController,
                            obscureText: true,
                            decoration: InputDecoration(
                              labelText: "Password",
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            validator: (val) =>
                                val!.isEmpty ? "Enter password" : null,
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                backgroundColor: Colors.blue,
                              ),
                              onPressed: _login,
                              child: const Text(
                                "Login",
                                style: TextStyle(
                                    fontSize: 16, color: Colors.white),
                              ),
                            ),
                          ),
                          if (_errorMessage != null) ...[
                            const SizedBox(height: 10),
                            Text(
                              _errorMessage!,
                              style: const TextStyle(
                                color: Colors.red,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// ------------------ UPLOAD FLOW ------------------
class UploadFlowScreen extends StatefulWidget {
  const UploadFlowScreen({super.key});

  @override
  State<UploadFlowScreen> createState() => _UploadFlowScreenState();
}

class _UploadFlowScreenState extends State<UploadFlowScreen> {
  List<List<String>> students = [];
  List<List<String>> invigilators = [];
  Map<String, int> hallsWithBenches = {};

  void _navigateAndStoreData(
      BuildContext context, Widget screen, Function(dynamic) onResult) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => screen),
    );
    if (result != null) {
      onResult(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Exam Hall Allotment'),
        backgroundColor: Colors.teal,
        automaticallyImplyLeading: false,
      ),
      body: Stack(
        children: [
          const AnimatedBackground(),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: () => _navigateAndStoreData(
                        context, const UploadStudents(), (data) {
                      setState(() => students = data);
                    }),
                    child: const Text('Upload Students'),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => _navigateAndStoreData(
                        context, const UploadInvigilators(), (data) {
                      setState(() => invigilators = data);
                    }),
                    child: const Text('Upload Invigilators'),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () => _navigateAndStoreData(
                        context, const UploadHalls(), (data) {
                      setState(() => hallsWithBenches = data);
                    }),
                    child: const Text('Upload Halls'),
                  ),
                  const SizedBox(height: 40),
                  ElevatedButton(
                    onPressed: students.isNotEmpty &&
                            invigilators.isNotEmpty &&
                            hallsWithBenches.isNotEmpty
                        ? () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AllotmentScreen(
                                  students: students,
                                  invigilators: invigilators,
                                  hallsWithBenches: hallsWithBenches,
                                ),
                              ),
                            );
                          }
                        : null,
                    child: const Text('Generate Allotment'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
