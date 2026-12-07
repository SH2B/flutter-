import 'dart:math';

import 'package:flutter/material.dart';

void main() {
  runApp(const GomokuApp());
}

/// 오목 돌 종류
enum Stone { none, black, white }

/// 착수 기록 모델
class Move {
  final int row;
  final int col;
  final Stone stone;

  const Move({required this.row, required this.col, required this.stone});
}

class GomokuApp extends StatelessWidget {
  const GomokuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '오목 (Gomoku)',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF8D5B28),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: const GomokuGamePage(),
    );
  }
}

class GomokuGamePage extends StatefulWidget {
  const GomokuGamePage({super.key});

  @override
  State<GomokuGamePage> createState() => _GomokuGamePageState();
}

class _GomokuGamePageState extends State<GomokuGamePage> {
  static const int boardSize = 15; // 표준 오목판 15x15

  // 15x15 바둑판 상태
  late List<List<Stone>> _board;
  // 착수 기록 리스트 (무르기 및 수 카운트에 사용)
  final List<Move> _moveHistory = [];
  // 현재 차례 (흑돌 선공)
  Stone _currentTurn = Stone.black;
  // 승리자 (null이면 진행 중)
  Stone? _winner;
  // 승리한 5목의 좌표 목록 (하이라이트 표시용)
  List<Point<int>>? _winningLine;

  @override
  void initState() {
    super.initState();
    _resetBoard();
  }

  /// 보드 초기화
  void _resetBoard() {
    _board = List.generate(
      boardSize,
      (_) => List.filled(boardSize, Stone.none),
    );
    _moveHistory.clear();
    _currentTurn = Stone.black;
    _winner = null;
    _winningLine = null;
  }

