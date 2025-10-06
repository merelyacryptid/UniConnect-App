import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'pages/profile.dart';
import 'pages/calendar.dart';
import 'pages/home.dart';
import 'services/rsvp_service.dart';

import 'pages/schedule.dart';
import 'pages/clubs.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Get the current logged-in user ID from FirebaseAuth
  final userId = FirebaseAuth.instance.currentUser?.uid;
  if (userId != null) {
    RsvpService().initialize(userId);
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UniConnect App',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        textTheme: GoogleFonts.robotoTextTheme(),
      ),
      home: const LoginPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// ------------------ LOGIN PAGE ------------------
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  String? _errorMessage;

  Future<void> _login() async {
    final inputUsername = _usernameController.text.trim();
    final inputPassword = _passwordController.text;

    final usersRef = FirebaseFirestore.instance.collection('users');
    final snapshot = await usersRef.where('name', isEqualTo: inputUsername).get();

    if (snapshot.docs.isEmpty) {
      setState(() => _errorMessage = 'Invalid username');
      return;
    }

    final userData = snapshot.docs.first.data();
    if (userData['password'] != inputPassword) {
      setState(() => _errorMessage = 'Incorrect password');
      return;
    }

    setState(() => _errorMessage = null);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => HomePage(currentUserId: snapshot.docs.first.id),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 1, 18, 48),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'UniConnect',
                  style: GoogleFonts.roboto(
                      fontSize: 33,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Text(
                  'Welcome back, please enter your details to log in!',
                  style: GoogleFonts.roboto(
                    fontSize: 16,
                    color: Colors.white70,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 50),
                // Username
                TextFormField(
                  controller: _usernameController,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    labelText: 'Username',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your username';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                // Password
                TextFormField(
                  controller: _passwordController,
                  style: const TextStyle(color: Colors.white),
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.lock),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your password';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                if (_errorMessage != null)
                  Text(
                    _errorMessage!,
                    style: const TextStyle(color: Colors.red),
                  ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: const Color.fromARGB(255, 0, 38, 255),
                        foregroundColor: Colors.white),
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        _login();
                      }
                    },
                    child: const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12.0),
                      child: Text('Login', style: TextStyle(fontSize: 18)),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Don't have an account? ",
                      style: TextStyle(color: Colors.white70),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const SignUpPage()),
                        );
                      },
                      child: const Text(
                        'Sign Up',
                        style: TextStyle(
                          color: Color.fromARGB(255, 151, 14, 243),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ------------------ SIGN UP PAGE ------------------
class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _batchController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  final List<String> _allInterests = ["Sports", "Music", "Coding", "Dance", "Debate"];
  final List<String> _selectedInterests = [];
  final Set<String> _selectedFriends = {};

  Future<void> _signUp() async {
    if (!_formKey.currentState!.validate()) return;

    final usersRef = FirebaseFirestore.instance.collection('users');

    // Generate sequential ID
    final snapshot = await usersRef.get();
    int maxId = 0;
    for (var doc in snapshot.docs) {
      final numPart = int.tryParse(doc.id.substring(1)) ?? 0;
      if (numPart > maxId) maxId = numPart;
    }
    final newId = 'u${maxId + 1}';

    final newUser = {
      'id': newId,
      'name': _nameController.text.trim(),
      'password': _passwordController.text,
      'batch': _batchController.text,
      'interests': _selectedInterests,
      'friends': _selectedFriends.toList(),
      'timetable': {},
      'rsvpEvents': [],
    };

    await usersRef.doc(newId).set(newUser);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("User ${newUser['name']} created successfully!")),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 2, 28, 72),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 50),
            const Text("Create Account", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 10),
            const Text("Start your journey with us", style: TextStyle(fontSize: 16, color: Colors.white70)),
            const SizedBox(height: 40),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nameController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(labelText: "Username", labelStyle: TextStyle(color: Colors.white70), border: OutlineInputBorder()),
                    validator: (val) => val == null || val.isEmpty ? "Enter username" : null,
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _batchController,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(labelText: "Batch (Year)", labelStyle: TextStyle(color: Colors.white70), border: OutlineInputBorder()),
                    keyboardType: TextInputType.number,
                    validator: (val) => val == null || val.isEmpty ? "Enter batch" : null,
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: true,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(labelText: "Password", labelStyle: TextStyle(color: Colors.white70), border: OutlineInputBorder()),
                    validator: (val) => val == null || val.isEmpty ? "Enter password" : null,
                  ),
                  const SizedBox(height: 20),
                  Align(alignment: Alignment.centerLeft, child: const Text("Select Interests:", style: TextStyle(color: Colors.white))),
                  Column(
                    children: _allInterests.map((interest) {
                      return CheckboxListTile(
                        title: Text(interest, style: const TextStyle(color: Colors.white)),
                        value: _selectedInterests.contains(interest),
                        onChanged: (bool? selected) {
                          setState(() {
                            if (selected == true) _selectedInterests.add(interest);
                            else _selectedInterests.remove(interest);
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  Align(alignment: Alignment.centerLeft, child: const Text("Select Friends:", style: TextStyle(color: Colors.white))),
                  FutureBuilder(
                    future: FirebaseFirestore.instance.collection('users').get(),
                    builder: (context, snapshot) {
                      if (!snapshot.hasData) return const CircularProgressIndicator();
                      final users = snapshot.data!.docs;
                      return Column(
                        children: users.map<Widget>((u) {
                          final userId = u.id;
                          final userName = u['name'];
                          return CheckboxListTile(
                            title: Text("$userName ($userId)", style: const TextStyle(color: Colors.white)),
                            value: _selectedFriends.contains(userId),
                            onChanged: (bool? selected) {
                              setState(() {
                                if (selected == true) _selectedFriends.add(userId);
                                else _selectedFriends.remove(userId);
                              });
                            },
                          );
                        }).toList(),
                      );
                    },
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _signUp,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12.0),
                        child: Text("Sign Up", style: TextStyle(fontSize: 18)),
                      ),
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

// ------------------ HOME PAGE ------------------
class HomePage extends StatefulWidget {
  final String currentUserId;
  const HomePage({super.key, required this.currentUserId});

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;
  late List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      HomeScreen(currentUserId: widget.currentUserId), // Home
      EventsPage(), // Schedule
      ClubsPage(),    // Clubs
      CalendarPage(userId: widget.currentUserId), // Calendar
      ProfilePage(userId: widget.currentUserId),  // Profile
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF121417),
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF1976D2),
        unselectedItemColor: Colors.grey[600],
        selectedLabelStyle: const TextStyle(fontSize: 12),
        unselectedLabelStyle: const TextStyle(fontSize: 12),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home, size: 24), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.schedule, size: 24), label: 'Schedule'),
          BottomNavigationBarItem(icon: Icon(Icons.people, size: 24), label: 'Clubs'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_today, size: 24), label: 'Calendar'),
          BottomNavigationBarItem(icon: Icon(Icons.person, size: 24), label: 'Profile'),
        ],
      ),
    );
  }
}
