import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(MouseGameApp());
}

class MouseGameApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fare Yakalama Oyunu',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.deepPurple,
        textTheme: TextTheme(bodyMedium: TextStyle(fontSize: 16)),
      ),
      home: HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  final TextEditingController _controller = TextEditingController();

  void _startGame(BuildContext context) {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => GamePage(playerName: name)),
    );
  }

  void _openLeaderboard(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => LeaderboardPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.deepPurple.shade400, Colors.deepPurple.shade900],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Fare Yakalama Oyunu",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.2,
                  ),
                ),
                SizedBox(height: 50),
                TextField(
                  controller: _controller,
                  style: TextStyle(color: Colors.white, fontSize: 20),
                  decoration: InputDecoration(
                    hintText: "Adınızı Girin",
                    hintStyle: TextStyle(color: Colors.white70),
                    filled: true,
                    fillColor: Colors.deepPurple.shade700.withOpacity(0.6),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                    prefixIcon: Icon(Icons.person, color: Colors.white70),
                  ),
                ),
                SizedBox(height: 40),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    icon: Icon(Icons.play_arrow, size: 28),
                    label: Text("Oyuna Başla"),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      textStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      side: BorderSide(color: Color.fromARGB(179, 1, 0, 0)),
                    foregroundColor: Color.fromARGB(255, 15, 11, 11),
                    ),
                    onPressed: () => _startGame(context),
                  ),
                ),
                SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  icon: Icon(Icons.leaderboard),
                  label: Text("Liderlik Tablosu"),
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    textStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    side: BorderSide(color: Color.fromARGB(179, 1, 0, 0)),
                    foregroundColor: Color.fromARGB(255, 15, 11, 11),
                  ),
                  onPressed: () => _openLeaderboard(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class GamePage extends StatefulWidget {
  final String playerName;
  GamePage({required this.playerName});

  @override
  _GamePageState createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> with SingleTickerProviderStateMixin {
  int score = 0;
  double mouseX = 100;
  double mouseY = 100;
  final Random random = Random();

  Timer? _timer;
  int timeLeft = 30;
  bool gameStarted = false;
  bool gameEnded = false;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController =
        AnimationController(vsync: this, duration: Duration(seconds: 1));
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(_animationController);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final size = MediaQuery.of(context).size;
    _startGame(size);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animationController.dispose();
    super.dispose();
  }

  void _startGame(Size screenSize) {
    setState(() {
      score = 0;
      timeLeft = 30;
      gameStarted = true;
      gameEnded = false;
      _animationController.reset();
    });

    _timer?.cancel();
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      setState(() {
        timeLeft--;
        if (timeLeft <= 0) {
          gameStarted = false;
          gameEnded = true;
          _timer?.cancel();
          _saveScore();
          _animationController.forward();
        }
      });
    });

    _moveMouse(screenSize);
  }

  void _moveMouse(Size screenSize) {
    if (!gameStarted) return;
    setState(() {
      mouseX = random.nextDouble() * (screenSize.width - 80);
      mouseY = random.nextDouble() * (screenSize.height - 180);
      score++;
    });
  }

  void _saveScore() async {
    await FirebaseFirestore.instance.collection('scores').add({
      'name': widget.playerName,
      'score': score,
      'date': Timestamp.now(),
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(widget.playerName),
      ),
      body: Stack(
        children: [
          Positioned(
            top: 16,
            left: 16,
            right: 16,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Skor: $score", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text("Süre: $timeLeft", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          if (gameStarted)
            Positioned(
              left: mouseX,
              top: mouseY,
              child: GestureDetector(
                onTap: () => _moveMouse(screenSize),
                child: Container(
                  decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        color: Colors.deepPurple.withOpacity(0.6),
                        blurRadius: 12,
                        spreadRadius: 2,
                        offset: Offset(0, 3),
                      )
                    ],
                  ),
                  child: Image.asset('assets/mouse.png', width: 80, height: 80),
                ),
              ),
            ),
          if (gameEnded)
            Center(
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Oyun Bitti!\nSkorun: $score',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple,
                      ),
                    ),
                    SizedBox(height: 30),
                    ElevatedButton.icon(
                      icon: Icon(Icons.replay),
                      label: Text('Tekrar Oyna'),
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(horizontal: 30, vertical: 14),
                        textStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      onPressed: () => _startGame(screenSize),
                    ),
                    SizedBox(height: 20),
                    OutlinedButton.icon(
                      icon: Icon(Icons.exit_to_app),
                      label: Text('Ana Menü'),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(horizontal: 30, vertical: 14),
                        textStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      onPressed: () => Navigator.pop(context),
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

class LeaderboardPage extends StatelessWidget {
  const LeaderboardPage({super.key});

  Future<List<Map<String, dynamic>>> _fetchTopScores() async {
    final snapshot = await FirebaseFirestore.instance
        .collection('scores')
        .orderBy('score', descending: true)
        .limit(10)
        .get();

    return snapshot.docs.map((doc) => doc.data()).toList();
  }

  String _formatDate(Timestamp timestamp) {
    final date = timestamp.toDate();
    return DateFormat('dd.MM.yyyy HH:mm').format(date);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Liderlik Tablosu")),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _fetchTopScores(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text("Henüz veri yok."));
          }

          final scores = snapshot.data!;
          return ListView.separated(
            padding: EdgeInsets.all(16),
            itemCount: scores.length,
            separatorBuilder: (_, __) => Divider(),
            itemBuilder: (context, index) {
              final score = scores[index];
              return ListTile(
                leading: CircleAvatar(child: Text("${index + 1}")),
                title: Text(score['name'] ?? "Bilinmeyen"),
                subtitle: Text("Tarih: ${_formatDate(score['date'])}"),
                trailing: Text("Skor: ${score['score']}"),
              );
            },
          );
        },
      ),
    );
  }
}
