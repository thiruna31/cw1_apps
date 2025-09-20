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
  bool isDark = false;
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
    _controller.forward();
    _loadState();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadState() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      counter = prefs.getInt("counter") ?? 0;
      showFirstImage = prefs.getBool("showFirstImage") ?? true;
      isDark = prefs.getBool("isDark") ?? false;
    });
  }

  Future<void> _saveState() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt("counter", counter);
    await prefs.setBool("showFirstImage", showFirstImage);
    await prefs.setBool("isDark", isDark);
  }

  void _increment() {
    setState(() {
      counter++;
    });
    _saveState();
  }

  void _toggleImage() {
    setState(() {
      showFirstImage = !showFirstImage;
      _controller.forward(from: 0);
    });
    _saveState();
  }

  void _toggleTheme() {
    setState(() {
      isDark = !isDark;
    });
    _saveState();
  }

  void _reset() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirm Reset"),
        content: const Text("Do you really want to reset everything?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.clear();
              setState(() {
                counter = 0;
                showFirstImage = true;
                isDark = false;
              });
              Navigator.pop(context);
            },
            child: const Text("Reset"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: isDark ? ThemeData.dark() : ThemeData.light(),
      home: Scaffold(
        appBar: AppBar(title: const Text(" App")),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("Counter: $counter", style: const TextStyle(fontSize: 26)),
              const SizedBox(height: 22),
              FadeTransition(
                opacity: _animation,
                child: Image.network(
                  showFirstImage
                      ? "https://picsum.photos/200/300"
                      : "https://picsum.photos/200/301",
                  height: 200,
                ),
              ),
              const SizedBox(height: 22),
              ElevatedButton(
                onPressed: _increment,
                child: const Text("Increments"),
              ),
              ElevatedButton(
                onPressed: _toggleImage,
                child: const Text("Toggle Images"),
              ),
              ElevatedButton(
                onPressed: _toggleTheme,
                child: const Text("Toggle Themes"),
              ),
              ElevatedButton(
                onPressed: _reset,
                child: const Text("Reset"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
