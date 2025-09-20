import 'dart:io';
import 'dart:math';

void main() {
  stdout.writeln('=== Крестики-нолики ===');
  do {
    final mode = _askMode();
    final n = _askBoardSize(3, 9);
    final board = List.generate(n, (_) => List.filled(n, ' '));
    final players = ['X', 'O'];
    final rnd = Random();
    String current = players[rnd.nextInt(2)];
    final vsBot = (mode == 2);
    final human = 'X';
    final bot = 'O';

    stdout.writeln('Первым ходит: $current');
    String? winner;

    while (true) {
      _printBoard(board);
      if (!vsBot || current == human) {
        stdout.writeln(
          "$current ходит. Введите строку и столбец (например, 1 2):",
        );
        final move = _readMove(n);
        if (board[move.$1][move.$2] != ' ') {
          stdout.writeln('Клетка занята, попробуйте снова.');
          continue;
        }
        board[move.$1][move.$2] = current;
      } else {
        final m = _botMove(board, bot, human);
        board[m.$1][m.$2] = current;
        stdout.writeln("Ход бота: ${m.$1 + 1} ${m.$2 + 1}");
      }

      if (_isWin(board, current)) {
        winner = current;
        _printBoard(board);
        stdout.writeln('$winner виннн!');
        break;
      }
      if (_isDraw(board)) {
        _printBoard(board);
        stdout.writeln('Ничья!');
        break;
      }

      current = (current == 'X') ? 'O' : 'X';
    }
  } while (_askYesNo('Сыграть ещё раз? (y/n): '));
  stdout.writeln('Спасибо за игру!');
}

void _printBoard(List<List<String>> b) {
  final n = b.length;
  final header = List.generate(n, (i) => '${i + 1}').join(' ');
  stdout.writeln('   $header');
  for (int i = 0; i < n; i++) {
    final row = b[i].map((c) => c == ' ' ? '.' : c).join(' ');
    stdout.writeln('${i + 1}  $row');
  }
}

int _askMode() {
  while (true) {
    stdout.writeln('Выберите режим:');
    stdout.writeln('1) Игрок vs Игрок');
    stdout.writeln('2) Игрок vs Робот');
    stdout.write('Ваш выбор (1-2): ');
    final s = stdin.readLineSync()?.trim() ?? '';
    final v = int.tryParse(s);
    if (v == 1 || v == 2) return v!;
    stdout.writeln('Неверный выбор, попробуйте ещё раз.');
  }
}

int _askBoardSize(int min, int max) {
  while (true) {
    stdout.write('Введите размер поля ($min-$max): ');
    final s = stdin.readLineSync()?.trim() ?? '';
    final v = int.tryParse(s);
    if (v != null && v >= min && v <= max) return v;
    stdout.writeln('Некорректный размер');
  }
}

(int, int) _readMove(int n) {
  while (true) {
    final s = stdin.readLineSync() ?? '';
    final parts = s.split(RegExp(r'\s+')).where((t) => t.isNotEmpty).toList();
    if (parts.length == 2) {
      final r = int.tryParse(parts[0]);
      final c = int.tryParse(parts[1]);
      if (r != null && c != null && r >= 1 && r <= n && c >= 1 && c <= n) {
        return (r - 1, c - 1);
      }
    }
    stdout.writeln('Неверный формат. Пример: 1 2');
  }
}

bool _isWin(List<List<String>> b, String p) {
  final n = b.length;
  for (int i = 0; i < n; i++) {
    if (b[i].every((c) => c == p)) return true;
  }

  for (int j = 0; j < n; j++) {
    bool ok = true;
    for (int i = 0; i < n; i++) {
      if (b[i][j] != p) {
        ok = false;
        break;
      }
    }
    if (ok) return true;
  }

  bool diag1 = true;
  for (int i = 0; i < n; i++) {
    if (b[i][i] != p) {
      diag1 = false;
      break;
    }
  }
  if (diag1) return true;

  bool diag2 = true;
  for (int i = 0; i < n; i++) {
    if (b[i][n - 1 - i] != p) {
      diag2 = false;
      break;
    }
  }
  return diag2;
}

bool _isDraw(List<List<String>> b) {
  for (final row in b) {
    for (final c in row) {
      if (c == ' ') return false;
    }
  }
  return true;
}

(int, int) _botMove(List<List<String>> b, String me, String opp) {
  final n = b.length;

  final winMove = _findOneMoveWin(b, me);
  if (winMove != null) return winMove;

  final blockMove = _findOneMoveWin(b, opp);
  if (blockMove != null) return blockMove;

  if (n.isOdd) {
    final m = n ~/ 2;
    if (b[m][m] == ' ') return (m, m);
  }

  final corners = <(int, int)>[(0, 0), (0, n - 1), (n - 1, 0), (n - 1, n - 1)];
  for (final (r, c) in corners) {
    if (b[r][c] == ' ') return (r, c);
  }

  for (int i = 0; i < n; i++) {
    for (int j = 0; j < n; j++) {
      if (b[i][j] == ' ') return (i, j);
    }
  }

  return (0, 0);
}

(int, int)? _findOneMoveWin(List<List<String>> b, String p) {
  final n = b.length;
  for (int i = 0; i < n; i++) {
    for (int j = 0; j < n; j++) {
      if (b[i][j] != ' ') continue;
      b[i][j] = p;
      final ok = _isWin(b, p);
      b[i][j] = ' ';
      if (ok) return (i, j);
    }
  }
  return null;
}

bool _askYesNo(String prompt) {
  while (true) {
    stdout.write(prompt);
    final s = stdin.readLineSync()?.trim().toLowerCase();
    if (s == 'y' || s == 'yes' || s == 'д' || s == 'да') return true;
    if (s == 'n' || s == 'no' || s == 'н' || s == 'нет') return false;
    stdout.writeln('Ответьте y/n.');
  }
}
