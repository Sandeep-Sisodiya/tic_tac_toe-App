enum GameStatus { ongoing, win, draw }

class GameResult {
  final GameStatus status;
  final String? winner;
  const GameResult(this.status, [this.winner]);
}

class GameLogic {
  List<String> board = List.filled(9, '');
  String currentPlayer = 'X';
  List<int>? winningLine;
  Map<String, int> scores = {'X': 0, 'O': 0, 'D': 0};

  final List<List<int>> _winningCombinations = const [
    [0, 1, 2],
    [3, 4, 5],
    [6, 7, 8],
    [0, 3, 6],
    [1, 4, 7],
    [2, 5, 8],
    [0, 4, 8],
    [2, 4, 6],
  ];

  bool makeMove(int index) {
    if (board[index] != '' || getResult().status != GameStatus.ongoing) return false;
    board[index] = currentPlayer;
    final res = getResult();
    if (res.status == GameStatus.win) {
      winningLine = _getWinningLineForPlayer(currentPlayer);
      scores[currentPlayer] = scores[currentPlayer]! + 1;
    } else if (res.status == GameStatus.draw) {
      scores['D'] = scores['D']! + 1;
    } else {
      currentPlayer = currentPlayer == 'X' ? 'O' : 'X';
    }
    return true;
  }

  GameResult getResult() {
    for (var combo in _winningCombinations) {
      final a = board[combo[0]];
      final b = board[combo[1]];
      final c = board[combo[2]];
      if (a != '' && a == b && b == c) {
        return GameResult(GameStatus.win, a);
      }
    }
    if (!board.contains('')) {
      return const GameResult(GameStatus.draw);
    }
    return const GameResult(GameStatus.ongoing);
  }

  List<int>? _getWinningLineForPlayer(String player) {
    for (var combo in _winningCombinations) {
      if (board[combo[0]] == player && board[combo[1]] == player && board[combo[2]] == player) {
        return combo;
      }
    }
    return null;
  }

  void reset() {
    board = List.filled(9, '');
    currentPlayer = 'X';
    winningLine = null;
    scores = {'X': 0, 'O': 0, 'D': 0};
  }
}
