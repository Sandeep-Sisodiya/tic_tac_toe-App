import 'package:flutter/material.dart';
import 'dart:async';
import '../utils/game_logic.dart';
import '../widgets/board_tile.dart';
import '../widgets/score_board.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GameLogic _logic = GameLogic();
  int roundCount = 1;
  bool showCountdown = false;
  int countdownValue = 3;
  Timer? _countdownTimer;
  bool isManualReset = false;
  bool showStartPopup = true; // show "Let's Play" initially
  bool firstGameStarted = false; // Track if Round 1 has started



  @override
  void initState() {
    super.initState();

    // Show "Let's Play" popup for 2 seconds
    Future.delayed(const Duration(milliseconds: 3300), () {
      setState(() {
        showStartPopup = false;
        firstGameStarted = true; // Round 1 is now ready
      });
      _logic.board = List.filled(9, '');
      _logic.currentPlayer = 'X';
      _logic.winningLine = null;
      // Do NOT call _startNextGameCountdown yet; Round 1 begins normally
    });
  }




  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _onTileTap(int index) {
    if (_logic.makeMove(index)) {
      final result = _logic.getResult();
      setState(() {});

      if (result.status != GameStatus.ongoing) {
        // Only start next round countdown if first round has already been played
        if (firstGameStarted) {
          _startNextGameCountdown();
        }
      }
    }
  }

  void _restart() {
    isManualReset = true;
    _startNextGameCountdown(resetAll: true);
  }

  String countdownMessage = 'Next Round Starting In';

  void _startNextGameCountdown({bool resetAll = false}) async {
    // Set overlay message
    countdownMessage = resetAll ? 'Next Game Starting In' : 'Next Round Starting In';

    // First show winning line or draw for 1-2 seconds
    await Future.delayed(const Duration(seconds: 2));

    countdownValue = 3;
    setState(() {
      showCountdown = true;
    });

    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        countdownValue--;
      });

      if (countdownValue == 0) {
        timer.cancel();
        setState(() {
          showCountdown = false;

          if (resetAll && isManualReset) {
            _logic.reset(); // resets board & scores
            roundCount = 1;
            isManualReset = false;
          } else {
            // Keep scores cumulative
            _logic.board = List.filled(9, '');
            _logic.currentPlayer = 'X';
            _logic.winningLine = null;
            roundCount++;
          }
        });
      }
    });
  }


  @override
  Widget build(BuildContext context) {
    final winnerLine = _logic.winningLine;
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      // Gradient AppBar
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(60),
        child: AppBar(
          flexibleSpace: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.black12, Colors.blueGrey, Colors.black12],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          title: const Text(
            '🎗️ Tic Tac Toe 🎗️',
            // 🤝🤛🤜👉👈🎗️📀💡📉⭐🔱
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          centerTitle: true,
          elevation: 4,
        ),
      ),
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Top Image
                    Image.asset(
                      'assets/tic.png',
                      width: screenWidth * 0.6,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 12),

                    // Round number
                    Text(
                      'Round $roundCount',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.amber,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Scoreboard
                    ScoreBoard(scores: _logic.scores, current: _logic.currentPlayer),
                    const SizedBox(height: 20),

                    // Board
                    Center(
                      child: SizedBox(
                        width: screenWidth * 0.9,
                        height: screenWidth * 0.9,
                        child: GridView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                          ),
                          itemCount: 9,
                          itemBuilder: (context, index) {
                            final val = _logic.board[index];
                            final highlight = winnerLine != null && winnerLine.contains(index);
                            return BoardTile(
                              index: index,
                              value: val,
                              highlight: highlight,
                              onTap: () => _onTileTap(index),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Current player and Reset button together
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Current: ',
                          style: TextStyle(fontSize: 18),
                        ),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          transitionBuilder: (child, anim) =>
                              ScaleTransition(scale: anim, child: child),
                          child: Text(
                            _logic.currentPlayer,
                            key: ValueKey(_logic.currentPlayer),
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              color: _logic.currentPlayer == 'X'
                                  ? Colors.cyanAccent
                                  : Colors.pinkAccent, // X = cyan, O = pink
                            ),
                          ),
                        ),

                        const SizedBox(width: 40),
                        GestureDetector(
                          onTap: _restart,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Colors.black12, Colors.blueGrey, Colors.black12],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Colors.white, width: 2), // White border
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black26,
                                  offset: Offset(2, 4),
                                  blurRadius: 6,
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                Icon(Icons.refresh, color: Colors.white),
                                SizedBox(width: 8),
                                Text(
                                  'Reset All',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )

                      ],
                    ),
                    const SizedBox(height: 12),

                    // Status
                    _buildStatusArea(),
                  ],
                ),
              ),
            ),

            if (showStartPopup)
              Container(
                color: Colors.black.withOpacity(0.7),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Text(
                        "Let's Play!",
                        style: TextStyle(
                          color: Colors.amber,
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

            // Countdown overlay
            // Countdown overlay
            if (showCountdown)
              Container(
                color: Colors.black.withOpacity(0.7),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        countdownMessage, // dynamically set message
                        style: const TextStyle(color: Colors.white, fontSize: 18),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        '$countdownValue',
                        style: const TextStyle(
                          fontSize: 50,
                          color: Colors.amber,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

          ],
        ),
      ),
    );
  }

  Widget _buildStatusArea() {
    final result = _logic.getResult();
    if (result.status == GameStatus.ongoing) {
      return const SizedBox(height: 0); // no status needed
    } else if (result.status == GameStatus.draw) {
      return const Text(
        "It's a Draw!",
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      );
    } else {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.celebration, color: Colors.amber),
          const SizedBox(width: 6),
          Text(
            '${result.winner} wins!',
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
        ],
      );
    }
  }
}
