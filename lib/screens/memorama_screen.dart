import 'dart:math';

import 'package:flutter/material.dart';

class MemoramaScreen extends StatefulWidget {
  const MemoramaScreen({super.key});

  @override
  State<MemoramaScreen> createState() => _MemoramaScreenState();
}

class _MemoramaScreenState extends State<MemoramaScreen> {
  final List<String> emojis = ['🍎', '🐶', '🚗', '⚽', '🌞', '🎵'];

  late List<String> gameCards;

  late List<bool> revealedCards;

  int? firstIndex;
  int? secondIndex;

  @override
  void initState() {
    super.initState();

    startGame();
  }

  void startGame() {
    gameCards = [...emojis, ...emojis];

    gameCards.shuffle(Random());

    revealedCards = List.generate(gameCards.length, (_) => false);

    firstIndex = null;
    secondIndex = null;
  }

  void onCardTap(int index) {
    if (revealedCards[index]) {
      return;
    }

    if (firstIndex != null && secondIndex != null) {
      return;
    }

    setState(() {
      revealedCards[index] = true;
    });

    if (firstIndex == null) {
      firstIndex = index;
    } else {
      secondIndex = index;

      checkMatch();
    }
  }

  void checkMatch() {
    if (gameCards[firstIndex!] == gameCards[secondIndex!]) {
      firstIndex = null;
      secondIndex = null;
    } else {
      Future.delayed(const Duration(seconds: 1), () {
        setState(() {
          revealedCards[firstIndex!] = false;

          revealedCards[secondIndex!] = false;

          firstIndex = null;
          secondIndex = null;
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),

      appBar: AppBar(
        title: const Text('Memorama'),

        backgroundColor: Colors.purple,
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [
            const Text(
              'Encuentra los pares 🧠',

              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: GridView.builder(
                itemCount: gameCards.length,

                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,

                  crossAxisSpacing: 12,

                  mainAxisSpacing: 12,
                ),

                itemBuilder: (context, index) {
                  final revealed = revealedCards[index];

                  return GestureDetector(
                    onTap: () => onCardTap(index),

                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),

                      decoration: BoxDecoration(
                        color: revealed ? Colors.white : Colors.purple,

                        borderRadius: BorderRadius.circular(20),
                      ),

                      child: Center(
                        child: Text(
                          revealed ? gameCards[index] : '?',

                          style: const TextStyle(fontSize: 40),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,

              height: 60,

              child: ElevatedButton(
                onPressed: () {
                  setState(() {
                    startGame();
                  });
                },

                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,

                  foregroundColor: Colors.white,
                ),

                child: const Text(
                  'Reiniciar Juego',

                  style: TextStyle(fontSize: 22),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
