import 'package:flutter/material.dart';

import 'dart:math';

void main() {
  runApp(const MinecraftApp());
}

class MinecraftApp extends StatelessWidget {
  const MinecraftApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Minecraft Villager Trade',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // 마인크래프트 느낌을 살리기 위해 모노스페이스 폰트 적용
        fontFamily: 'Courier',
      ),
      home: const GameScreen(),
    );
  }
}

class GameScreen extends StatelessWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // 반응형 화면 구성을 위해 화면 크기를 가져옵니다.
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Stack(
        children: [
          // 1. 게임 배경 (하늘과 잔디밭)
          Column(
            children: [
              Expanded(
                flex: 6,
                child: Container(color: Colors.lightBlue[300]), // 하늘
              ),
              Expanded(
                flex: 4,
                child: Container(color: Colors.green[700]), // 잔디밭
              ),
            ],
          ),

          // 2. 구름 데코레이션 (반응형 배치)
          Positioned(
            top: size.height * 0.1,
            left: size.width * 0.2,
            child: _buildCloud(),
          ),
          Positioned(
            top: size.height * 0.2,
            right: size.width * 0.15,
            child: _buildCloud(),
          ),

          // 3. NPC 주민 (화면 중앙 하단 배치)
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: EdgeInsets.only(bottom: size.height * 0.15),
              child: VillagerNpc(),
            ),
          ),
        ],
      ),
    );
  }

  // 간단한 블록 모양 구름 위젯
  Widget _buildCloud() {
    return Container(
      width: 120,
      height: 40,
      color: Colors.white.withOpacity(0.8),
    );
  }
}

// NPC 주민 위젯
class VillagerNpc extends StatelessWidget {
  const VillagerNpc({super.key});

  // 주민 클릭 시 거래창(Dialog) 호출
  void _openTradingWindow(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => const TradingDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _openTradingWindow(context),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // NPC 이름표
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.5),
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: const Text(
              'Villager\n(Tap to Trade)',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 10),
          // NPC 캐릭터 (블록 형태로 간단히 구현)
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: const Color(0xFFC68A5B), // 피부색
              border: Border.all(color: Colors.black, width: 3),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // 눈
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Container(width: 12, height: 12, color: Colors.black),
                    Container(width: 12, height: 12, color: Colors.black),
                  ],
                ),
                const SizedBox(height: 5),
                // 코 (주민 특유의 긴 코)
                Container(
                  width: 15,
                  height: 25,
                  color: const Color(0xFFA0623B),
                ),
              ],
            ),
          ),
          // NPC 몸통
          Container(
            width: 70,
            height: 100,
            decoration: BoxDecoration(
              color: const Color(0xFF5A3A22), // 옷 색상
              border: Border.all(color: Colors.black, width: 3),
            ),
          ),
        ],
      ),
    );
  }
}

// 거래창 다이얼로그 (StatefulWidget으로 구현하여 상태 관리 가능)
class TradingDialog extends StatefulWidget {
  const TradingDialog({super.key});

  @override
  State<TradingDialog> createState() => _TradingDialogState();
}

class _TradingDialogState extends State<TradingDialog> {
  // 마인크래프트 아이템 목록
  final List<String> _allItems = [
    '에메랄드 🟢',
    '밀 🌾',
    '당근 🥕',
    '감자 🥔',
    '빵 🍞',
    '다이아몬드 💎',
    '철 주괴 🤍',
    '사과 🍎',
    '인챈트북 📘',
  ];

  late List<TradeData> _currentTrades;

  @override
  void initState() {
    super.initState();
    _generateRandomTrades();
  }

  // 매번 열릴 때마다 3~5개의 랜덤 거래 목록을 생성하는 로직
  void _generateRandomTrades() {
    final random = Random();
    final tradeCount = random.nextInt(3) + 3; // 3개에서 5개 사이의 거래
    _currentTrades = [];

    for (int i = 0; i < tradeCount; i++) {
      // 주는 아이템과 받는 아이템을 다르게 설정
      String item1 = _allItems[random.nextInt(_allItems.length)];
      String item2;
      do {
        item2 = _allItems[random.nextInt(_allItems.length)];
      } while (item1 == item2);

      int cost = random.nextInt(20) + 1; // 1 ~ 20개 요구
      int reward = random.nextInt(5) + 1; // 1 ~ 5개 보상

      _currentTrades.add(
        TradeData(
          costItem: item1,
          costAmount: cost,
          rewardItem: item2,
          rewardAmount: reward,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: 400,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFC6C6C6), // 마인크래프트 UI 기본 회색
          border: Border.all(color: Colors.black, width: 4),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              '주민 거래',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 16),
            // 거래 목록 리스트 뷰
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 300),
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: _currentTrades.length,
                itemBuilder: (context, index) {
                  return TradeRowWidget(trade: _currentTrades[index]);
                },
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black54,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(0),
                ),
              ),
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('닫기', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }
}

// 개별 거래 항목을 그려주는 위젯
class TradeRowWidget extends StatelessWidget {
  final TradeData trade;

  const TradeRowWidget({super.key, required this.trade});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF8B8B8B),
        border: Border.all(color: Colors.black, width: 2),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // 요구하는 아이템
          Expanded(
            child: Text(
              '${trade.costAmount} x ${trade.costItem}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ),
          // 화살표 아이콘
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.0),
            child: Icon(Icons.arrow_forward, color: Colors.black),
          ),
          // 보상 아이템
          Expanded(
            child: Text(
              '${trade.rewardAmount} x ${trade.rewardItem}',
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}

// 거래 데이터를 담는 모델 클래스
class TradeData {
  final String costItem;
  final int costAmount;
  final String rewardItem;
  final int rewardAmount;

  TradeData({
    required this.costItem,
    required this.costAmount,
    required this.rewardItem,
    required this.rewardAmount,
  });
}
