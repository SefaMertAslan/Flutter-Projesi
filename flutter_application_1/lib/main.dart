import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: EmojiChangerScreen(),
    );
  }
}

class EmojiChangerScreen extends StatefulWidget {
  const EmojiChangerScreen({super.key});

  @override
  _EmojiChangerScreenState createState() => _EmojiChangerScreenState();
}

class _EmojiChangerScreenState extends State<EmojiChangerScreen> {
  final Random _random = Random();


  final List<String> _emojis = [
    "👑", "🤴", "👸", "🫅", "💂", "🎩", "🦁", "🔥", "💎", "⚔️",
    "🏆", "🥇", "🚀", "🦅", "🏰", "🛡️", "🕶️", "💰", "🥶", "😎"
  ];

  
  final List<Color> _colors = [
    Colors.red, Colors.blue, Colors.green, Colors.orange, Colors.purple,
    Colors.teal, Colors.pink, Colors.yellow, Colors.brown, Colors.cyan
  ];

  
  String _currentEmoji = "👑";
  Color _bgColor = Colors.black;
  Color _textColor = Colors.white;
  double _fontSize = 40;

  void _changeProperties() {
    setState(() {
      _currentEmoji = _emojis[_random.nextInt(_emojis.length)]; 
      _bgColor = _colors[_random.nextInt(_colors.length)]; 
      _textColor = _colors[_random.nextInt(_colors.length)]; 
      _fontSize = _random.nextDouble() * 50 + 30; 
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: _bgColor,
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_currentEmoji, style: TextStyle(fontSize: _fontSize, color: _textColor)),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: _changeProperties, child: const Text("Değiştir!")),
          ]
        ),
      ),
    );
    

  }

}