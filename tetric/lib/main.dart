import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';

void main() {
  runApp(const TetrisApp());
}

class TetrisApp extends StatelessWidget {
  const TetrisApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tetris',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.purple,
        scaffoldBackgroundColor: const Color(0xFF0a0e27),
        fontFamily: 'Monospace',
      ),
      home: const SplashScreen(),
    );
  }
}

// Splash Screen
class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeIn),
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );

    _controller.forward();

    Timer(const Duration(seconds: 3), () {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const TetrisGame()),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0a0e27), Color(0xFF1a1f3a), Color(0xFF2d1b69)],
          ),
        ),
        child: Center(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.purple.withOpacity(0.5),
                          blurRadius: 30,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.videogame_asset,
                      size: 100,
                      color: Colors.purpleAccent,
                    ),
                  ),
                  const SizedBox(height: 30),
                  ShaderMask(
                    shaderCallback: (bounds) => const LinearGradient(
                      colors: [Colors.purple, Colors.pink, Colors.blue],
                    ).createShader(bounds),
                    child: const Text(
                      'TETRIS',
                      style: TextStyle(
                        fontSize: 60,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 8,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Loading...',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white.withOpacity(0.7),
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Tetris Pieces
class TetrisPiece {
  final List<List<int>> shape;
  final Color color;

  TetrisPiece(this.shape, this.color);

  static final List<TetrisPiece> pieces = [
    TetrisPiece([[1, 1, 1, 1]], Colors.cyan), // I
    TetrisPiece([[1, 1], [1, 1]], Colors.yellow), // O
    TetrisPiece([[0, 1, 0], [1, 1, 1]], Colors.purple), // T
    TetrisPiece([[1, 1, 0], [0, 1, 1]], Colors.red), // S
    TetrisPiece([[0, 1, 1], [1, 1, 0]], Colors.green), // Z
    TetrisPiece([[1, 0, 0], [1, 1, 1]], Colors.orange), // L
    TetrisPiece([[0, 0, 1], [1, 1, 1]], Colors.blue), // J
  ];

  List<List<int>> rotate() {
    int rows = shape.length;
    int cols = shape[0].length;
    List<List<int>> rotated = List.generate(cols, (_) => List.filled(rows, 0));

    for (int i = 0; i < rows; i++) {
      for (int j = 0; j < cols; j++) {
        rotated[j][rows - 1 - i] = shape[i][j];
      }
    }
    return rotated;
  }
}

// Main Game
class TetrisGame extends StatefulWidget {
  const TetrisGame({Key? key}) : super(key: key);

  @override
  State<TetrisGame> createState() => _TetrisGameState();
}

class _TetrisGameState extends State<TetrisGame> {
  static const int rows = 20;
  static const int cols = 10;

  late List<List<Color?>> board;
  late TetrisPiece currentPiece;
  late List<List<int>> currentShape;
  int currentX = 3;
  int currentY = 0;

  int score = 0;
  int level = 1;
  int linesCleared = 0;
  bool isPlaying = false;
  bool isPaused = false;
  bool gameOver = false;

  Timer? gameTimer;
  Random random = Random();

  @override
  void initState() {
    super.initState();
    initBoard();
  }

  void initBoard() {
    board = List.generate(rows, (_) => List.filled(cols, null));
    spawnPiece();
  }

  void spawnPiece() {
    currentPiece = TetrisPiece.pieces[random.nextInt(TetrisPiece.pieces.length)];
    currentShape = currentPiece.shape;
    currentX = cols ~/ 2 - currentShape[0].length ~/ 2;
    currentY = 0;

    if (!canMove(currentX, currentY)) {
      setState(() {
        gameOver = true;
        isPlaying = false;
      });
      gameTimer?.cancel();
    }
  }

  bool canMove(int newX, int newY) {
    for (int i = 0; i < currentShape.length; i++) {
      for (int j = 0; j < currentShape[i].length; j++) {
        if (currentShape[i][j] == 1) {
          int boardX = newX + j;
          int boardY = newY + i;

          if (boardX < 0 || boardX >= cols || boardY >= rows) return false;
          if (boardY >= 0 && board[boardY][boardX] != null) return false;
        }
      }
    }
    return true;
  }

  void moveLeft() {
    if (canMove(currentX - 1, currentY)) {
      setState(() => currentX--);
    }
  }

  void moveRight() {
    if (canMove(currentX + 1, currentY)) {
      setState(() => currentX++);
    }
  }

  void moveDown() {
    if (canMove(currentX, currentY + 1)) {
      setState(() => currentY++);
    } else {
      mergePiece();
      clearLines();
      spawnPiece();
    }
  }

  void hardDrop() {
    while (canMove(currentX, currentY + 1)) {
      currentY++;
    }
    mergePiece();
    clearLines();
    spawnPiece();
    setState(() {});
  }

  void rotate() {
    List<List<int>> rotated = [];
    int rows = currentShape.length;
    int cols = currentShape[0].length;

    for (int j = 0; j < cols; j++) {
      List<int> newRow = [];
      for (int i = rows - 1; i >= 0; i--) {
        newRow.add(currentShape[i][j]);
      }
      rotated.add(newRow);
    }

    if (canMoveWithShape(currentX, currentY, rotated)) {
      setState(() => currentShape = rotated);
    }
  }

  bool canMoveWithShape(int newX, int newY, List<List<int>> shape) {
    for (int i = 0; i < shape.length; i++) {
      for (int j = 0; j < shape[i].length; j++) {
        if (shape[i][j] == 1) {
          int boardX = newX + j;
          int boardY = newY + i;

          if (boardX < 0 || boardX >= cols || boardY >= rows) return false;
          if (boardY >= 0 && board[boardY][boardX] != null) return false;
        }
      }
    }
    return true;
  }

  void mergePiece() {
    for (int i = 0; i < currentShape.length; i++) {
      for (int j = 0; j < currentShape[i].length; j++) {
        if (currentShape[i][j] == 1) {
          int boardY = currentY + i;
          int boardX = currentX + j;
          if (boardY >= 0 && boardY < rows) {
            board[boardY][boardX] = currentPiece.color;
          }
        }
      }
    }
  }

  void clearLines() {
    int cleared = 0;
    for (int i = rows - 1; i >= 0; i--) {
      if (board[i].every((cell) => cell != null)) {
        board.removeAt(i);
        board.insert(0, List.filled(cols, null));
        cleared++;
        i++;
      }
    }

    if (cleared > 0) {
      setState(() {
        linesCleared += cleared;
        score += cleared * 2 * level;
        level = (linesCleared ~/ 10) + 1;
      });
    }
  }

  void startGame() {
    if (gameOver) {
      initBoard();
      setState(() {
        score = 0;
        level = 1;
        linesCleared = 0;
        gameOver = false;
      });
    }

    setState(() {
      isPlaying = true;
      isPaused = false;
    });

    gameTimer?.cancel();
    gameTimer = Timer.periodic(
      Duration(milliseconds: max(100, 500 - (level * 30))),
          (_) {
        if (!isPaused) moveDown();
      },
    );
  }

  void pauseGame() {
    setState(() => isPaused = !isPaused);
  }

  @override
  void dispose() {
    gameTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0a0e27), Color(0xFF1a1f3a)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildStatCard('SCORE', score.toString(), Colors.purple),
                    _buildStatCard('LEVEL', level.toString(), Colors.blue),
                    _buildStatCard('LINES', linesCleared.toString(), Colors.pink),
                  ],
                ),
              ),

              // Game Board
              Expanded(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: cols / rows,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: Colors.purpleAccent, width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.purpleAccent.withOpacity(0.5),
                            blurRadius: 20,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Stack(
                          children: [
                            _buildBoard(),
                            if (gameOver) _buildGameOverOverlay(),
                            if (!isPlaying && !gameOver) _buildStartOverlay(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),

              // Controls
              if (isPlaying && !gameOver)
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildControlButton(Icons.arrow_back, moveLeft),
                      _buildControlButton(Icons.arrow_downward, moveDown),
                      _buildControlButton(Icons.rotate_right, rotate),
                      _buildControlButton(Icons.arrow_forward, moveRight),
                      _buildControlButton(Icons.vertical_align_bottom, hardDrop),
                    ],
                  ),
                ),

              // Action Buttons
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (!isPlaying || gameOver)
                      _buildActionButton(
                        gameOver ? 'RESTART' : 'START',
                        startGame,
                        Colors.green,
                      ),
                    if (isPlaying && !gameOver) ...[
                      _buildActionButton(
                        isPaused ? 'RESUME' : 'PAUSE',
                        pauseGame,
                        Colors.orange,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBoard() {
    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: cols,
      ),
      itemCount: rows * cols,
      itemBuilder: (context, index) {
        int row = index ~/ cols;
        int col = index % cols;

        Color? cellColor = board[row][col];

        // Check if current piece occupies this cell
        if (isPlaying && !gameOver) {
          for (int i = 0; i < currentShape.length; i++) {
            for (int j = 0; j < currentShape[i].length; j++) {
              if (currentShape[i][j] == 1 &&
                  currentY + i == row &&
                  currentX + j == col) {
                cellColor = currentPiece.color;
              }
            }
          }
        }

        return Container(
          margin: const EdgeInsets.all(1),
          decoration: BoxDecoration(
            color: cellColor ?? Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(3),
            boxShadow: cellColor != null
                ? [
              BoxShadow(
                color: cellColor.withOpacity(0.5),
                blurRadius: 4,
              ),
            ]
                : null,
          ),
        );
      },
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.3), color.withOpacity(0.1)],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 2),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton(IconData icon, VoidCallback onPressed) {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [Colors.purple.withOpacity(0.6), Colors.blue.withOpacity(0.6)],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.purple.withOpacity(0.3),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: IconButton(
        icon: Icon(icon),
        color: Colors.white,
        iconSize: 30,
        onPressed: onPressed,
      ),
    );
  }

  Widget _buildActionButton(String text, VoidCallback onPressed, Color color) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
        elevation: 5,
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          letterSpacing: 2,
        ),
      ),
    );
  }

  Widget _buildStartOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.7),
      child: const Center(
        child: Text(
          'Press START to Play',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildGameOverOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.8),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'GAME OVER',
              style: TextStyle(
                color: Colors.red,
                fontSize: 40,
                fontWeight: FontWeight.bold,
                letterSpacing: 4,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Final Score: $score',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
              ),
            ),
          ],
        ),
      ),
    );
  }
}