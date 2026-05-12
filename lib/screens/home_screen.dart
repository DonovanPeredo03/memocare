import 'package:flutter/material.dart';

import 'emergency_screen.dart';
import 'family_screen.dart';
import 'medication_screen.dart';
import 'games_screen.dart';
import 'assistant_screen.dart';
import 'settings_screen.dart';

import 'package:shared_preferences/shared_preferences.dart';

import '../services/accessibility_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool hasMedicationReminder = false;

  @override
  void initState() {
    super.initState();

    loadReminder();
  }

  Future<void> loadReminder() async {
    final prefs = await SharedPreferences.getInstance();

    final bool reminder = prefs.getBool('hasReminder') ?? false;

    setState(() {
      hasMedicationReminder = reminder;
    });
  }

  Widget buildCard(
    BuildContext context, {

    required IconData icon,

    required String title,

    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,

        borderRadius: BorderRadius.circular(28),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),

            blurRadius: 15,

            offset: const Offset(0, 6),
          ),
        ],
      ),

      child: Material(
        color: Colors.transparent,

        child: InkWell(
          borderRadius: BorderRadius.circular(28),

          onTap: () {
            if (title == 'Emergencia') {
              Navigator.push(
                context,

                MaterialPageRoute(
                  builder: (context) => const EmergencyScreen(),
                ),
              );
            }

            if (title == 'Familia') {
              Navigator.push(
                context,

                MaterialPageRoute(builder: (context) => const FamilyScreen()),
              );
            }

            if (title == 'Medicamentos') {
              Navigator.push(
                context,

                MaterialPageRoute(
                  builder: (context) => const MedicationScreen(),
                ),
              );
            }

            if (title == 'Juegos') {
              Navigator.push(
                context,

                MaterialPageRoute(builder: (context) => const GamesScreen()),
              );
            }
          },

          child: Padding(
            padding: const EdgeInsets.all(14),

            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,

              children: [
                Container(
                  padding: const EdgeInsets.all(16),

                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),

                    shape: BoxShape.circle,
                  ),

                  child: Icon(icon, size: 36, color: color),
                ),

                const SizedBox(height: 12),

                Text(
                  title,

                  textAlign: TextAlign.center,

                  style: TextStyle(
                    fontSize: AccessibilityService.getBodyTextSize(),

                    fontWeight: FontWeight.bold,

                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AccessibilityService.getBackgroundColor(),

      appBar: AppBar(
        title: const Text('MemoCare'),

        centerTitle: true,

        backgroundColor: AccessibilityService.getPrimaryColor(),

        actions: [
          Stack(
            children: [
              IconButton(
                onPressed: () {
                  if (!hasMedicationReminder) {
                    return;
                  }

                  showDialog(
                    context: context,

                    builder: (context) {
                      return AlertDialog(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),

                        title: Text(
                          '💊 Recordatorio',

                          style: TextStyle(
                            color: AccessibilityService.getTextColor(),
                          ),
                        ),

                        content: Text(
                          'Es hora de tomar tu medicamento.',

                          style: TextStyle(
                            fontSize: AccessibilityService.getSubtitleSize(),

                            color: AccessibilityService.getTextColor(),
                          ),
                        ),

                        actions: [
                          ElevatedButton(
                            onPressed: () {
                              Navigator.pop(context);

                              setState(() {
                                hasMedicationReminder = false;
                              });

                              SharedPreferences.getInstance().then((prefs) {
                                prefs.setBool('hasReminder', false);
                              });

                              Navigator.push(
                                context,

                                MaterialPageRoute(
                                  builder: (context) =>
                                      const MedicationScreen(),
                                ),
                              ).then((_) {
                                loadReminder();
                              });
                            },

                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,

                              foregroundColor: Colors.white,
                            ),

                            child: const Text('Ir a Medicamentos'),
                          ),
                        ],
                      );
                    },
                  );
                },

                icon: const Icon(Icons.notifications),
              ),

              if (hasMedicationReminder)
                Positioned(
                  right: 10,

                  top: 10,

                  child: Container(
                    width: 14,

                    height: 14,

                    decoration: const BoxDecoration(
                      color: Colors.red,

                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ),

          IconButton(
            onPressed: () {
              Navigator.push(
                context,

                MaterialPageRoute(builder: (context) => const SettingsScreen()),
              ).then((_) {
                setState(() {});
              });
            },

            icon: const Icon(Icons.settings),
          ),
        ],
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Column(
            children: [
              const SizedBox(height: 20),

              Text(
                'Bienvenido a MemoCare',

                style: TextStyle(
                  fontSize: AccessibilityService.getTitleSize(),
                  fontWeight: FontWeight.bold,

                  color: AccessibilityService.getTextColor(),
                ),

                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 15),

              Text(
                'Tu asistente de apoyo cognitivo.',

                style: TextStyle(
                  fontSize: AccessibilityService.getSubtitleSize(),

                  color: AccessibilityService.getSubtitleColor(),
                ),

                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 30),

              Container(
                width: double.infinity,

                padding: const EdgeInsets.all(18),

                decoration: BoxDecoration(
                  color: highContrastCardColor(),

                  borderRadius: BorderRadius.circular(24),

                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),

                      blurRadius: 10,

                      offset: const Offset(0, 4),
                    ),
                  ],
                ),

                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),

                      decoration: BoxDecoration(
                        color: AccessibilityService.getPrimaryColor()
                            .withValues(alpha: 0.12),

                        shape: BoxShape.circle,
                      ),

                      child: Icon(
                        Icons.smart_toy,

                        color: AccessibilityService.getPrimaryColor(),

                        size: 30,
                      ),
                    ),

                    const SizedBox(width: 16),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,

                        children: [
                          Text(
                            'Asistente MemoCare',

                            style: TextStyle(
                              fontSize: AccessibilityService.getSubtitleSize(),

                              fontWeight: FontWeight.bold,

                              color: AccessibilityService.getTextColor(),
                            ),
                          ),

                          const SizedBox(height: 4),

                          Text(
                            '¿Cómo puedo ayudarte?',

                            style: TextStyle(
                              fontSize: AccessibilityService.getBodyTextSize(),

                              color: AccessibilityService.getSubtitleColor(),
                            ),
                          ),
                        ],
                      ),
                    ),

                    ElevatedButton(
                      onPressed: () {
                        Navigator.push(
                          context,

                          MaterialPageRoute(
                            builder: (context) => const AssistantScreen(),
                          ),
                        );
                      },

                      style: ElevatedButton.styleFrom(
                        backgroundColor: AccessibilityService.getPrimaryColor(),

                        foregroundColor: Colors.white,

                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),

                      child: Text(
                        'Abrir',

                        style: TextStyle(
                          fontSize: AccessibilityService.getBodyTextSize(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              GridView.count(
                crossAxisCount: 2,

                crossAxisSpacing: 20,

                mainAxisSpacing: 20,

                shrinkWrap: true,

                physics: const NeverScrollableScrollPhysics(),

                children: [
                  buildCard(
                    context,

                    icon: Icons.warning_rounded,

                    title: 'Emergencia',

                    color: AccessibilityService.getEmergencyColor(),
                  ),

                  buildCard(
                    context,

                    icon: Icons.medication,

                    title: 'Medicamentos',

                    color: AccessibilityService.getMedicationColor(),
                  ),

                  buildCard(
                    context,

                    icon: Icons.family_restroom,

                    title: 'Familia',

                    color: AccessibilityService.getFamilyColor(),
                  ),

                  buildCard(
                    context,

                    icon: Icons.psychology,

                    title: 'Juegos',

                    color: AccessibilityService.getGamesColor(),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color highContrastCardColor() {
    if (AccessibilityService.highContrast) {
      return const Color(0xFF1E1E1E);
    }

    return Colors.white;
  }
}
