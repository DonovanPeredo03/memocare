import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MemoryGameScreen extends StatefulWidget {
  const MemoryGameScreen({super.key});

  @override
  State<MemoryGameScreen> createState() => _MemoryGameScreenState();
}

class _MemoryGameScreenState extends State<MemoryGameScreen> {
  List<Map<String, String>> familyMembers = [];

  String currentName = '';
  String correctRelation = '';

  List<String> options = [];

  String resultMessage = '';

  @override
  void initState() {
    super.initState();

    loadFamilyGame();
  }

  Future<void> loadFamilyGame() async {
    final prefs = await SharedPreferences.getInstance();

    final String? data = prefs.getString('family_members');

    if (data != null) {
      final List<dynamic> decodedData = jsonDecode(data);

      familyMembers = decodedData.map((item) {
        return {
          'name': item['name'].toString(),
          'relation': item['relation'].toString(),
        };
      }).toList();

      generateQuestion();
    }
  }

  // Genera preguntas aleatorias para ejercitar memoria familiar
  void generateQuestion() {
    if (familyMembers.isEmpty) {
      return;
    }

    if (familyMembers.length < 2) {
      setState(() {
        resultMessage = 'Agrega más familiares para jugar 😊';
      });

      return;
    }

    familyMembers.shuffle();

    final member = familyMembers.first;

    currentName = member['name']!;

    correctRelation = member['relation']!;

    final otherRelations = familyMembers
        .map((member) => member['relation']!)
        .where((relation) => relation != correctRelation)
        .toList();

    otherRelations.shuffle();

    options = [
      correctRelation,

      if (otherRelations.isNotEmpty) otherRelations[0],

      if (otherRelations.length > 1) otherRelations[1],
    ];

    options.shuffle();

    setState(() {});
  }

  void checkAnswer(String answer) {
    if (answer == correctRelation) {
      setState(() {
        resultMessage = '¡Correcto! 🎉';
      });

      Future.delayed(const Duration(seconds: 2), () {
        resultMessage = '';

        generateQuestion();
      });
    } else {
      setState(() {
        resultMessage = 'Inténtalo de nuevo 😊';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),

      appBar: AppBar(
        title: const Text('Juego de Memoria'),

        centerTitle: true,
        backgroundColor: Colors.purple,
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,

              children: [
                const SizedBox(height: 20),

                const Icon(Icons.psychology, size: 100, color: Colors.purple),

                const SizedBox(height: 30),

                Text(
                  '¿Quién es $currentName?',
                  textAlign: TextAlign.center,

                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 40),

                ...options.map((option) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 20),

                    child: SizedBox(
                      width: double.infinity,
                      height: 60,

                      child: ElevatedButton(
                        onPressed: () {
                          checkAnswer(option);
                        },

                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple,

                          foregroundColor: Colors.white,

                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),

                        child: Text(
                          option,
                          style: const TextStyle(fontSize: 22),
                        ),
                      ),
                    ),
                  );
                }),

                const SizedBox(height: 30),

                Text(
                  resultMessage,

                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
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