  /// 새 게임 시작
  void _startNewGame({bool showConfirm = true}) {
    if (showConfirm && _moveHistory.isNotEmpty && _winner == null) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Row(
            children: [
              Icon(Icons.refresh, color: Color(0xFF8D5B28)),
              SizedBox(width: 8),
              Text('새 게임 시작'),
            ],
          ),
          content: const Text('현재 진행 중인 대국을 중단하고 새 게임을 시작하시겠습니까?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('취소'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                setState(() => _resetBoard());
              },
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF8D5B28),
              ),
              child: const Text('새 게임 시작'),
            ),
          ],
        ),
      );
    } else {
      setState(() => _resetBoard());
    }
  }

  /// 무르기 (Undo)
  void _undoMove() {
    if (_moveHistory.isEmpty) return;

    setState(() {
      final lastMove = _moveHistory.removeLast();
      _board[lastMove.row][lastMove.col] = Stone.none;

      // 승리 상태였더라도 무르기 시 게임 재개 가능하도록 처리
      _winner = null;
      _winningLine = null;

      // 턴을 취소된 돌의 색상으로 다시 되돌림
      _currentTurn = lastMove.stone;
    });
  }

  /// 돌 놓기 처리
  void _onCellTapped(int row, int col) {
    // 게임 종료 상태이거나 이미 돌이 있는 위치면 무시
    if (_winner != null || _board[row][col] != Stone.none) {
      return;
    }

    final placedStone = _currentTurn;
    final move = Move(row: row, col: col, stone: placedStone);

    setState(() {
      _board[row][col] = placedStone;
      _moveHistory.add(move);

      // 승리 여부 검사
      final winLine = _checkWin(row, col, placedStone);
      if (winLine != null) {
        _winner = placedStone;
        _winningLine = winLine;
        _showWinnerDialog(placedStone);
      } else if (_moveHistory.length == boardSize * boardSize) {
        // 모든 칸이 찬 경우 무승부
        _showDrawDialog();
      } else {
        // 턴 전환
        _currentTurn = (_currentTurn == Stone.black)
            ? Stone.white
            : Stone.black;
      }
    });
  }

  /// 5목 검사 알고리즘
  List<Point<int>>? _checkWin(int r, int c, Stone stone) {
    const directions = [
      [0, 1], // 가로 (동서)
      [1, 0], // 세로 (남북)
      [1, 1], // 대각선 (대각 우하향 ↘)
      [1, -1], // 대각선 (대각 좌하향 ↙)
    ];

    for (final dir in directions) {
      final dr = dir[0];
      final dc = dir[1];
      final line = <Point<int>>[Point(r, c)];

      // 정방향 탐색
      int nr = r + dr;
      int nc = c + dc;
      while (nr >= 0 &&
          nr < boardSize &&
          nc >= 0 &&
          nc < boardSize &&
          _board[nr][nc] == stone) {
        line.add(Point(nr, nc));
        nr += dr;
        nc += dc;
      }

      // 역방향 탐색
      nr = r - dr;
      nc = c - dc;
      while (nr >= 0 &&
          nr < boardSize &&
          nc >= 0 &&
          nc < boardSize &&
          _board[nr][nc] == stone) {
        line.add(Point(nr, nc));
        nr -= dr;
        nc -= dc;
      }

      // 5목 이상이면 승리 (연속 5개)
      if (line.length >= 5) {
        return line;
      }
    }

    return null;
  }

  /// 승리 다이얼로그 표시
  void _showWinnerDialog(Stone winner) {
    final isBlack = winner == Stone.black;
    final winnerName = isBlack ? '흑돌' : '백돌';
    final moveCount = _moveHistory.length;

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isBlack ? Colors.black : Colors.white,
                border: Border.all(color: Colors.brown.shade700, width: 2),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 4,
                    offset: Offset(1, 2),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '$winnerName 승리! 🎉',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '총 $moveCount수 만에 $winnerName이(가) 오목을 완성하여 승리하였습니다!',
              style: const TextStyle(fontSize: 15, height: 1.4),
            ),
            const SizedBox(height: 10),
            Text(
              '잘못 두었다면 "무르기"를 통해 방금 수를 취소할 수도 있습니다.',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ],
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('판 보기 (닫기)'),
          ),
          FilledButton.icon(
            onPressed: () {
              Navigator.of(ctx).pop();
              _startNewGame(showConfirm: false);
            },
            icon: const Icon(Icons.refresh),
            label: const Text('새 게임 시작'),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF8D5B28),
            ),
          ),
        ],
      ),
    );
  }

  /// 무승부 다이얼로그 표시
  void _showDrawDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('무승부! 🤝'),
        content: const Text('오목판의 모든 칸이 채워졌습니다. 무승부입니다.'),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              _startNewGame(showConfirm: false);
            },
            child: const Text('새 게임 시작'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentMoves = _moveHistory.length;
    final lastMove = _moveHistory.isNotEmpty ? _moveHistory.last : null;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F3E9),
      appBar: AppBar(
        toolbarHeight: 44,
        title: const Text(
          '오목 (Gomoku)',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
            letterSpacing: 0.5,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFFEADBCE),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            tooltip: '게임 규칙',
            onPressed: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  title: const Text('오목 게임 안내'),
                  content: const Text(
                    '• 흑돌이 먼저 시작합니다.\n'
                    '• 교차점에 돌을 번갈아 놓습니다.\n'
                    '• 가로, 세로, 대각선 중 어느 한 방향으로 5개의 돌을 먼저 연속으로 놓는 사람이 승리합니다.\n'
                    '• 잘못 두었을 때는 [무르기] 버튼으로 되돌릴 수 있습니다.\n'
                    '• [새 게임] 버튼으로 언제든 처음부터 다시 시작할 수 있습니다.',
                    style: TextStyle(height: 1.6),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: const Text('확인'),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 4),
            // 상단 컴팩트 대시보드 (턴 안내 & 진행 수 & 플레이어 정보)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: _buildStatusDashboard(currentMoves),
            ),
            const SizedBox(height: 4),
            // 중앙 오목판 (바둑판) - 화면 비중 최대화
            Expanded(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4.0,
                    vertical: 2.0,
                  ),
                  child: AspectRatio(
                    aspectRatio: 1.0,
                    child: Container(
                      decoration: BoxDecoration(
                        color: const Color(0xFFDCB35C),
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 8,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final boardPixelSize = constraints.maxWidth;
                            // 바둑판 패딩 (격자 외곽 여백을 슬림화하여 칸 크기 극대화)
                            final padding = boardPixelSize * 0.034;
                            final gridSize = boardPixelSize - padding * 2;
                            final cellSize = gridSize / (boardSize - 1);

                            return GestureDetector(
                              onTapDown: (details) {
                                final localPos = details.localPosition;
                                // 가장 가까운 격자 교차점 계산
                                final col = ((localPos.dx - padding) / cellSize)
                                    .round();
                                final row = ((localPos.dy - padding) / cellSize)
                                    .round();

                                if (row >= 0 &&
                                    row < boardSize &&
                                    col >= 0 &&
                                    col < boardSize) {
                                  // 터치한 위치와 실제 교차점 중심 사이의 거리 확인
                                  final targetX = padding + col * cellSize;
                                  final targetY = padding + row * cellSize;
                                  final distance = sqrt(
                                    pow(localPos.dx - targetX, 2) +
                                        pow(localPos.dy - targetY, 2),
                                  );

                                  // 셀 크기의 60% 반경 내 터치 시 유효
                                  if (distance <= cellSize * 0.6) {
                                    _onCellTapped(row, col);
                                  }
                                }
                              },
                              child: CustomPaint(
                                size: Size(boardPixelSize, boardPixelSize),
                                painter: OmokBoardPainter(
                                  boardSize: boardSize,
                                  board: _board,
                                  lastMove: lastMove,
                                  winningLine: _winningLine,
                                  padding: padding,
                                  cellSize: cellSize,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            // 하단 조작 컨트롤 (무르기, 새 게임 버튼)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 12.0,
                vertical: 6.0,
              ),
              child: _buildControlButtons(),
            ),
            const SizedBox(height: 2),
          ],
        ),
      ),
    );
  }

  /// 상단 슬림 대시보드 위젯 (화면 공간을 최소화하여 오목판 비중 극대화)
  Widget _buildStatusDashboard(int currentMoves) {
    final isBlackTurn = _currentTurn == Stone.black;
    final isGameOver = _winner != null;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(color: Colors.black12, blurRadius: 4, offset: Offset(0, 1)),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // 흑돌 칩
          _buildPlayerChip(
            title: '흑돌',
            stone: Stone.black,
            isTurn: !isGameOver && isBlackTurn,
            isWinner: _winner == Stone.black,
          ),

          // 중앙 진행 수 & 상태 배지
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0x1F8D5B28),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0x3D8D5B28)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${currentMoves}수 진행',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: Color(0xFF6B4219),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  width: 3,
                  height: 10,
                  decoration: BoxDecoration(
                    color: const Color(0x4D8D5B28),
                    borderRadius: BorderRadius.circular(1.5),
                  ),
                ),
                const SizedBox(width: 6),
                if (isGameOver)
                  Text(
                    '🎉 ${_winner == Stone.black ? "흑돌" : "백돌"} 승리!',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: _winner == Stone.black
                          ? Colors.black
                          : Colors.brown.shade800,
                    ),
                  )
                else
                  Text(
                    isBlackTurn ? '흑돌 차례' : '백돌 차례',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: isBlackTurn
                          ? Colors.black87
                          : Colors.brown.shade800,
                    ),
                  ),
              ],
            ),
          ),

          // 백돌 칩
          _buildPlayerChip(
            title: '백돌',
            stone: Stone.white,
            isTurn: !isGameOver && !isBlackTurn,
            isWinner: _winner == Stone.white,
          ),
        ],
      ),
    );
  }

  /// 개별 플레이어 슬림 칩 위젯
  Widget _buildPlayerChip({
    required String title,
    required Stone stone,
    required bool isTurn,
    required bool isWinner,
  }) {
    final isBlack = stone == Stone.black;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isWinner
            ? Colors.amber.shade100
            : (isTurn ? const Color(0xFFFAF1E4) : Colors.grey.shade50),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isWinner
              ? Colors.amber.shade700
              : (isTurn ? const Color(0xFF8D5B28) : Colors.grey.shade300),
          width: isTurn || isWinner ? 1.8 : 1.0,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                center: const Alignment(-0.3, -0.3),
                radius: 0.8,
                colors: isBlack
                    ? [const Color(0xFF555555), const Color(0xFF101010)]
                    : [Colors.white, const Color(0xFFDCDCDC)],
              ),
              border: Border.all(
                color: isBlack ? Colors.black : Colors.grey.shade400,
                width: 1.0,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 2,
                  offset: Offset(0.5, 1),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isTurn ? FontWeight.bold : FontWeight.w500,
              color: isTurn ? Colors.black : Colors.black87,
            ),
          ),
          if (isTurn) ...[
            const SizedBox(width: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                color: const Color(0xFF8D5B28),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                '턴',
                style: TextStyle(
                  fontSize: 9,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
          if (isWinner) ...[
            const SizedBox(width: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                color: Colors.amber.shade700,
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Text(
                '승',
                style: TextStyle(
                  fontSize: 9,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// 하단 슬림 액션 버튼 (무르기 & 새 게임)
  Widget _buildControlButtons() {
    final canUndo = _moveHistory.isNotEmpty;

    return Row(
      children: [
        // 무르기 (Undo) 버튼
        Expanded(
          child: SizedBox(
            height: 42,
            child: OutlinedButton.icon(
              onPressed: canUndo ? _undoMove : null,
              icon: const Icon(Icons.undo_rounded, size: 19),
              label: const Text(
                '무르기 (Undo)',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.zero,
                foregroundColor: const Color(0xFF7A4A1C),
                side: BorderSide(
                  color: canUndo
                      ? const Color(0xFF8D5B28)
                      : Colors.grey.shade400,
                  width: 1.4,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                backgroundColor: canUndo ? Colors.white : Colors.grey.shade200,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        // 새 게임 (New Game) 버튼
        Expanded(
          child: SizedBox(
            height: 42,
            child: FilledButton.icon(
              onPressed: () => _startNewGame(showConfirm: true),
              icon: const Icon(Icons.refresh_rounded, size: 19),
              label: const Text(
                '새 게임 (New)',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
              style: FilledButton.styleFrom(
                padding: EdgeInsets.zero,
                backgroundColor: const Color(0xFF8D5B28),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 1,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// 오목판 및 돌 CustomPainter
class OmokBoardPainter extends CustomPainter {
  final int boardSize;
  final List<List<Stone>> board;
  final Move? lastMove;
  final List<Point<int>>? winningLine;
  final double padding;
  final double cellSize;

  OmokBoardPainter({
    required this.boardSize,
    required this.board,
    required this.lastMove,
    required this.winningLine,
    required this.padding,
    required this.cellSize,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 1. 바둑판 배경 (은은한 나무 질감 그라데이션)
    final bgPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFE4A663), Color(0xFFD69850), Color(0xFFC7883D)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // 2. 격자 선 그리기
    final linePaint = Paint()
      ..color = const Color(0xFF4A2A0C)
      ..strokeWidth = 1.1
      ..style = PaintingStyle.stroke;

    final outerLinePaint = Paint()
      ..color = const Color(0xFF381F08)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    // 외곽 테두리 선
    final outerRect = Rect.fromLTWH(
      padding,
      padding,
      (boardSize - 1) * cellSize,
      (boardSize - 1) * cellSize,
    );
    canvas.drawRect(outerRect, outerLinePaint);

    // 내부 격자선
    for (int i = 0; i < boardSize; i++) {
      final pos = padding + i * cellSize;
      // 가로선
      canvas.drawLine(
        Offset(padding, pos),
        Offset(padding + (boardSize - 1) * cellSize, pos),
        linePaint,
      );
      // 세로선
      canvas.drawLine(
        Offset(pos, padding),
        Offset(pos, padding + (boardSize - 1) * cellSize),
        linePaint,
      );
    }

    // 3. 화점(Star points) 그리기 (15x15 기준: (3,3), (3,11), (7,7 천원), (11,3), (11,11))
    final starPoints = [
      const Point(3, 3),
      const Point(3, 11),
      const Point(7, 7),
      const Point(11, 3),
      const Point(11, 11),
    ];
    final starPaint = Paint()
      ..color = const Color(0xFF381F08)
      ..style = PaintingStyle.fill;

    for (final p in starPoints) {
      final center = Offset(padding + p.y * cellSize, padding + p.x * cellSize);
      canvas.drawCircle(center, cellSize * 0.09, starPaint);
    }

    // 4. 돌 그리기
    final stoneRadius = cellSize * 0.44;

    for (int r = 0; r < boardSize; r++) {
      for (int c = 0; c < boardSize; c++) {
        final stone = board[r][c];
        if (stone == Stone.none) continue;

        final center = Offset(padding + c * cellSize, padding + r * cellSize);
        _drawStone(canvas, center, stoneRadius, stone);
      }
    }

    // 5. 마지막 착수 위치 표시 (하이라이트 점)
    if (lastMove != null) {
      final lastCenter = Offset(
        padding + lastMove!.col * cellSize,
        padding + lastMove!.row * cellSize,
      );
      final indicatorColor = lastMove!.stone == Stone.black
          ? const Color(0xFFFF5252)
          : const Color(0xFFE53935);

      final markPaint = Paint()
        ..color = indicatorColor
        ..style = PaintingStyle.fill;
      canvas.drawCircle(lastCenter, stoneRadius * 0.28, markPaint);

      final markRingPaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5;
      canvas.drawCircle(lastCenter, stoneRadius * 0.28, markRingPaint);
    }

    // 6. 승리 라인 강조 (5목 연결 하이라이트)
    if (winningLine != null && winningLine!.isNotEmpty) {
      final winRingPaint = Paint()
        ..color = const Color(0xFFFFD700)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.2;

      for (final p in winningLine!) {
        final center = Offset(
          padding + p.y * cellSize,
          padding + p.x * cellSize,
        );
        canvas.drawCircle(center, stoneRadius * 0.65, winRingPaint);
      }
    }
  }

  /// 입체감 있는 3D 바둑돌 그리기
  void _drawStone(Canvas canvas, Offset center, double radius, Stone stone) {
    // 바닥 그림자
    final shadowPaint = Paint()
      ..color = const Color(0x59000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5);
    canvas.drawCircle(center.translate(1.2, 2.0), radius, shadowPaint);

    if (stone == Stone.black) {
      // 흑돌 (상단 반사광을 살린 그라데이션)
      final blackGradient = RadialGradient(
        center: const Alignment(-0.35, -0.38),
        radius: 0.85,
        colors: const [Color(0xFF5A5A5A), Color(0xFF222222), Color(0xFF0A0A0A)],
        stops: const [0.0, 0.55, 1.0],
      );
      final blackPaint = Paint()
        ..shader = blackGradient.createShader(
          Rect.fromCircle(center: center, radius: radius),
        );
      canvas.drawCircle(center, radius, blackPaint);
    } else {
      // 백돌 (은은한 유백색 하이라이트와 셰이딩)
      final whiteGradient = RadialGradient(
        center: const Alignment(-0.32, -0.35),
        radius: 0.85,
        colors: const [Color(0xFFFFFFFF), Color(0xFFEDEDED), Color(0xFFC8C8C8)],
        stops: const [0.0, 0.6, 1.0],
      );
      final whitePaint = Paint()
        ..shader = whiteGradient.createShader(
          Rect.fromCircle(center: center, radius: radius),
        );
      canvas.drawCircle(center, radius, whitePaint);

      // 백돌 얇은 외곽선
      final strokePaint = Paint()
        ..color = const Color(0xFF9E9E9E)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8;
      canvas.drawCircle(center, radius, strokePaint);
    }
  }

  @override
  bool shouldRepaint(covariant OmokBoardPainter oldDelegate) {
    return oldDelegate.board != board ||
        oldDelegate.lastMove != lastMove ||
        oldDelegate.winningLine != winningLine ||
        oldDelegate.cellSize != cellSize ||
        oldDelegate.padding != padding;
  }
}
