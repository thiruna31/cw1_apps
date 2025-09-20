import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with SingleTickerProviderStateMixin {
  int counter = 0;
  bool showFirstImage = true;
  bool isDarkMode = false;
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _loadState();
  }

  Future<void> _loadState() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      counter = prefs.getInt('counter') ?? 0;
      showFirstImage = prefs.getBool('image') ?? true;
      isDarkMode = prefs.getBool('theme') ?? false;
    });
    _controller.forward(from: 0);
  }

  Future<void> _saveState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('counter', counter);
    await prefs.setBool('image', showFirstImage);
    await prefs.setBool('theme', isDarkMode);
  }

  void _increment() {
    setState(() {
      counter = (counter < 40) ? counter + 1 : 0;
    });
    _saveState();
  }

  void _toggleImage() {
    setState(() {
      showFirstImage = !showFirstImage;
    });
    _controller.forward(from: 0);
    _saveState();
  }

  void _toggleTheme() {
    setState(() {
      isDarkMode = !isDarkMode;
    });
    _saveState();
  }

  void _resetCounter() {
    setState(() {
      counter = 0;
    });
    _saveState();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(
        brightness: isDarkMode ? Brightness.dark : Brightness.light,
        scaffoldBackgroundColor: isDarkMode ? Colors.black : null,
        appBarTheme: AppBarTheme(backgroundColor: isDarkMode ? Colors.black : null),
        colorScheme: isDarkMode
            ? const ColorScheme.dark(
                primary: Colors.grey,
                onPrimary: Colors.white,
                secondary: Colors.grey,
              )
            : null,
      ),
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        appBar: AppBar(title: const Text("CwApp")),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Counter: $counter",
                style: TextStyle(
                  fontSize: 24,
                  color: isDarkMode ? Colors.white : Colors.black,
                ),
              ),
              const SizedBox(height: 22),
              ElevatedButton(onPressed: _increment, child: const Text("Increment")),
              const SizedBox(height: 22),
              FadeTransition(
                opacity: _animation,
                child: Image.network(
                  showFirstImage
                      ? "https://media.istockphoto.com/id/171585034/photo/us-capitol.jpg?s=612x612&w=0&k=20&c=TvBzb9dYxOM7C_LSnaBC4jzvPDjbv9xGanijwqv05fg="
                      : "https://media.istockphoto.com/id/1406960186/photo/the-skyline-of-new-york-city-united-states.jpg?s=612x612&w=0&k=20&c=yZJXNdzq3d5bKgvVzPBahBujpbVUXFyjyl9FN9L7esM=",
                  width: 260,
                  height: 210,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 22),
              ElevatedButton(onPressed: _toggleImage, child: const Text("Toggle Images")),
              const SizedBox(height: 22),
              ElevatedButton(onPressed: _toggleTheme, child: const Text("Toggle Themes")),
              const SizedBox(height: 22),
              ElevatedButton(onPressed: _resetCounter, child: const Text("Reset Counter")),
            ],
          ),
        ),
      ),
    );
  }
}
