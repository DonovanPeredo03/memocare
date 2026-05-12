import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../services/gemini_service.dart';
import 'medication_screen.dart';

import 'family_screen.dart';

import 'emergency_screen.dart';

import 'games_screen.dart';

import 'dart:math';

class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen>
    with SingleTickerProviderStateMixin {
  List<Map<String, String>> familyMembers = [];
  List<Map<String, String>> medications = [];

  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final FlutterTts flutterTts = FlutterTts();
  late stt.SpeechToText speech;

  bool isListening = false;
  late AnimationController _animationController;

  late Animation<double> _animation;

  String response =
      'Hola 👋\nSoy tu asistente MemoCare.\n¿En qué puedo ayudarte?';

  List<Map<String, String>> messages = [];

  Future<void> saveMessages() async {
    final prefs = await SharedPreferences.getInstance();

    prefs.setString('assistant_messages', jsonEncode(messages));
  }

  @override
  void initState() {
    super.initState();
    speech = stt.SpeechToText();

    _animationController = AnimationController(
      vsync: this,

      duration: const Duration(seconds: 2),
    );

    _animation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _animationController.repeat(reverse: true);

    loadAssistantData();
    loadMessages();
  }

  // Función que permite a la IA leer respuestas por voz al usuario
  Future<void> speak(String text) async {
    await flutterTts.setLanguage('es-MX');

    await flutterTts.setPitch(1);

    await flutterTts.setSpeechRate(0.45);

    await flutterTts.speak(text);
  }

  Future<void> stopSpeaking() async {
    await flutterTts.stop();
  }

  // Activa el reconocimiento de voz para convertir voz a texto
  Future<void> startListening() async {
    await flutterTts.stop();

    bool available = await speech.initialize();

    if (available) {
      setState(() {
        isListening = true;
      });

      speech.listen(
        localeId: 'es_MX',

        onResult: (result) {
          setState(() {
            _controller.text = result.recognizedWords;
          });
        },
      );
    }
  }

  void scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 300), () {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,

        duration: const Duration(milliseconds: 300),

        curve: Curves.easeOut,
      );
    });
  }

  Future<void> loadAssistantData() async {
    final prefs = await SharedPreferences.getInstance();

    final String? familyData = prefs.getString('family_members');

    final String? medicationData = prefs.getString('medications');

    if (familyData != null) {
      final List<dynamic> decodedFamily = jsonDecode(familyData);

      familyMembers = decodedFamily.map((item) {
        return {
          'name': item['name'].toString(),
          'relation': item['relation'].toString(),
        };
      }).toList();
    }

    if (medicationData != null) {
      final List<dynamic> decodedMeds = jsonDecode(medicationData);

      medications = decodedMeds.map((item) {
        return {
          'medicine': item['medicine'].toString(),

          'time': item['time'].toString(),
        };
      }).toList();
    }
  }

  Future<void> loadMessages() async {
    final prefs = await SharedPreferences.getInstance();

    final String? savedMessages = prefs.getString('assistant_messages');

    if (savedMessages != null) {
      final List<dynamic> decoded = jsonDecode(savedMessages);

      setState(() {
        messages = decoded.map((item) {
          return {
            'role': item['role'].toString(),

            'text': item['text'].toString(),
          };
        }).toList();
      });
    }
  }

  Future<void> generateResponse(String text) async {
    if (text.trim().isEmpty) {
      return;
    }
    final lowerText = text.toLowerCase();

    if (lowerText.contains('abrir medicamentos') ||
        lowerText.contains('ir a medicamentos') ||
        lowerText.contains('agregar medicamento') ||
        lowerText.contains('agregar medicina')) {
      Navigator.push(
        context,

        MaterialPageRoute(builder: (_) => MedicationScreen()),
      );

      return;
    }

    if (lowerText.contains('abrir familia') ||
        lowerText.contains('ir a familia') ||
        lowerText.contains('agregar familiar')) {
      Navigator.push(
        context,

        MaterialPageRoute(builder: (_) => FamilyScreen()),
      );

      return;
    }

    if (lowerText.contains('necesito ayuda') ||
        lowerText.contains('abrir emergencia') ||
        lowerText.contains('emergencia')) {
      Navigator.push(
        context,

        MaterialPageRoute(builder: (_) => EmergencyScreen()),
      );

      return;
    }

    if (lowerText.contains('abrir juegos') ||
        lowerText.contains('quiero jugar') ||
        lowerText.contains('ir a juegos')) {
      Navigator.push(context, MaterialPageRoute(builder: (_) => GamesScreen()));

      return;
    }

    setState(() {
      messages.add({'role': 'user', 'text': text});

      messages.add({'role': 'ai', 'text': 'Pensando... 🤔'});
    });

    scrollToBottom();

    saveMessages();

    _controller.clear();

    final aiResponse = await GeminiService.generateResponse(
      text,

      medications,

      familyMembers,
    );

    setState(() {
      messages.removeLast();

      messages.add({'role': 'ai', 'text': aiResponse});
    });

    scrollToBottom();

    saveMessages();

    final cleanResponse = aiResponse.replaceAll('**', '').replaceAll('*', '');

    speak(cleanResponse);
  }

  @override
  void dispose() {
    flutterTts.stop();

    speech.stop();

    _controller.dispose();

    _scrollController.dispose();

    _animationController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),

      appBar: AppBar(
        title: const Text('Asistente MemoCare'),
        centerTitle: true,
        backgroundColor: Colors.indigo,
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Column(
            children: [
              AnimatedBuilder(
                animation: _animation,

                builder: (context, child) {
                  return Transform.scale(
                    scale: isListening ? 1.12 : _animation.value,

                    child: Container(
                      width: 120,
                      height: 120,

                      decoration: BoxDecoration(
                        color: isListening
                            ? Colors.orange.withValues(alpha: 0.25)
                            : Colors.indigo.withValues(alpha: 0.12),

                        shape: BoxShape.circle,
                      ),

                      child: Icon(
                        isListening ? Icons.mic : Icons.smart_toy,

                        size: 70,

                        color: isListening ? Colors.orange : Colors.indigo,
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 25),

              SizedBox(
                height: 350,

                child: ListView.builder(
                  controller: _scrollController,
                  itemCount: messages.length,

                  itemBuilder: (context, index) {
                    final message = messages[index];

                    final isUser = message['role'] == 'user';

                    return Align(
                      alignment: isUser
                          ? Alignment.centerRight
                          : Alignment.centerLeft,

                      child: Container(
                        margin: const EdgeInsets.symmetric(vertical: 8),

                        padding: const EdgeInsets.all(16),

                        constraints: const BoxConstraints(maxWidth: 300),

                        decoration: BoxDecoration(
                          color: isUser ? Colors.indigo : Colors.white,

                          borderRadius: BorderRadius.circular(20),
                        ),

                        child: Text(
                          message['text']!,

                          style: TextStyle(
                            fontSize: 20,

                            color: isUser ? Colors.white : Colors.black,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 30),

              TextField(
                controller: _controller,

                textInputAction: TextInputAction.send,

                onSubmitted: (value) async {
                  await generateResponse(value);
                },

                decoration: InputDecoration(
                  hintText: 'Escribe tu pregunta...',

                  filled: true,
                  fillColor: Colors.white,

                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),

                    borderSide: BorderSide.none,
                  ),

                  contentPadding: const EdgeInsets.all(20),
                ),
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 60,

                child: ElevatedButton.icon(
                  onPressed: () async {
                    await generateResponse(_controller.text);
                  },

                  icon: const Icon(Icons.send),

                  label: const Text(
                    'Preguntar',
                    style: TextStyle(fontSize: 20),
                  ),

                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    foregroundColor: Colors.white,

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 60,

                child: ElevatedButton.icon(
                  onPressed: () async {
                    if (!isListening) {
                      await startListening();
                    } else {
                      setState(() {
                        isListening = false;
                      });

                      speech.stop();
                      setState(() {
                        isListening = false;
                      });

                      await generateResponse(_controller.text);
                    }
                  },

                  icon: const Icon(Icons.mic),

                  label: const Text('Hablar', style: TextStyle(fontSize: 20)),

                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                height: 60,

                child: ElevatedButton.icon(
                  onPressed: () async {
                    await stopSpeaking();
                  },

                  icon: const Icon(Icons.stop),

                  label: const Text(
                    'Detener voz',

                    style: TextStyle(fontSize: 20),
                  ),

                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,

                    foregroundColor: Colors.white,

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              ),

              SizedBox(height: MediaQuery.of(context).viewInsets.bottom),
            ],
          ),
        ),
      ),
    );
  }
}
